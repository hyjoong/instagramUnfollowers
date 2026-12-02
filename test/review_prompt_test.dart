import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackfollows/review/review_prompt.dart';

class _FakeReview implements ReviewBackend {
  bool available = true;
  bool fails = false;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async {
    if (fails) throw Exception('sheet failed');
    requests++;
  }
}

void main() {
  late DateTime now;
  late _FakeReview backend;

  ReviewPromptController controller() =>
      ReviewPromptController(backend: backend, now: () => now);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 2, 10);
    backend = _FakeReview();
  });

  test('is due on the second successful analysis, not the first', () async {
    final c = controller();
    expect(await c.recordAnalysis(), isFalse);
    expect(await c.recordAnalysis(), isTrue);
    expect(backend.requests, 0, reason: 'recording never opens the sheet');
    expect(await c.request(), isTrue);
    expect(backend.requests, 1);
  });

  test('stays due until a request is made', () async {
    final c = controller();
    await c.recordAnalysis();
    expect(await c.recordAnalysis(), isTrue);
    expect(await c.recordAnalysis(), isTrue);
  });

  test('asks at most once every 90 days', () async {
    final c = controller();
    await c.recordAnalysis();
    await c.recordAnalysis();
    await c.request();

    now = now.add(const Duration(days: 89));
    expect(await c.recordAnalysis(), isFalse);
    now = now.add(const Duration(days: 1));
    expect(await c.recordAnalysis(), isTrue);
  });

  test('is not due when the store review is unavailable', () async {
    backend.available = false;
    final c = controller();
    await c.recordAnalysis();
    expect(await c.recordAnalysis(), isFalse);

    backend.available = true;
    expect(await c.recordAnalysis(), isTrue);
  });

  test('a failed request is not remembered, so the next analysis asks again',
      () async {
    final c = controller();
    await c.recordAnalysis();
    await c.recordAnalysis();
    backend.fails = true;
    expect(await c.request(), isFalse);

    backend.fails = false;
    expect(await c.recordAnalysis(), isTrue);
  });
}
