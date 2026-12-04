import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/webview_recovery.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  group('classifyWebError', () {
    WebLoadProblem? ios(int code, {bool? main = true, WebResourceErrorType? type}) =>
        classifyWebError(type: type, code: code, isForMainFrame: main, isIOS: true);
    WebLoadProblem? android(WebResourceErrorType type, {bool? main = true}) =>
        classifyWebError(type: type, code: -2, isForMainFrame: main, isIOS: false);

    test('reloads when the web process is gone, on either platform', () {
      expect(ios(2, type: WebResourceErrorType.webContentProcessTerminated),
          WebLoadProblem.processGone);
      expect(ios(3, main: null, type: WebResourceErrorType.webViewInvalidated),
          WebLoadProblem.processGone);
      expect(android(WebResourceErrorType.webContentProcessTerminated, main: false),
          WebLoadProblem.processGone);
    });

    test('treats main-frame network failures as offline', () {
      expect(ios(-1009), WebLoadProblem.offline);
      expect(ios(-1001), WebLoadProblem.offline);
      expect(android(WebResourceErrorType.hostLookup), WebLoadProblem.offline);
      expect(android(WebResourceErrorType.timeout), WebLoadProblem.offline);
    });

    test('ignores sub-resources and cancelled navigations', () {
      expect(ios(-1009, main: false), isNull);
      expect(android(WebResourceErrorType.hostLookup, main: false), isNull);
      expect(ios(-999), isNull); // 다른 페이지로 이동하며 취소
      expect(ios(102), isNull); // 외부 링크로 넘기며 중단
      expect(android(WebResourceErrorType.unsupportedScheme), isNull);
    });
  });

  test('isPageBlank is true only for an explicit blank answer', () {
    expect(isPageBlank('blank'), isTrue);
    expect(isPageBlank('"blank"'), isTrue);
    expect(isPageBlank('ok'), isFalse);
    expect(isPageBlank('"ok"'), isFalse);
    expect(isPageBlank(null), isFalse);
    expect(isPageBlank(''), isFalse);
  });

  group('recoveryUrl', () {
    const origin = 'https://trackfollows.com';
    const home = 'https://trackfollows.com/ko';

    test('keeps the current page on our site', () {
      expect(
        recoveryUrl(currentUrl: 'https://trackfollows.com/ko/guide', origin: origin, homeUrl: home),
        'https://trackfollows.com/ko/guide',
      );
    });

    test('falls back to the home page for blank or foreign pages', () {
      expect(recoveryUrl(currentUrl: null, origin: origin, homeUrl: home), home);
      expect(recoveryUrl(currentUrl: 'about:blank', origin: origin, homeUrl: home), home);
      expect(recoveryUrl(currentUrl: 'https://example.com/', origin: origin, homeUrl: home), home);
    });
  });
}
