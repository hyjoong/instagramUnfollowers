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
    expect(find.text('비활성·탈퇴 추정 · 2026-12-04 숨김'), findsOneWidget);

    await tester.tap(find.text('다시 보이기'));
    await tester.pumpAndSettle();
    expect(find.text('@gone.user'), findsNothing);
    expect(find.text('숨긴 계정이 없어요'), findsOneWidget);
    expect(store.lastChangeFromApp, isTrue);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('@gone.user'), findsOneWidget);
  });

  testWidgets('groups list-only hides apart from accounts left out of comparisons', (tester) async {
    final store = HiddenAccountsStore();
    await store.hide('instagram', 'gone.user', HideReason.inactive, now: DateTime(2026, 12, 4));
    await store.hide('instagram', 'new.name', HideReason.renamed, now: DateTime(2026, 12, 4));
    await store.hide('instagram', 'just.hide', HideReason.other, now: DateTime(2026, 12, 5));
    await tester.pumpWidget(_app(HiddenAccountsScreen(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('숨긴 계정 3'), findsOneWidget);
    expect(find.text('비교에서도 뺀 계정'), findsOneWidget);
    expect(find.text('목록에서만 숨긴 계정'), findsOneWidget);
    expect(find.text('나를 언팔하면 기록 비교에는 다시 보여요.'), findsOneWidget);
    expect(find.text('아이디 변경 · 2026-12-04 숨김'), findsOneWidget);
    // 목록에서만 숨긴 계정은 이유 대신 날짜만 보여 줍니다.
    expect(find.text('2026-12-05 숨김'), findsOneWidget);
    expect(find.textContaining('그냥'), findsNothing);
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

    // 비교에서 숨기면 이유를 묻지 않고 '비활성화·탈퇴'로 바로 숨깁니다.
    await tester.tap(find.byTooltip('숨기기'));
    await tester.pumpAndSettle();
    expect(find.text('@left.me'), findsNothing);
    expect(find.text('숨긴 계정 2개 제외'), findsOneWidget);
    expect(store.entries('instagram').first.reason, HideReason.inactive);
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

  testWidgets('comparison lists vanished mutuals apart and notes uncertain fans', (tester) async {
    final diff = HistoryDiff(
      older: _snap('1', DateTime(2026, 11, 1), {'a', 'gone.mutual', 'fan.left'}),
      newer: _snap('2', DateTime(2026, 12, 1), {'a'}),
      lostFollowers: const ['fan.left'],
      newFollowers: const [],
      renamed: const [],
      vanished: const ['gone.mutual'],
      uncertainLost: const ['fan.left'],
    );
    await tester.pumpWidget(_app(HistoryCompareScreen(diff: diff, hiddenStore: HiddenAccountsStore())));
    await tester.pumpAndSettle();

    expect(find.text('@fan.left'), findsOneWidget);
    expect(find.textContaining('이 중 1명은'), findsOneWidget);
    expect(find.text('사라진 계정 (비활성·탈퇴 추정)'), findsOneWidget);
    // 사라진 계정은 접혀 있고, 펼치면 보입니다.
    expect(find.text('@gone.mutual'), findsNothing);
    await tester.tap(find.text('사라진 계정 (비활성·탈퇴 추정)'));
    await tester.pumpAndSettle();
    expect(find.text('@gone.mutual'), findsOneWidget);
  });
}
