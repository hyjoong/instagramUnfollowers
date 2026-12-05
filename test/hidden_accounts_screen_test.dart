import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackfollows/hidden/hidden_accounts.dart';
import 'package:trackfollows/history/history_compare.dart';
import 'package:trackfollows/l10n/gen/app_localizations.dart';
import 'package:trackfollows/screens/hidden_accounts_screen.dart';
import 'package:trackfollows/screens/history_compare_screen.dart';

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('ko'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

HistorySnapshot _snap(String id, DateTime date, Set<String> followers) => HistorySnapshot(
      id: id,
      date: date,
      dateFromFileName: true,
      followers: followers,
      following: const {},
      fanTimes: const {},
      mutualTimes: const {},
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('lists hidden accounts and shows one again with undo', (tester) async {
    final store = HiddenAccountsStore();
    await store.hide('instagram', 'gone.user', HideReason.inactive, now: DateTime(2026, 12, 4));
    await tester.pumpWidget(_app(HiddenAccountsScreen(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('@gone.user'), findsOneWidget);
    expect(find.text('비활성화·탈퇴한 계정 · 2026-12-04 숨김'), findsOneWidget);

    await tester.tap(find.text('다시 보이기'));
    await tester.pumpAndSettle();
    expect(find.text('@gone.user'), findsNothing);
    expect(find.text('숨긴 계정이 없어요'), findsOneWidget);
    expect(store.lastChangeFromApp, isTrue);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('@gone.user'), findsOneWidget);
  });

  testWidgets('comparison leaves hidden accounts out of the lost list and can hide more', (tester) async {
    final store = HiddenAccountsStore();
    await store.hide('instagram', 'Gone.User', HideReason.renamed);
    final diff = HistoryDiff(
      older: _snap('1', DateTime(2026, 11, 1), {'a', 'gone.user', 'left.me'}),
      newer: _snap('2', DateTime(2026, 12, 1), {'a'}),
      lostFollowers: const ['gone.user', 'left.me'],
      newFollowers: const [],
      renamed: const [],
    );
    await tester.pumpWidget(_app(HistoryCompareScreen(diff: diff, hiddenStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('@left.me'), findsOneWidget);
    expect(find.text('@gone.user'), findsNothing);
    expect(find.text('숨긴 계정 1개 제외'), findsOneWidget);

    // 비교를 보고 그 자리에서 '그냥 빼기'로 숨기면 빠집니다.
    await tester.tap(find.byTooltip('숨기기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('그냥 목록에서 빼기'));
    await tester.pumpAndSettle();
    expect(find.text('@left.me'), findsNothing);
    expect(find.text('숨긴 계정 2개 제외'), findsOneWidget);
    expect(store.entries('instagram').first.reason, HideReason.other);
  });

  testWidgets("comparison shows again an account hidden with 'just remove' before it unfollowed", (tester) async {
    final store = HiddenAccountsStore();
    // 11월 20일에 맞팔 목록에서 '그냥 빼기'로 숨겼는데, 12월 1일 기록에서 나를 언팔했습니다.
    await store.hide('instagram', 'old.friend', HideReason.other, now: DateTime(2026, 11, 20));
    final diff = HistoryDiff(
      older: _snap('1', DateTime(2026, 11, 1), {'a', 'old.friend'}),
      newer: _snap('2', DateTime(2026, 12, 1), {'a'}),
      lostFollowers: const ['old.friend'],
      newFollowers: const [],
      renamed: const [],
    );
    await tester.pumpWidget(_app(HistoryCompareScreen(diff: diff, hiddenStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('@old.friend'), findsOneWidget);
    expect(find.text('숨긴 계정'), findsOneWidget);
    expect(find.byTooltip('숨기기'), findsNothing);
    expect(find.textContaining('제외'), findsNothing);
  });
}
