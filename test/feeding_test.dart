import 'package:flutter_test/flutter_test.dart';
import 'package:guardimal/features/feeding/feeding_repository.dart';

void main() {
  const base = FeedingPlan(food: 'Korrels', times: ['08:00']);
  const override = FeedingPlan(food: 'Graan', times: ['09:00', '18:00']);

  test('hutch override wins over kind default', () {
    final plans = {'k1': base, 'h1_k1': override};
    expect(effectivePlan(plans, 'h1', 'k1'), override);
    expect(effectivePlan(plans, 'h2', 'k1'), base);
  });

  test('no plan gives null', () {
    expect(effectivePlan(const {}, 'h1', 'k1'), isNull);
  });

  test('dayKey pads month and day', () {
    expect(dayKey(DateTime(2026, 3, 5)), '2026-03-05');
    expect(checkId('2026-03-05', 'h_k', 1), '2026-03-05_h_k_1');
  });

  test('plan with only drink moments is not empty', () {
    expect(const FeedingPlan().isEmpty, isTrue);
    expect(const FeedingPlan(drinkTimes: ['19:00']).isEmpty, isFalse);
  });

  test('sameAs ignores time order and surrounding spaces', () {
    const a = FeedingPlan(food: 'Korrels ', times: ['18:00', '08:00']);
    const b = FeedingPlan(food: 'Korrels', times: ['08:00', '18:00']);
    expect(a.sameAs(b), isTrue);
    expect(a.sameAs(override), isFalse);
  });
}
