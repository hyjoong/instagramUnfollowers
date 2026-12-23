import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackfollows/l10n/gen/app_localizations.dart';
import 'package:trackfollows/screens/analysis_history_screen.dart';
import 'package:trackfollows/screens/analysis_visualization_screen.dart';
import 'package:trackfollows/webview_service.dart';

import 'support/main_page.dart';

const _key = 'analysis_history';

String _record(String id, {int followers = 10}) => jsonEncode({
      'id': id,
      'timestamp': '2026-11-07T01:00:00.000Z',
      'unfollowersCount': 1,
      'fansCount': 2,
      'mutualCount': 3,
      'totalFollowers': followers,
      'totalFollowing': 4,
      'unfollowers': [],
      'fans': [],
      'mutualFollows': [],
    });

const _brokenRecords = {
  'cut off': '{"id":"5","timestamp":"2026-11',
  'not an object': '[1,2]',
  'null': 'null',
  'wrong types': '{"id":7,"totalFollowers":"many"}',
};

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );

Future<List<String>> _saved() async =>
    (await SharedPreferences.getInstance()).getStringList(_key)!;

// 기록 하나를 읽을 수 없어도 나머지는 그대로 쓸 수 있어야 합니다. 읽을 수 없는 기록은
// 숨기기만 하고 지우지 않습니다.
void main() {
  _brokenRecords.forEach((name, broken) {
    group('a record that is $name', () {
      testWidgets('does not hide the others', (tester) async {
        SharedPreferences.setMockInitialValues({
          _key: [
            _record('2', followers: 222),
            broken,
            _record('1', followers: 111)
          ],
        });
        await tester.pumpWidget(_app(const AnalysisHistoryScreen()));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byIcon(Icons.more_vert), findsNWidgets(2));
        expect(find.textContaining('222'), findsOneWidget);
        expect(find.textContaining('111'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('does not block deleting another one', (tester) async {
        SharedPreferences.setMockInitialValues({
          _key: [broken, _record('2', followers: 222), _record('1')],
        });
        await tester.pumpWidget(_app(const AnalysisHistoryScreen()));
        await tester.pump(const Duration(milliseconds: 100));

        await tester.tap(find.byIcon(Icons.more_vert).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Delete'));
        await tester.pumpAndSettle();

        expect(await _saved(), [broken, _record('1')]);
        expect(find.textContaining('222'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('does not block opening the stats of another one',
          (tester) async {
        SharedPreferences.setMockInitialValues({
          _key: [broken, _record('1', followers: 111)],
        });
        await tester.pumpWidget(
            _app(const AnalysisVisualizationScreen(analysisId: '1')));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('111'), findsWidgets);
      });

      test('does not block saving a new one', () async {
        SharedPreferences.setMockInitialValues({
          _key: [broken, _record('1')],
        });
        final saved = await _saveFromWeb(followers: 333);

        expect(saved, hasLength(3));
        expect(jsonDecode(saved.first)['totalFollowers'], 333);
        expect(saved.sublist(1), [broken, _record('1')]);
      });
    });
  });

  test('saving keeps the newest 50 records', () async {
    final old = [for (var i = 50; i > 0; i--) _record('$i')];
    SharedPreferences.setMockInitialValues({_key: old});

    final saved = await _saveFromWeb(followers: 333);

    expect(saved, hasLength(50));
    expect(jsonDecode(saved.first)['totalFollowers'], 333);
    expect(saved.sublist(1), old.sublist(0, 49));
  });
}

/// 웹이 분석 결과를 보낸 것처럼 하고, 저장이 끝난 뒤의 기록을 돌려줍니다.
Future<List<String>> _saveFromWeb({required int followers}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final web = installFakePlugins();
  final done = Completer<void>();
  await WebViewService().initializeWebView(onAnalysisComplete: done.complete);

  web.postMessage(
    'Flutter',
    jsonEncode({
      'type': 'detailed_analysis_complete',
      'data': {'totalFollowers': followers},
    }),
  );
  await done.future.timeout(const Duration(seconds: 2));
  return _saved();
}
