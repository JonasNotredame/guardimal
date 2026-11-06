enum EggPeriod { day, week, month, year }

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String eggDayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseEggDay(String key) => DateTime.parse(key);

/// Monday of the week containing [d].
DateTime startOfWeek(DateTime d) {
  final day = dateOnly(d);
  return DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));
}

/// First day of the period that contains [d].
DateTime periodStart(EggPeriod period, DateTime d) => switch (period) {
      EggPeriod.day => dateOnly(d),
      EggPeriod.week => startOfWeek(d),
      EggPeriod.month => DateTime(d.year, d.month),
      EggPeriod.year => DateTime(d.year),
    };

/// Eggs per period, newest period first. [days] maps "yyyy-MM-dd" to a count.
List<(DateTime, int)> totalsByPeriod(Map<String, int> days, EggPeriod period) {
  final totals = <DateTime, int>{};
  for (final e in days.entries) {
    final start = periodStart(period, parseEggDay(e.key));
    totals[start] = (totals[start] ?? 0) + e.value;
  }
  return totals.entries.map((e) => (e.key, e.value)).toList()
    ..sort((a, b) => b.$1.compareTo(a.$1));
}

/// Sum of eggs from [from] to [to], both inclusive.
int sumRange(Map<String, int> days, DateTime from, DateTime to) {
  final a = dateOnly(from);
  final b = dateOnly(to);
  var sum = 0;
  for (final e in days.entries) {
    final d = parseEggDay(e.key);
    if (!d.isBefore(a) && !d.isAfter(b)) sum += e.value;
  }
  return sum;
}

/// The same calendar day a year earlier. 29 February maps to 28 February.
DateTime sameDayLastYear(DateTime d) {
  final year = d.year - 1;
  final lastDay = DateTime(year, d.month + 1, 0).day;
  return DateTime(year, d.month, d.day > lastDay ? lastDay : d.day);
}

int eggsOnDay(Map<String, int> days, DateTime d) => days[eggDayKey(d)] ?? 0;
