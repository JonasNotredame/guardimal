import 'package:flutter_test/flutter_test.dart';
import 'package:guardimal/features/breeding/breeding_repository.dart';

void main() {
  test('reminders repeat by interval inside the window', () {
    const plan = BreedingPlan(
      startMonth: 3,
      startDay: 1,
      endMonth: 3,
      endDay: 10,
      intervalDays: 3,
    );
    final dates = reminderDates(plan, DateTime(2026, 1, 1));
    expect(dates.map((d) => d.day), [1, 4, 7, 10]);
    expect(dates.every((d) => d.month == 3 && d.hour == reminderHour), isTrue);
  });

  test('window crossing new year works and past dates are skipped', () {
    const plan = BreedingPlan(
      startMonth: 12,
      startDay: 28,
      endMonth: 1,
      endDay: 3,
      intervalDays: 2,
    );
    final dates = reminderDates(plan, DateTime(2026, 12, 30, 12));
    expect(dates, [
      DateTime(2027, 1, 1, reminderHour),
      DateTime(2027, 1, 3, reminderHour),
    ]);
  });

  test('nothing is scheduled beyond the horizon', () {
    const plan = BreedingPlan(
      startMonth: 3,
      startDay: 1,
      endMonth: 3,
      endDay: 10,
      intervalDays: 1,
    );
    expect(reminderDates(plan, DateTime(2026, 6, 1), horizonDays: 30), isEmpty);
  });
}
