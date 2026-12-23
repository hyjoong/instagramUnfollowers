import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'package:trackfollows/l10n/app_locale.dart';
import 'package:trackfollows/main.dart';

/// 웹뷰에 돌아갈 페이지가 있는지, 뒤로가기가 몇 번 갔는지, 웹이 앱에 보내는
/// 메시지만 흉내 냅니다.
class FakeWeb {
  bool canGoBack = false;
  int backCount = 0;
  final _channels = <String, void Function(JavaScriptMessage)>{};

  /// 웹이 [channel] 채널로 앱에 [message]를 보낸 것처럼 합니다.
  void postMessage(String channel, String message) =>
      _channels[channel]!(JavaScriptMessage(message: message));
}

class FakeWebViewPlatform extends WebViewPlatform {
  FakeWebViewPlatform(this.web);
  final FakeWeb web;

  @override
  PlatformWebViewController createPlatformWebViewController(
          PlatformWebViewControllerCreationParams params) =>
      _FakeController(params, web);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
          PlatformNavigationDelegateCreationParams params) =>
      _FakeNavigationDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
          PlatformWebViewWidgetCreationParams params) =>
      _FakeWebViewWidget(params);
}

class _FakeController extends PlatformWebViewController {
  _FakeController(super.params, this.web) : super.implementation();
  final FakeWeb web;

  @override
  Future<bool> canGoBack() async => web.canGoBack;
  @override
  Future<void> goBack() async => web.backCount++;
  @override
  Future<String?> currentUrl() async => 'https://trackfollows.com/en';
  @override
  Future<void> loadRequest(LoadRequestParams params) async {}
  @override
  Future<void> runJavaScript(String javaScript) async {}
  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {}
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async =>
      web._channels[params.name] = params.onMessageReceived;
  @override
  Future<void> setOnPlatformPermissionRequest(
      void Function(PlatformWebViewPermissionRequest request)
          onPermissionRequest) async {}
}

class _FakeNavigationDelegate extends PlatformNavigationDelegate {
  _FakeNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnNavigationRequest(
      NavigationRequestCallback callback) async {}
  @override
  Future<void> setOnPageStarted(PageEventCallback callback) async {}
  @override
  Future<void> setOnPageFinished(PageEventCallback callback) async {}
  @override
  Future<void> setOnProgress(ProgressCallback callback) async {}
  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback callback) async {}
  @override
  Future<void> setOnUrlChange(UrlChangeCallback callback) async {}
}

class _FakeWebViewWidget extends PlatformWebViewWidget {
  _FakeWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

/// 앱이 쓰는 웹뷰, 로컬 알림, 앱 정보 플러그인을 가짜로 바꿉니다.
FakeWeb installFakePlugins({
  void Function(MethodCall call)? onNotificationCall,
}) {
  final web = FakeWeb();
  WebViewPlatform.instance = FakeWebViewPlatform(web);
  if (debugDefaultTargetPlatformOverride == TargetPlatform.iOS) {
    IOSFlutterLocalNotificationsPlugin.registerWith();
  } else {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  }
  PackageInfo.setMockInitialValues(
    appName: 'TrackFollows',
    packageName: 'com.hyjoong.trackfollows',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (call) async {
      onNotificationCall?.call(call);
      return true;
    },
  );
  return web;
}

/// 온보딩을 마친 영어 사용자로 앱을 열고 메인 화면이 뜰 때까지 기다립니다.
/// 로컬 알림 플러그인이 받은 호출은 [onNotificationCall]로 볼 수 있습니다.
Future<FakeWeb> openMainPage(
  WidgetTester tester, {
  void Function(MethodCall call)? onNotificationCall,
}) async {
  final web = installFakePlugins(onNotificationCall: onNotificationCall);
  SharedPreferences.setMockInitialValues({
    AppLocaleStore.onboardingCompletedKey: true,
    AppLocaleStore.migratedKey: true,
    AppLocaleStore.prefsKey: 'en',
  });
  final store = await AppLocaleStore.load(
    await SharedPreferences.getInstance(),
    const [Locale('en')],
  );
  await tester.pumpWidget(MyApp(localeStore: store));
  // 플러그인 초기화(실패 포함)를 지나 메인 화면이 뜰 때까지 기다립니다.
  final tabs = find.byType(BottomNavigationBar);
  for (var i = 0; i < 100 && tabs.evaluate().isEmpty; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  expect(tabs, findsOneWidget);
  return web;
}
