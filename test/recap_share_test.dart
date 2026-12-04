import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/recap/recap_share.dart';

final _png = Uint8List.fromList(
    [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3, 4]);

String _message({
  Object? type = 'share',
  Object? card = 'summary',
  Object? fileName = 'trackfollows-2026-recap.png',
  Object? dataUrl,
  Object? text = 'My 2026 recap trackfollows.com/recap',
}) =>
    jsonEncode({
      'type': type,
      'card': card,
      'fileName': fileName,
      'dataUrl': dataUrl ?? 'data:image/png;base64,${base64Encode(_png)}',
      'text': text,
    });

void main() {
  group('parseRecapShareMessage', () {
    test('accepts a valid share message', () {
      final request = parseRecapShareMessage(_message());
      expect(request, isNotNull);
      expect(request!.card, 'summary');
      expect(request.fileName, 'trackfollows-2026-recap.png');
      expect(request.bytes, _png);
      expect(request.text, 'My 2026 recap trackfollows.com/recap');
    });

    test('accepts the oldest card and a missing text', () {
      final request =
          parseRecapShareMessage(_message(card: 'oldest', text: null));
      expect(request?.card, 'oldest');
      expect(request?.text, isNull);
    });

    test('rejects a wrong or missing type', () {
      expect(parseRecapShareMessage(_message(type: 'download')), isNull);
      expect(parseRecapShareMessage(_message(type: null)), isNull);
    });

    test('rejects a bad card value', () {
      expect(parseRecapShareMessage(_message(card: null)), isNull);
      expect(parseRecapShareMessage(_message(card: '../x')), isNull);
    });

    test('rejects non-PNG data URLs and other schemes', () {
      final b64 = base64Encode(_png);
      for (final url in [
        'data:image/jpeg;base64,$b64',
        'data:image/svg+xml;base64,$b64',
        'data:image/png,$b64',
        'https://trackfollows.com/recap.png',
        'file:///etc/passwd',
        'data:image/png;base64,',
      ]) {
        expect(parseRecapShareMessage(_message(dataUrl: url)), isNull,
            reason: url);
      }
    });

    test('rejects a PNG data URL whose bytes are not a PNG', () {
      final jpegBytes = base64Encode([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]);
      expect(
          parseRecapShareMessage(
              _message(dataUrl: 'data:image/png;base64,$jpegBytes')),
          isNull);
    });

    test('rejects invalid base64', () {
      expect(
          parseRecapShareMessage(
              _message(dataUrl: 'data:image/png;base64,@@not base64@@')),
          isNull);
    });

    test('rejects images over the size cap', () {
      final big = Uint8List(recapShareMaxBytes + 1)..setAll(0, _png);
      expect(
          parseRecapShareMessage(
              _message(dataUrl: 'data:image/png;base64,${base64Encode(big)}')),
          isNull);
    });

    test('rejects malformed JSON and non-object JSON', () {
      expect(parseRecapShareMessage('{not json'), isNull);
      expect(parseRecapShareMessage(''), isNull);
      expect(parseRecapShareMessage('"share"'), isNull);
      expect(parseRecapShareMessage('[1,2]'), isNull);
    });

    test('truncates overly long text', () {
      final request = parseRecapShareMessage(_message(text: 'a' * 5000));
      expect(request?.text?.length, recapShareMaxTextLength);
    });

    test('sanitizes a hostile fileName instead of rejecting', () {
      final request =
          parseRecapShareMessage(_message(fileName: '../../evil name!.sh'));
      expect(request?.fileName, 'evilname.sh.png');
    });
  });

  group('sanitizeRecapFileName', () {
    test('keeps a safe png name', () {
      expect(sanitizeRecapFileName('trackfollows-2026-recap.png'),
          'trackfollows-2026-recap.png');
    });

    test('strips paths, unsafe characters and leading dots', () {
      expect(sanitizeRecapFileName('/tmp/a b/recap.png'), 'recap.png');
      expect(sanitizeRecapFileName(r'..\..\recap.png'), 'recap.png');
      expect(sanitizeRecapFileName('.hidden.png'), 'hidden.png');
      expect(sanitizeRecapFileName('리캡 2026.png'), '2026.png');
    });

    test('forces the .png extension', () {
      expect(sanitizeRecapFileName('recap.PNG'), 'recap.png');
      expect(sanitizeRecapFileName('recap.jpg'), 'recap.jpg.png');
      expect(sanitizeRecapFileName('recap'), 'recap.png');
    });

    test('falls back to a default name when nothing usable is left', () {
      expect(sanitizeRecapFileName(null), 'trackfollows-recap.png');
      expect(sanitizeRecapFileName(42), 'trackfollows-recap.png');
      expect(sanitizeRecapFileName('...'), 'trackfollows-recap.png');
      expect(sanitizeRecapFileName('한글.png'), 'trackfollows-recap.png');
      expect(sanitizeRecapFileName('.png'), 'trackfollows-recap.png');
    });

    test('caps very long names', () {
      final name = sanitizeRecapFileName('${'a' * 200}.png');
      expect(name, '${'a' * 80}.png');
    });
  });

  group('save to photos', () {
    test('parses a save message', () {
      final request = parseRecapShareMessage(_message(type: 'save'));
      expect(request?.action, RecapShareAction.save);
      expect(
          parseRecapShareMessage(_message())?.action, RecapShareAction.share);
    });

    test('saves to photos with the file name and reports saved', () async {
      final saver = _FakeSaver();
      var shared = 0;
      final result = await handleRecapShareMessage(
        _message(type: 'save'),
        saver: saver,
        share: (_) async => shared++,
      );
      expect(result, RecapSaveResult.saved);
      expect(saver.saved, ['trackfollows-2026-recap']);
      expect(saver.bytes.single, _png);
      expect(shared, 0);
    });

    test('opens the share sheet when photo access is denied', () async {
      final saver = _FakeSaver()..access = false;
      var shared = 0;
      final result = await handleRecapShareMessage(
        _message(type: 'save'),
        saver: saver,
        share: (_) async => shared++,
      );
      expect(result, RecapSaveResult.fellBackToShare);
      expect(saver.saved, isEmpty);
      expect(shared, 1);
    });

    test('opens the share sheet when saving throws', () async {
      final saver = _FakeSaver()..fails = true;
      var shared = 0;
      final result = await handleRecapShareMessage(
        _message(type: 'save'),
        saver: saver,
        share: (_) async => shared++,
      );
      expect(result, RecapSaveResult.fellBackToShare);
      expect(shared, 1);
    });

    test('reports failed when the share sheet fallback also fails', () async {
      final saver = _FakeSaver()..access = false;
      final result = await handleRecapShareMessage(
        _message(type: 'save'),
        saver: saver,
        share: (_) async => throw Exception('share failed'),
      );
      expect(result, RecapSaveResult.failed);
    });

    test('a failing share message reports nothing and does not throw',
        () async {
      final result = await handleRecapShareMessage(
        _message(),
        saver: _FakeSaver(),
        share: (_) async => throw Exception('share failed'),
      );
      expect(result, isNull);
    });

    test('a share message opens the sheet and reports nothing', () async {
      final saver = _FakeSaver();
      var shared = 0;
      final result = await handleRecapShareMessage(
        _message(),
        saver: saver,
        share: (_) async => shared++,
      );
      expect(result, isNull);
      expect(shared, 1);
      expect(saver.saved, isEmpty);
    });

    test('an invalid message does nothing', () async {
      final saver = _FakeSaver();
      var shared = 0;
      final result = await handleRecapShareMessage(
        _message(type: 'save', dataUrl: 'data:image/jpeg;base64,AAAA'),
        saver: saver,
        share: (_) async => shared++,
      );
      expect(result, isNull);
      expect(shared, 0);
      expect(saver.saved, isEmpty);
    });

    test('a story message opens the instagram story and skips the sheet',
        () async {
      final story = _FakeStorySharer(opens: true);
      var shared = 0;
      final result = await handleRecapShareMessage(
        _message(type: 'story'),
        saver: _FakeSaver(),
        storySharer: story,
        share: (_) async => shared++,
      );
      expect(result, isNull);
      expect(story.images.single, _png);
      expect(shared, 0);
    });

    test('a story message falls back to the share sheet', () async {
      for (final story in [
        _FakeStorySharer(opens: false),
        _FakeStorySharer(opens: true, fails: true),
      ]) {
        var shared = 0;
        final result = await handleRecapShareMessage(
          _message(type: 'story'),
          saver: _FakeSaver(),
          storySharer: story,
          share: (_) async => shared++,
        );
        expect(result, isNull);
        expect(shared, 1);
      }
    });

    test('the native story sharer does nothing without an app id', () async {
      expect(await const NativeRecapStorySharer(appId: '').shareToStory(_png),
          isFalse);
    });

    test('the result script fires the event the web listens for', () {
      expect(
        recapSaveResultScript(RecapSaveResult.saved),
        "window.dispatchEvent(new CustomEvent('trackfollows:recap-save', "
        "{detail: {result: 'saved'}}));",
      );
    });
  });
}

class _FakeSaver implements RecapPhotoSaver {
  bool access = true;
  bool fails = false;
  final saved = <String>[];
  final bytes = <Uint8List>[];

  @override
  Future<bool> ensureAccess() async => access;

  @override
  Future<void> saveImage(Uint8List data, String name) async {
    if (fails) throw Exception('save failed');
    saved.add(name);
    bytes.add(data);
  }
}

class _FakeStorySharer implements RecapStorySharer {
  _FakeStorySharer({required this.opens, this.fails = false});

  final bool opens;
  final bool fails;
  final images = <Uint8List>[];

  @override
  Future<bool> shareToStory(Uint8List png) async {
    images.add(png);
    if (fails) throw Exception('story failed');
    return opens;
  }
}
