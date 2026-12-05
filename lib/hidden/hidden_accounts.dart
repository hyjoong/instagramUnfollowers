// 사용자가 숨긴 계정(비활성화·탈퇴, 아이디 변경 등)을 앱에 저장합니다.
//
// 숨기기는 웹(분석 결과 화면)에서 하고, 바뀔 때마다 웹이 HiddenAccounts 채널로 전체 목록을 보냅니다.
// 앱은 그 목록을 저장해 두었다가 페이지를 열 때 window.trackFollowsContext.hiddenAccounts로
// 넘겨줍니다. 그래서 웹뷰 저장소가 지워져도 숨긴 계정이 남고, 앱 화면(숨긴 계정 관리, 기록 비교)도
// 같은 목록을 씁니다. 형식은 웹 lib/hidden-accounts.ts와 같습니다.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HideReason { inactive, renamed, other, unknown }

const hiddenNetworks = ['instagram', 'threads'];
const _maxPerNetwork = 2000;

class HiddenEntry {
  const HiddenEntry({required this.username, required this.reason, this.hiddenAt});

  final String username;
  final HideReason reason;

  /// 숨긴 날(YYYY-MM-DD, 기기 시간대). 예전 형식으로 숨긴 계정은 null입니다.
  final String? hiddenAt;

  Map<String, Object?> toJson() =>
      {'username': username, 'reason': reason.name, 'hiddenAt': hiddenAt};
}

String normalizeHiddenUsername(String username) {
  var name = username.trim();
  if (name.startsWith('@')) name = name.substring(1);
  return name.toLowerCase();
}

/// 웹이 보낸 값(또는 저장해 둔 값)을 검사해 네트워크별 목록으로 만듭니다.
/// 알 수 없는 항목은 버리고, 아이디 문자열만 있는 예전 형식은 이유 'unknown'으로 읽습니다.
Map<String, List<HiddenEntry>> parseHiddenAccounts(Object? value) {
  final result = {for (final network in hiddenNetworks) network: <HiddenEntry>[]};
  if (value is! Map) return result;
  for (final network in hiddenNetworks) {
    final list = value[network];
    if (list is! List) continue;
    final seen = <String>{};
    for (final item in list) {
      final raw = item is String
          ? {'username': item}
          : item is Map
              ? item
              : null;
      final rawName = raw?['username'];
      if (rawName is! String) continue;
      final username = normalizeHiddenUsername(rawName);
      if (username.isEmpty || username.length > 100 || !seen.add(username)) continue;
      final reason = HideReason.values.firstWhere(
        (r) => r.name == raw!['reason'],
        orElse: () => HideReason.unknown,
      );
      final hiddenAt = raw!['hiddenAt'];
      result[network]!.add(HiddenEntry(
        username: username,
        reason: reason,
        hiddenAt: hiddenAt is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(hiddenAt)
            ? hiddenAt
            : null,
      ));
      if (result[network]!.length >= _maxPerNetwork) break;
    }
  }
  return result;
}

Map<String, Object> hiddenAccountsToJson(Map<String, List<HiddenEntry>> data) => {
      for (final network in hiddenNetworks)
        network: [for (final e in data[network] ?? const <HiddenEntry>[]) e.toJson()],
    };

/// 숨긴 계정 저장소. 앱 화면들이 같은 목록을 보도록 하나만 씁니다.
/// 기기 시간대 기준 YYYY-MM-DD (웹과 같은 형식)
String _day(DateTime day) =>
    '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';

class HiddenAccountsStore extends ChangeNotifier {
  HiddenAccountsStore({Future<SharedPreferences> Function()? prefs})
      : _prefs = prefs ?? SharedPreferences.getInstance;

  static final instance = HiddenAccountsStore();
  static const prefsKey = 'hidden_accounts';

  final Future<SharedPreferences> Function() _prefs;
  Map<String, List<HiddenEntry>>? _data;
  bool _loaded = false;

  /// 마지막 변경이 앱 화면에서 일어났는지. 그럴 때만 웹뷰에 새 목록을 넘깁니다(웹이 보낸 걸 되돌려 보내지 않음).
  bool lastChangeFromApp = false;

