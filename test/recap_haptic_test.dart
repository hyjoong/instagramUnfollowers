import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/recap/recap_haptic.dart';

void main() {
  test('알려진 진동 종류만 받는다', () {
    expect(parseRecapHapticMessage('tick'), RecapHaptic.tick);
    expect(parseRecapHapticMessage('reveal'), RecapHaptic.reveal);
    expect(parseRecapHapticMessage('heavy'), isNull);
    expect(parseRecapHapticMessage(''), isNull);
  });

  test('요청한 진동을 내고, 짧은 간격의 연속 요청은 건너뛴다', () async {
    final played = <RecapHaptic>[];
    var clock = DateTime(2026, 12, 4, 12);
    final handler = RecapHapticHandler(
      player: (h) async => played.add(h),
      now: () => clock,
    );

    expect(await handler.handle('tick'), isTrue);
    clock = clock.add(const Duration(milliseconds: 30));
    expect(await handler.handle('tick'), isFalse);
    clock = clock.add(const Duration(milliseconds: 100));
    expect(await handler.handle('reveal'), isTrue);
    expect(await handler.handle('nope'), isFalse);
    expect(played, [RecapHaptic.tick, RecapHaptic.reveal]);
  });

  test('진동을 못 내도 예외를 밖으로 던지지 않는다', () async {
    final handler =
        RecapHapticHandler(player: (_) async => throw Exception('no vibrator'));
    expect(await handler.handle('tick'), isFalse);
  });
}
