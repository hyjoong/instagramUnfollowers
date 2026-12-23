import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trackfollows/main.dart';

import 'support/main_page.dart';

void main() {
  late FakeWeb web;
  late int appExits;

  Future<void> openApp(WidgetTester tester) async {
    appExits = 0;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') appExits++;
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    web = await openMainPage(tester);
  }

  int currentTab(WidgetTester tester) => tester
      .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
      .currentIndex;

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  for (final (name, icon, index) in [
    ('history', Icons.history_outlined, 1),
    ('settings', Icons.settings_outlined, 2),
  ]) {
    testWidgets('back on the $name tab returns to the analyze tab',
        (tester) async {
      await openApp(tester);
      web.canGoBack = true;
      await tester.tap(find.byIcon(icon));
      await tester.pump();
      expect(currentTab(tester), index);

      await pressBack(tester);

      expect(currentTab(tester), 0);
      expect(web.backCount, 0, reason: 'the hidden web page must stay put');
      expect(find.byType(AlertDialog), findsNothing);
    });
  }

  testWidgets('back on the analyze tab goes back in the web page first',
      (tester) async {
    await openApp(tester);
    web.canGoBack = true;

    await pressBack(tester);

    expect(web.backCount, 1);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('confirming exit closes the app instead of leaving a blank page',
      (tester) async {
    await openApp(tester);

    await pressBack(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Exit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(appExits, 1);
    expect(find.byType(TrackFollowsPage), findsOneWidget);
  });

  testWidgets('cancelling exit keeps the app open', (tester) async {
    await openApp(tester);

    await pressBack(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(appExits, 0);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(TrackFollowsPage), findsOneWidget);
  });
}
