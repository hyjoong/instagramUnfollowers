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
}
