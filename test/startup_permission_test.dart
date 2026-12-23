import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/main_page.dart';

// 알림 권한은 사용자가 재분석 알림을 켤 때만 묻습니다. 앱을 켤 때 물으면 웹 화면이
// 답을 기다리느라 늦게 뜨고, 거부한 사람은 나중에 알림을 켜기 어렵습니다.
void main() {
  const messaging = MethodChannel('plugins.flutter.io/firebase_messaging');

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('opening the app never asks for notifications on $platform',
        (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      setupFirebaseCoreMocks();
      final messagingCalls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(messaging,
          (call) async {
        messagingCalls.add(call.method);
        return null;
      });
      final notificationCalls = <MethodCall>[];

      await openMainPage(tester, onNotificationCall: notificationCalls.add);

      expect(messagingCalls, isNot(contains('Messaging#requestPermission')));
      final setup =
          notificationCalls.singleWhere((call) => call.method == 'initialize');
      if (platform == TargetPlatform.iOS) {
        // iOS는 초기화 값이 true면 그 자리에서 권한 창을 띄웁니다.
        expect(setup.arguments, containsPair('requestAlertPermission', false));
        expect(setup.arguments, containsPair('requestBadgePermission', false));
        expect(setup.arguments, containsPair('requestSoundPermission', false));
      }
      expect(notificationCalls.map((call) => call.method),
          isNot(contains(startsWith('request'))));
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
