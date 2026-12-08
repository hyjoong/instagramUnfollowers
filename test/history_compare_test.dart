import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/history/history_compare.dart';

Map<String, dynamic> entry({
  required String id,
  String? exportDate,
  String timestamp = '2026-11-08T10:00:00.000Z',
  List<String> unfollowers = const [],
  Map<String, String> fans = const {},
  Map<String, String> mutuals = const {},
}) =>
    {
      'id': id,
      'timestamp': timestamp,
      if (exportDate != null) 'exportDate': exportDate,
      'unfollowers': [for (final u in unfollowers) {'username': u}],
      'fans': [
        for (final e in fans.entries) {'username': e.key, 'followedDate': e.value}
      ],
      'mutualFollows': [
        for (final e in mutuals.entries)
          {'username': e.key, 'relationshipDate': e.value}
      ],
    };

void main() {
  test('rebuilds followers from fans and mutual follows', () {
    final s = HistorySnapshot.fromJson(entry(
      id: '1',
      exportDate: '2026-11-06',
      unfollowers: ['x'],
      fans: {'a': '2026-01-01T00:00:00Z'},
      mutuals: {'m': '2026-01-02T00:00:00Z'},
    ));
    expect(s.followers, {'a', 'm'});
    expect(s.following, {'x', 'm'});
    expect(s.date, DateTime(2026, 11, 6));
    expect(s.dateFromFileName, isTrue);
  });

  test('compares in time order whatever order the records are given', () {
    final oct = HistorySnapshot.fromJson(entry(
        id: '200', exportDate: '2026-10-01', fans: {'a': '2026-01-01T00:00:00Z', 'b': '2026-01-02T00:00:00Z'}));
    final nov = HistorySnapshot.fromJson(entry(
        id: '100', exportDate: '2026-11-06', fans: {'b': '2026-01-02T00:00:00Z', 'c': '2026-03-01T00:00:00Z'}));
    for (final diff in [compareSnapshots(oct, nov), compareSnapshots(nov, oct)]) {
      expect(diff.older.id, '200');
      expect(diff.lostFollowers, ['a']);
      expect(diff.newFollowers, ['c']);
      expect(diff.followerChange, 0);
    }
  });

  test('a renamed follower is matched by follow time', () {
    final before = HistorySnapshot.fromJson(entry(
        id: '1', exportDate: '2026-10-01', fans: {'old_name': '2026-01-01T10:00:00Z', 'gone': '2026-02-01T00:00:00Z'}));
    final after = HistorySnapshot.fromJson(entry(
        id: '2', exportDate: '2026-11-01', fans: {'new_name': '2026-01-01T10:00:30Z'}));
    final diff = compareSnapshots(before, after);
    expect(diff.renamed.single.from, 'old_name');
    expect(diff.renamed.single.to, 'new_name');
    expect(diff.lostFollowers, ['gone']);
    expect(diff.newFollowers, isEmpty);
  });

  test('two JSON records are paired to the second', () {
    // 둘 다 초까지 있는 기록: 같은 분 안이어도 초가 다르면 다른 사람입니다.
    final before = HistorySnapshot.fromJson(entry(
        id: '1', exportDate: '2026-10-01', fans: {'old_name': '2026-01-01T10:00:23Z', 'gone': '2026-01-01T10:00:41Z'}));
    final after = HistorySnapshot.fromJson(entry(
        id: '2', exportDate: '2026-11-01', fans: {'new_name': '2026-01-01T10:00:23Z', 'fresh': '2026-01-01T10:00:52Z'}));
    final diff = compareSnapshots(before, after);
    expect(diff.renamed.single.from, 'old_name');
    expect(diff.renamed.single.to, 'new_name');
    expect(diff.lostFollowers, ['gone']);
    expect(diff.newFollowers, ['fresh']);
  });

  test('two JSON records tell apart follows in the same minute', () {
    final before = HistorySnapshot.fromJson(entry(
        id: '1', exportDate: '2026-10-01', fans: {'a': '2026-01-01T10:00:05Z', 'b': '2026-01-01T10:00:40Z'}));
    final after = HistorySnapshot.fromJson(entry(
        id: '2', exportDate: '2026-11-01', fans: {'a2': '2026-01-01T10:00:05Z', 'b2': '2026-01-01T10:00:40Z'}));
    final diff = compareSnapshots(before, after);
    expect({for (final r in diff.renamed) r.from: r.to}, {'a': 'a2', 'b': 'b2'});
    expect(diff.lostFollowers, isEmpty);
    expect(diff.newFollowers, isEmpty);
  });

  test('an HTML record (minutes only) still pairs within the minute', () {
    final before = HistorySnapshot.fromJson(entry(
        id: '1', exportDate: '2026-10-01', fans: {'a': '2026-01-01T10:00:00Z', 'b': '2026-01-01T10:00:00Z'}));
    final after = HistorySnapshot.fromJson(entry(
        id: '2', exportDate: '2026-11-01', fans: {'c': '2026-01-01T10:00:37Z'}));
    // 같은 분에 둘이라 누가 c인지 알 수 없어 짝짓지 않습니다.
    expect(compareSnapshots(before, after).renamed, isEmpty);
  });

  test('records without an export date fall back to the analysis time', () {
    final s = HistorySnapshot.fromJson(entry(id: '1', timestamp: '2026-11-07T01:00:00.000Z'));
    expect(s.dateFromFileName, isFalse);
    expect(s.date, DateTime.parse('2026-11-07T01:00:00.000Z').toLocal());
  });

  test('sorts newest export first and detects other accounts', () {
    final a = HistorySnapshot.fromJson(entry(id: '1', exportDate: '2026-09-01', fans: {'a': '', 'b': '', 'c': ''}));
    final b = HistorySnapshot.fromJson(entry(id: '2', exportDate: '2026-11-01', fans: {'a': '', 'b': '', 'd': ''}));
    final other = HistorySnapshot.fromJson(entry(id: '3', exportDate: '2026-10-01', fans: {'p': '', 'q': '', 'r': ''}));
    expect(sortNewestFirst([a, other, b]).map((s) => s.id), ['2', '3', '1']);
    expect(looksLikeSameAccount(a, b), isTrue);
    expect(looksLikeSameAccount(a, other), isFalse);
  });

  test('mutuals gone from both lists are vanished, not lost', () {
    final before = HistorySnapshot.fromJson(entry(
      id: '1',
      exportDate: '2026-10-01',
      unfollowers: ['celeb'],
      fans: {'fan': '2026-01-03T00:00:00Z'},
      mutuals: {'gone': '2026-01-01T00:00:00Z', 'left': '2026-01-02T00:00:00Z', 'stay': '2026-01-04T00:00:00Z'},
    ));
    // left는 나를 언팔했지만 내 팔로잉에는 남아 있고, gone은 양쪽에서 사라졌습니다.
    final after = HistorySnapshot.fromJson(entry(
      id: '2',
      exportDate: '2026-11-01',
      unfollowers: ['celeb', 'left'],
      mutuals: {'stay': '2026-01-04T00:00:00Z'},
    ));
    final diff = compareSnapshots(before, after);
    expect(diff.vanished, ['gone']);
    expect(diff.lostFollowers, ['fan', 'left']);
    expect(diff.uncertainLost, ['fan']);
  });
}
