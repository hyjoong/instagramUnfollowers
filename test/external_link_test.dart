import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/webview_service.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  group('WebViewService.externalLaunchMode', () {
    LaunchMode? mode(String url, {String origin = 'https://trackfollows.com'}) =>
        WebViewService.externalLaunchMode(url, origin: origin);

    test('keeps our own site in the WebView', () {
      expect(mode('https://trackfollows.com/ko'), isNull);
      expect(mode('https://www.trackfollows.com/guide'), isNull);
      expect(mode('about:blank'), isNull);
      expect(mode('data:text/html,hi'), isNull);
    });

    test('opens store pages in the store app', () {
      expect(mode('https://apps.apple.com/ko/app/id6747464895'),
          LaunchMode.externalApplication);
      expect(
          mode(
              'https://play.google.com/store/apps/details?id=com.hyjoong.trackfollows'),
          LaunchMode.externalApplication);
      expect(mode('itms-apps://apps.apple.com/app/id6747464895'),
          LaunchMode.externalApplication);
      expect(mode('market://details?id=com.hyjoong.trackfollows'),
          LaunchMode.externalApplication);
    });

    test('opens other sites in an in-app browser', () {
      expect(mode('https://www.instagram.com/someone/'),
          LaunchMode.inAppBrowserView);
      expect(mode('https://help.instagram.com/181231772500920'),
          LaunchMode.inAppBrowserView);
      expect(mode('https://notrackfollows.com/'), LaunchMode.inAppBrowserView);
    });

    test('hands mail and phone links to their apps', () {
      expect(mode('mailto:hello@example.com'), LaunchMode.externalApplication);
    });

    test('treats a development origin as our own site', () {
      expect(mode('http://192.168.0.5:3000/ko', origin: 'http://192.168.0.5:3000'),
          isNull);
      expect(mode('https://trackfollows.com/ko', origin: 'http://192.168.0.5:3000'),
          LaunchMode.inAppBrowserView);
    });
  });
}
