import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackfollows/hidden/hidden_accounts.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('parseHiddenAccounts', () {
    test('reads entries, old string lists and drops junk', () {
      final data = parseHiddenAccounts({
        'instagram': [
          {'username': '@Gone.User', 'reason': 'renamed', 'hiddenAt': '2026-12-04'},
          'gone.user',
          'Old.One',
          7,
          {'username': 'bad.date', 'reason': 'nope', 'hiddenAt': 'yesterday'},
        ],
        'threads': 'not a list',
      });
      final ig = data['instagram']!;
      expect(ig.map((e) => e.username), ['gone.user', 'old.one', 'bad.date']);
      expect(ig[0].reason, HideReason.renamed);
      expect(ig[0].hiddenAt, '2026-12-04');
      expect(ig[1].reason, HideReason.unknown);
      expect(ig[2].reason, HideReason.unknown);
      expect(ig[2].hiddenAt, isNull);
      expect(data['threads'], isEmpty);
    });

    test('returns empty lists for anything that is not a map', () {
      expect(parseHiddenAccounts(null)['instagram'], isEmpty);
      expect(parseHiddenAccounts([1, 2])['threads'], isEmpty);
    });
  });

  group('HiddenAccountsStore', () {
    test('has no list until something is saved', () async {
      final store = HiddenAccountsStore();
      expect(await store.load(), isNull);
      expect(store.count, 0);
    });

    test('saves what the web sends without echoing it back', () async {
      final store = HiddenAccountsStore();
      var notified = 0;
      store.addListener(() => notified++);
      await store.handleWebMessage(jsonEncode({
        'type': 'hidden_accounts_changed',
        'data': {
          'instagram': [
            {'username': 'a', 'reason': 'inactive', 'hiddenAt': '2026-12-01'}
          ]
        },
      }));
      expect(notified, 1);
      expect(store.lastChangeFromApp, isFalse);
      expect(store.names('instagram'), {'a'});

      // 다시 읽어도 남아 있습니다.
      final reloaded = HiddenAccountsStore();
      await reloaded.load();
      expect(reloaded.entries('instagram').single.reason, HideReason.inactive);
    });

    test('ignores other messages and broken JSON', () async {
      final store = HiddenAccountsStore();
      await store.handleWebMessage('{"type":"something_else","data":{}}');
      await store.handleWebMessage('{not json');
      expect(store.data, isNull);
    });

    test('hides, unhides and restores from app screens', () async {
      final store = HiddenAccountsStore();
      await store.hide('instagram', '@B', HideReason.other, now: DateTime(2026, 12, 4));
      await store.hide('instagram', 'a', HideReason.renamed, now: DateTime(2026, 12, 5));
      expect(store.lastChangeFromApp, isTrue);
      expect(store.entries('instagram').map((e) => e.username), ['a', 'b']);
      expect(store.entries('instagram').last.hiddenAt, '2026-12-04');

      final removed = store.entries('instagram').last;
      await store.unhide('instagram', 'B');
      expect(store.names('instagram'), {'a'});
      await store.restore('instagram', removed);
      expect(store.entries('instagram').first.username, 'b');
      expect(store.entries('instagram').first.reason, HideReason.other);
      expect(store.count, 2);
    });

    test("leaves out of comparisons all but accounts hidden with 'just remove' before the newer record", () async {
      final store = HiddenAccountsStore();
      await store.hide('instagram', 'gone', HideReason.inactive, now: DateTime(2026, 12, 3));
      await store.hide('instagram', 'old.friend', HideReason.other, now: DateTime(2026, 12, 3));
      await store.hide('instagram', 'just.now', HideReason.other, now: DateTime(2026, 12, 20));
      expect(store.notUnfollowNames('instagram', newer: DateTime(2026, 12, 15)), {'gone', 'just.now'});
      expect(store.notUnfollowNames('instagram', newer: DateTime(2026, 12, 3)), {'gone', 'old.friend', 'just.now'});
      expect(store.notUnfollowNames('instagram'), store.names('instagram'));
    });
  });
}
