import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// 웹뷰의 연말 리캡 카드 이미지를 네이티브 공유 시트로 넘기는 채널 이름입니다.
/// 웹에서는 `window.RecapShare.postMessage(JSON.stringify({...}))`로 호출합니다.
const recapShareChannelName = 'RecapShare';

/// 디코딩한 이미지 최대 크기(8MB). 1080×1920 PNG는 보통 수백 KB~2MB입니다.
const recapShareMaxBytes = 8 * 1024 * 1024;

/// 함께 보낼 문구 최대 길이. 넘으면 잘라 냅니다.
const recapShareMaxTextLength = 1000;

const _dataUrlPrefix = 'data:image/png;base64,';
const _defaultFileName = 'trackfollows-recap.png';
const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
const _shareDirName = 'trackfollows_recap_share';

/// 검증을 통과한 공유 요청입니다.
class RecapShareRequest {
  const RecapShareRequest({
    required this.card,
    required this.fileName,
    required this.bytes,
    required this.text,
  });

  final String card;
  final String fileName;
  final Uint8List bytes;
  final String? text;
}

/// 웹에서 받은 메시지를 검증해 공유 요청으로 바꿉니다. 형식이 하나라도 어긋나면
/// null을 돌려줍니다(예외를 던지지 않음).
///
/// 형식: `{ "type": "share", "card": "summary" | "oldest", "fileName": "...png",
/// "dataUrl": "data:image/png;base64,...", "text": "..." }`
RecapShareRequest? parseRecapShareMessage(String message) {
  // base64는 4/3배로 커지므로 이보다 긴 메시지는 디코딩 전에 거릅니다.
  if (message.length > recapShareMaxBytes * 4 ~/ 3 + 64 * 1024) return null;

  final Object? decoded;
  try {
    decoded = jsonDecode(message);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, dynamic>) return null;
  if (decoded['type'] != 'share') return null;

  // card는 웹이 나중에 종류를 늘려도 공유가 막히지 않게 짧은 식별자면 받습니다.
  final card = decoded['card'];
  if (card is! String || !RegExp(r'^[a-z0-9_-]{1,32}$').hasMatch(card)) {
    return null;
  }

  final dataUrl = decoded['dataUrl'];
  if (dataUrl is! String || !dataUrl.startsWith(_dataUrlPrefix)) return null;
  final base64Body = dataUrl.substring(_dataUrlPrefix.length);
  if (base64Body.isEmpty) return null;
  if (base64Body.length * 3 ~/ 4 > recapShareMaxBytes) return null;

  final Uint8List bytes;
  try {
    bytes = base64Decode(base64Body);
  } on FormatException {
    return null;
  }
  if (bytes.length > recapShareMaxBytes || !_hasPngSignature(bytes)) {
    return null;
  }

  final rawText = decoded['text'];
  String? text;
  if (rawText is String && rawText.trim().isNotEmpty) {
    text = rawText.length > recapShareMaxTextLength
        ? rawText.substring(0, recapShareMaxTextLength)
        : rawText;
  }

  return RecapShareRequest(
    card: card,
    fileName: sanitizeRecapFileName(decoded['fileName']),
    bytes: bytes,
    text: text,
  );
}

/// 파일 이름을 `[a-zA-Z0-9._-]`만 남긴 `.png` 이름으로 바꿉니다. 경로 구분자나
/// 앞쪽 점(숨김 파일·`..`)은 지우고, 쓸 만한 이름이 남지 않으면 기본 이름을 씁니다.
String sanitizeRecapFileName(Object? raw) {
  if (raw is! String) return _defaultFileName;
  // 경로가 섞여 오면 마지막 조각만 씁니다.
  var name = raw.split(RegExp(r'[/\\]')).last;
  name = name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '');
  if (name.toLowerCase().endsWith('.png')) {
    name = name.substring(0, name.length - 4);
  }
  name =
      name.replaceFirst(RegExp(r'^\.+'), '').replaceFirst(RegExp(r'\.+$'), '');
  if (name.isEmpty) return _defaultFileName;
  if (name.length > 80) name = name.substring(0, 80);
  return '$name.png';
}

bool _hasPngSignature(Uint8List bytes) {
  if (bytes.length < _pngSignature.length) return false;
  for (var i = 0; i < _pngSignature.length; i++) {
    if (bytes[i] != _pngSignature[i]) return false;
  }
  return true;
}

/// 메시지를 검증하고 이미지를 임시 파일로 저장한 뒤 공유 시트를 엽니다.
/// 잘못된 입력이나 공유 실패는 로그만 남기고 조용히 끝냅니다.
Future<void> handleRecapShareMessage(String message) async {
  final request = parseRecapShareMessage(message);
  if (request == null) {
    debugPrint('RecapShare: invalid message ignored');
    return;
  }
  try {
    final sep = Platform.pathSeparator;
    final root = Directory('${Directory.systemTemp.path}$sep$_shareDirName');
    await _deleteStaleShareDirs(root);
    // 공유마다 폴더를 따로 만들어 웹이 준 파일 이름을 그대로 쓰면서도 겹치지 않게 합니다.
    final dir =
        Directory('${root.path}$sep${DateTime.now().microsecondsSinceEpoch}');
    await dir.create(recursive: true);
    final file = File('${dir.path}$sep${request.fileName}');
    await file.writeAsBytes(request.bytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'image/png')],
      text: request.text,
      sharePositionOrigin: _sharePositionOrigin(),
    );
  } catch (e) {
    debugPrint('RecapShare: failed to share recap image: $e');
  }
}

/// 이전 공유 때 남은 임시 파일을 지웁니다. 아직 열려 있을 수 있는 공유 시트의 파일은
/// 건드리지 않도록 10분 넘은 것만 지우고, 실패해도 공유는 계속합니다.
Future<void> _deleteStaleShareDirs(Directory root) async {
  try {
    if (!await root.exists()) return;
    final cutoff = DateTime.now().subtract(const Duration(minutes: 10));
    await for (final entity in root.list()) {
      final modified = (await entity.stat()).modified;
      if (modified.isBefore(cutoff)) {
        await entity.delete(recursive: true);
      }
    }
  } catch (e) {
    debugPrint('RecapShare: failed to clean old share files: $e');
  }
}

/// iPad 공유 팝오버는 기준 위치가 있어야 뜹니다. 화면 가운데를 씁니다.
Rect? _sharePositionOrigin() {
  final views = PlatformDispatcher.instance.views;
  if (views.isEmpty) return null;
  final view = views.first;
  final size = view.physicalSize / view.devicePixelRatio;
  if (size.isEmpty) return null;
  return Rect.fromCenter(
    center: Offset(size.width / 2, size.height / 2),
    width: 1,
    height: 1,
  );
}
