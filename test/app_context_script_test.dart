import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/recap/recap_share.dart';
import 'package:trackfollows/webview_service.dart';

const _event = ' window.dispatchEvent(new Event("trackfollows:hidden-accounts"));';

void main() {
  group('WebViewService.appContextScript', () {
    test('passes platform and version to the web', () {
      expect(
        WebViewService.appContextScript('android', '1.3.1+46', recapStory: false),
        'window.trackFollowsContext = {"platform":"android","appVersion":"1.3.1+46","recapSave":true,"folderPick":true,"hiddenAccountsSync":true};$_event',
      );
      expect(
        WebViewService.appContextScript('ios', '1.3.1+46', recapStory: false),
        'window.trackFollowsContext = {"platform":"ios","appVersion":"1.3.1+46","recapSave":true,"hiddenAccountsSync":true};$_event',
      );
    });

    test('tells the web about instagram story sharing only when enabled', () {
      expect(
        WebViewService.appContextScript('ios', '1.3.3+51', recapStory: true),
        'window.trackFollowsContext = {"platform":"ios","appVersion":"1.3.3+51","recapSave":true,"recapStory":true,"hiddenAccountsSync":true};$_event',
      );
      expect(
        WebViewService.appContextScript('ios', '1.3.3+51', recapStory: false),
        'window.trackFollowsContext = {"platform":"ios","appVersion":"1.3.3+51","recapSave":true,"hiddenAccountsSync":true};$_event',
      );
    });

    test('turns instagram story sharing on by default with the built-in app id', () {
      expect(instagramAppId, isNotEmpty);
      expect(
        WebViewService.appContextScript('ios', '1.3.3+51'),
        'window.trackFollowsContext = {"platform":"ios","appVersion":"1.3.3+51","recapSave":true,"recapStory":true,"hiddenAccountsSync":true};$_event',
      );
    });

    test('drops a missing or malformed version but keeps the platform', () {
      expect(
        WebViewService.appContextScript('android', '', recapStory: false),
        'window.trackFollowsContext = {"platform":"android","recapSave":true,"folderPick":true,"hiddenAccountsSync":true};$_event',
      );
      expect(
        WebViewService.appContextScript('android', "1.0'; alert(1)//", recapStory: false),
        'window.trackFollowsContext = {"platform":"android","recapSave":true,"folderPick":true,"hiddenAccountsSync":true};$_event',
      );
    });

    test('passes the hidden accounts the app keeps', () {
      final script = WebViewService.appContextScript('ios', '1.3.3+50', recapStory: false, hiddenAccounts: {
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
