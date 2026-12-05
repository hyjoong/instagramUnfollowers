import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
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

/// 인스타그램 스토리 공유에 쓰는 Meta(페이스북) 앱 ID(developers.facebook.com의 'unfollow' 앱).
/// 앱 안에 그대로 들어가는 공개 값이라 기본값으로 둡니다. 빌드할 때
/// `--dart-define=INSTAGRAM_APP_ID=...`로 바꿀 수 있고, 빈 값을 주면 스토리 바로 열기를 끄고
/// 웹에도 알리지 않아 공유 시트로 엽니다.
const instagramAppId = String.fromEnvironment(
  'INSTAGRAM_APP_ID',
  defaultValue: '997823002217607',
);

/// 웹이 원하는 동작. share: 공유 시트, save: 사진 앱에 바로 저장,
/// story: 인스타그램 스토리 편집 화면을 바로 엶(안 되면 공유 시트).
enum RecapShareAction { share, save, story }

/// 사진 저장 결과. 웹이 이 값으로 안내를 띄웁니다.
enum RecapSaveResult { saved, fellBackToShare, failed }

/// 검증을 통과한 공유 요청입니다.
class RecapShareRequest {
  const RecapShareRequest({
    this.action = RecapShareAction.share,
    required this.card,
    required this.fileName,
    required this.bytes,
    required this.text,
  });

  final RecapShareAction action;
  final String card;
  final String fileName;
  final Uint8List bytes;
  final String? text;
}

/// 웹에서 받은 메시지를 검증해 공유 요청으로 바꿉니다. 형식이 하나라도 어긋나면
/// null을 돌려줍니다(예외를 던지지 않음).
///
/// 형식: `{ "type": "share" | "save" | "story", "card": "summary" | "oldest", "fileName": "...png",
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
  final action = switch (decoded['type']) {
    'share' => RecapShareAction.share,
    'save' => RecapShareAction.save,
    'story' => RecapShareAction.story,
    _ => null,
  };
  if (action == null) return null;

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
    action: action,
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

/// 사진 앱 저장을 OS에 맡기는 경계. 테스트에서 바꿔 끼웁니다.
abstract interface class RecapPhotoSaver {
  /// 사진 추가 권한이 있거나 방금 받았으면 true.
  Future<bool> ensureAccess();
  Future<void> saveImage(Uint8List bytes, String name);
}

class GalRecapPhotoSaver implements RecapPhotoSaver {
  const GalRecapPhotoSaver();

  @override
  Future<bool> ensureAccess() async =>
      await Gal.hasAccess() || await Gal.requestAccess();

  @override
  Future<void> saveImage(Uint8List bytes, String name) =>
      Gal.putImageBytes(bytes, name: name);
}

/// 인스타그램 스토리 편집 화면을 여는 경계. 테스트에서 바꿔 끼웁니다.
abstract interface class RecapStorySharer {
  /// 스토리 편집 화면을 열었으면 true. 앱 ID가 없거나 인스타그램이 없으면 false.
  Future<bool> shareToStory(Uint8List png);
}

/// iOS·Android 네이티브(`trackfollows/instagram_story` 채널)로 카드를 스토리 배경으로 넘깁니다.
class NativeRecapStorySharer implements RecapStorySharer {
  const NativeRecapStorySharer({this.appId = instagramAppId});

  static const _channel = MethodChannel('trackfollows/instagram_story');
  final String appId;

  @override
  Future<bool> shareToStory(Uint8List png) async {
    if (appId.isEmpty) return false;
    final opened = await _channel
        .invokeMethod<bool>('share', {'image': png, 'appId': appId});
    return opened ?? false;
  }
}

/// 저장 결과를 웹에 알리는 스크립트. 웹은 `trackfollows:recap-save` 이벤트의
/// `detail.result`("saved" | "fellBackToShare" | "failed")로 안내를 고릅니다.
String recapSaveResultScript(RecapSaveResult result) =>
    "window.dispatchEvent(new CustomEvent('trackfollows:recap-save', "
    "{detail: {result: '${result.name}'}}));";

/// 메시지를 검증하고 공유 시트를 열거나(share) 사진 앱에 저장합니다(save).
/// save가 권한 거부·오류로 안 되면 공유 시트를 대신 엽니다(그 안에 '이미지 저장'이 있음).
/// 잘못된 입력은 로그만 남기고 null을 돌려줍니다. save 요청이면 결과를 돌려줘
/// 웹이 안내를 띄울 수 있게 합니다.
Future<RecapSaveResult?> handleRecapShareMessage(
  String message, {
  RecapPhotoSaver saver = const GalRecapPhotoSaver(),
  RecapStorySharer storySharer = const NativeRecapStorySharer(),
  Future<void> Function(RecapShareRequest request)? share,
}) async {
  final request = parseRecapShareMessage(message);
  if (request == null) {
    debugPrint('RecapShare: invalid message ignored');
    return null;
  }
  final openShareSheet = share ?? _openShareSheet;
  if (request.action == RecapShareAction.story) {
    // 인스타그램이 없거나 앱 ID가 없으면, 또는 여는 데 실패하면 공유 시트로 넘깁니다.
    try {
      if (await storySharer.shareToStory(request.bytes)) return null;
    } catch (e) {
      debugPrint('RecapShare: instagram story failed: $e');
    }
  }
  if (request.action != RecapShareAction.save) {
    try {
      await openShareSheet(request);
    } catch (e) {
      debugPrint('RecapShare: failed to share recap image: $e');
    }
    return null;
  }
  try {
    if (await saver.ensureAccess()) {
      final name = request.fileName.substring(0, request.fileName.length - 4);
      await saver.saveImage(request.bytes, name);
      return RecapSaveResult.saved;
    }
  } catch (e) {
    debugPrint('RecapShare: failed to save recap image to photos: $e');
  }
  try {
    await openShareSheet(request);
    return RecapSaveResult.fellBackToShare;
  } catch (e) {
    debugPrint('RecapShare: share fallback failed: $e');
    return RecapSaveResult.failed;
  }
}

/// 이미지를 임시 파일로 저장한 뒤 공유 시트를 엽니다. 실패하면 예외를 던져,
/// 사진 저장 대신 연 경우 웹에 'failed'를 알릴 수 있게 합니다.
Future<void> _openShareSheet(RecapShareRequest request) async {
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
