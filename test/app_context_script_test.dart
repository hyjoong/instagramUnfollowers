import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/webview_service.dart';

const _event = ' window.dispatchEvent(new Event("trackfollows:hidden-accounts"));';

void main() {
  group('WebViewService.appContextScript', () {
    test('passes platform and version to the web', () {
      expect(
        WebViewService.appContextScript('android', '1.3.1+46'),
        'window.trackFollowsContext = {"platform":"android","appVersion":"1.3.1+46","recapSave":true,"hiddenAccountsSync":true};$_event',
      );
      expect(
        WebViewService.appContextScript('ios', '1.3.1+46'),
        'window.trackFollowsContext = {"platform":"ios","appVersion":"1.3.1+46","recapSave":true,"hiddenAccountsSync":true};$_event',
      );
    });

    test('drops a missing or malformed version but keeps the platform', () {
      expect(
        WebViewService.appContextScript('android', ''),
        'window.trackFollowsContext = {"platform":"android","recapSave":true,"hiddenAccountsSync":true};$_event',
      );
      expect(
        WebViewService.appContextScript('android', "1.0'; alert(1)//"),
        'window.trackFollowsContext = {"platform":"android","recapSave":true,"hiddenAccountsSync":true};$_event',
      );
    });

    test('passes the hidden accounts the app keeps', () {
      final script = WebViewService.appContextScript('ios', '1.3.3+50', hiddenAccounts: {
        'instagram': [
          {'username': 'gone', 'reason': 'inactive', 'hiddenAt': '2026-12-04'}
        ],
        'threads': [],
      });
      expect(
        script,
        'window.trackFollowsContext = {"platform":"ios","appVersion":"1.3.3+50","recapSave":true,"hiddenAccountsSync":true,'
        '"hiddenAccounts":{"instagram":[{"username":"gone","reason":"inactive","hiddenAt":"2026-12-04"}],"threads":[]}};$_event',
      );
    });

    test('updates an open page when the app changes the list', () {
      expect(
        WebViewService.hiddenAccountsUpdateScript({'instagram': [], 'threads': []}),
        'if (window.trackFollowsContext) { window.trackFollowsContext.hiddenAccounts = {"instagram":[],"threads":[]}; }$_event',
      );
    });
  });
}
