import 'package:flutter_test/flutter_test.dart';
import 'package:guardimal/features/broods/broods_repository.dart';
import 'package:guardimal/features/eggs/egg_stats.dart';

void main() {
  final days = {
    '2025-03-03': 4,
    '2025-03-05': 6,
    '2025-03-10': 5,
    '2026-03-04': 7,
  };

  test('totals group by week, month and year, newest first', () {
    expect(totalsByPeriod(days, EggPeriod.week).map((e) => e.$2), [7, 5, 10]);
    expect(totalsByPeriod(days, EggPeriod.month).map((e) => e.$2), [7, 15]);
    expect(totalsByPeriod(days, EggPeriod.year).map((e) => e.$2), [7, 15]);
  });

  test('sumRange is inclusive and sameDayLastYear handles 29 February', () {
    expect(sumRange(days, DateTime(2025, 3, 3), DateTime(2025, 3, 5)), 10);
    expect(sameDayLastYear(DateTime(2026, 3, 4)), DateTime(2025, 3, 4));
    expect(sameDayLastYear(DateTime(2024, 2, 29)), DateTime(2023, 2, 28));
  });

  test('a brood counts inclusive days and reports its status', () {
    final start = DateTime(2026, 5, 1);
    final brood = Brood(
      id: 'a',
      kindId: 'k',
      start: start,
      end: endFromDays(start, 21),
    );
    expect(brood.end, DateTime(2026, 5, 21));
    expect(brood.days, 21);
    expect(daysBetween(start, brood.end), 21);
    expect(brood.statusOn(DateTime(2026, 4, 30)), BroodStatus.upcoming);
    expect(brood.dayNumberOn(DateTime(2026, 5, 1, 15)), 1);
    expect(brood.dayNumberOn(DateTime(2026, 5, 21)), 21);
    expect(brood.daysLeftOn(DateTime(2026, 5, 21)), 0);
    expect(brood.statusOn(DateTime(2026, 5, 22)), BroodStatus.finished);
  });
}
