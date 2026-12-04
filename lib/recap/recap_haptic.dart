import 'package:flutter/services.dart';

/// 연말 결산 화면에서 장을 넘길 때 웹이 진동을 요청하는 JS 채널 이름.
/// 웹은 `window.RecapHaptic`이 있을 때만 메시지를 보냅니다.
const recapHapticChannelName = 'RecapHaptic';

/// 웹이 보낼 수 있는 진동 종류.
/// `tick`: 장 넘김(가벼운 선택 진동), `reveal`: 유형 공개 같은 큰 장면(중간 세기).
enum RecapHaptic { tick, reveal }

/// 웹 메시지를 진동 종류로 바꿉니다. 모르는 값이면 null을 돌려 무시합니다.
RecapHaptic? parseRecapHapticMessage(String message) => switch (message) {
      'tick' => RecapHaptic.tick,
      'reveal' => RecapHaptic.reveal,
      _ => null,
    };

/// 진동을 실제로 일으키는 쪽. 테스트에서 바꿔 끼울 수 있게 나눴습니다.
typedef RecapHapticPlayer = Future<void> Function(RecapHaptic haptic);

Future<void> _playSystemHaptic(RecapHaptic haptic) => switch (haptic) {
      RecapHaptic.tick => HapticFeedback.selectionClick(),
      RecapHaptic.reveal => HapticFeedback.mediumImpact(),
    };

/// 웹의 진동 요청을 받아 처리합니다. 빠르게 연달아 넘길 때 진동이 뭉개지지 않게
/// [minInterval] 안에 들어온 요청은 버립니다.
class RecapHapticHandler {
  RecapHapticHandler({
    RecapHapticPlayer player = _playSystemHaptic,
    DateTime Function() now = DateTime.now,
    this.minInterval = const Duration(milliseconds: 80),
  })  : _player = player,
        _now = now;

  final RecapHapticPlayer _player;
  final DateTime Function() _now;
  final Duration minInterval;
  DateTime? _last;

  /// 진동을 냈으면 true, 형식이 틀렸거나 너무 잦아 건너뛰었으면 false.
  Future<bool> handle(String message) async {
    final haptic = parseRecapHapticMessage(message);
    if (haptic == null) return false;
    final now = _now();
    final last = _last;
    if (last != null && now.difference(last) < minInterval) return false;
    _last = now;
    try {
      await _player(haptic);
    } catch (_) {
      // 진동을 못 내는 기기여도 결산 화면에는 영향이 없게 조용히 넘깁니다.
      return false;
    }
    return true;
  }
}