  /// 저장된 목록. 아직 한 번도 저장한 적 없으면 null입니다(웹은 그때 웹뷰 저장소를 씁니다).
  Map<String, List<HiddenEntry>>? get data => _data;

  List<HiddenEntry> entries(String network) => _data?[network] ?? const [];

  Set<String> names(String network) => {for (final e in entries(network)) e.username};

  /// 기록 비교의 '나를 언팔한 사람'에서 뺄 계정입니다. 언팔이 아닌 계정(비활성화·탈퇴, 아이디 변경)은 뺍니다.
  /// '그냥 빼기'로 숨긴 계정은 그 비교의 최신 기록 날([newer]) 전에 숨겼다면 다시 보여 줍니다.
  /// 맞팔·팬 목록에서 숨긴 뒤에 나를 언팔한 경우라서, 놓치지 않게 하려는 것입니다.
  /// 비교를 보고 그 자리에서 숨긴 계정(최신 기록 날 이후에 숨김)은 그대로 뺍니다.
  /// 이유를 모르는 옛 기록은 예전처럼 뺍니다. 웹 lib/hidden-accounts.ts의 notUnfollowNameSet과 같습니다.
  Set<String> notUnfollowNames(String network, {DateTime? newer}) {
    final newerDay = newer == null ? null : _day(newer);
    return {
      for (final e in entries(network))
        if (e.reason != HideReason.other ||
            newerDay == null ||
            e.hiddenAt == null ||
            e.hiddenAt!.compareTo(newerDay) >= 0)
          e.username,
    };
  }

  int get count => hiddenNetworks.fold(0, (sum, n) => sum + entries(n).length);

  Future<Map<String, List<HiddenEntry>>?> load() async {
    if (_loaded) return _data;
    try {
      final raw = (await _prefs()).getString(prefsKey);
      _data = raw == null ? null : parseHiddenAccounts(jsonDecode(raw));
    } catch (e) {
      debugPrint('HiddenAccounts: load failed: $e');
      _data = null;
    }
    _loaded = true;
    return _data;
  }

  /// 웹이 HiddenAccounts 채널로 보낸 메시지를 저장합니다.
  Future<void> handleWebMessage(String message) async {
    try {
      final decoded = jsonDecode(message);
      if (decoded is! Map || decoded['type'] != 'hidden_accounts_changed') return;
      await _save(parseHiddenAccounts(decoded['data']), fromApp: false);
    } catch (e) {
      debugPrint('HiddenAccounts: bad message: $e');
    }
  }

  Future<void> unhide(String network, String username) async {
    await load();
    final name = normalizeHiddenUsername(username);
    final next = {
      for (final n in hiddenNetworks) n: [...entries(n)],
    };
    next[network]!.removeWhere((e) => e.username == name);
    await _save(next, fromApp: true);
  }

  /// 앱 화면(기록 비교)에서 숨깁니다. 최근에 숨긴 계정을 앞에 둡니다.
  Future<void> hide(String network, String username, HideReason reason, {DateTime? now}) async {
    await load();
    final name = normalizeHiddenUsername(username);
    if (name.isEmpty) return;
    final day = now ?? DateTime.now();
    final entry = HiddenEntry(
      username: name,
      reason: reason,
      hiddenAt: _day(day),
    );
    final next = {
      for (final n in hiddenNetworks) n: [...entries(n)],
    };
    next[network] = [entry, ...next[network]!.where((e) => e.username != name)]
        .take(_maxPerNetwork)
        .toList();
    await _save(next, fromApp: true);
  }

  /// 되돌리기용: 예전 항목을 그대로 다시 넣습니다.
  Future<void> restore(String network, HiddenEntry entry) async {
    await load();
    final next = {
      for (final n in hiddenNetworks) n: [...entries(n)],
    };
    next[network] = [entry, ...next[network]!.where((e) => e.username != entry.username)];
    await _save(next, fromApp: true);
  }

  Future<void> _save(Map<String, List<HiddenEntry>> next, {required bool fromApp}) async {
    _data = next;
    _loaded = true;
    lastChangeFromApp = fromApp;
    try {
      await (await _prefs()).setString(prefsKey, jsonEncode(hiddenAccountsToJson(next)));
    } catch (e) {
      debugPrint('HiddenAccounts: save failed: $e');
    }
    notifyListeners();
  }
}
