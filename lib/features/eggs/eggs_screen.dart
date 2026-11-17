import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/main_nav_bar.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/hutch_picker.dart';
import 'egg_stats.dart';
import 'eggs_repository.dart';

int isoWeekNumber(DateTime d) {
  final thursday = dateOnly(d)
      .add(Duration(days: DateTime.thursday - d.weekday));
  final firstThursday = DateTime(thursday.year, 1, 4);
  final firstWeekThursday = firstThursday.add(
    Duration(days: DateTime.thursday - firstThursday.weekday),
  );
  return 1 + thursday.difference(firstWeekThursday).inDays ~/ 7;
}

String periodLabel(BuildContext context, EggPeriod period, DateTime start) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  return switch (period) {
    EggPeriod.day => DateFormat.yMMMEd(locale).format(start),
    EggPeriod.week => '${l10n.weekLabel(isoWeekNumber(start))} · ${start.year}',
    EggPeriod.month => toBeginningOfSentenceCase(
      DateFormat.yMMMM(locale).format(start),
    ),
    EggPeriod.year => '${start.year}',
  };
}

class EggsScreen extends ConsumerStatefulWidget {
  const EggsScreen({super.key});

  @override
  ConsumerState<EggsScreen> createState() => _EggsScreenState();
}

class _EggsScreenState extends ConsumerState<EggsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final allDays = ref.watch(eggLogsProvider).value ?? const <String, int>{};
    final byPlace =
        ref.watch(eggsByPlaceProvider).value ??
        const <String, Map<String, int>>{};
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final place = currentPlace(places, ref.watch(selectedPlaceProvider));
    final placeId = place?.id;
    // Eggs logged before addresses existed count for the first address.
    final days = place == null
        ? allDays
        : eggsForPlace(allDays, byPlace, place.id, place.id == places.first.id);
    final now = DateTime.now();
    final today = dateOnly(now);
    final todayCount = eggsOnDay(days, today);
    final lastYearDay = sameDayLastYear(today);
    final lastYear = DateTime(today.year - 1);
    final weekLastYear = startOfWeek(lastYearDay);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.eggs),
        actions: [
          IconButton(
            tooltip: l10n.history,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const _EggsHistoryPage()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const PlaceFilter(),
          Card(
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.eggsToday,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  EggCounter(
                    day: today,
                    count: todayCount,
                    onDark: true,
                    placeId: placeId,
                    canRemove: todayCount > 0,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TileGrid(
            children: [
              StatTile(
                icon: Icons.view_week_outlined,
                label: l10n.eggsThisWeek,
                value: '${sumRange(days, startOfWeek(today), today)}',
              ),
              StatTile(
                icon: Icons.calendar_month_outlined,
                label: l10n.eggsThisMonth,
                value:
                    '${sumRange(days, DateTime(today.year, today.month), today)}',
              ),
              StatTile(
                icon: Icons.event_outlined,
                label: l10n.eggsThisYear,
                value: '${sumRange(days, DateTime(today.year), today)}',
              ),
              StatTile(
                icon: Icons.history,
                label: l10n.eggsSameDayLastYear,
                value: '${eggsOnDay(days, lastYearDay)}',
                caption: DateFormat.yMMMd(
                  Localizations.localeOf(context).toString(),
                ).format(lastYearDay),
                accent: sunnyDark,
              ),
              StatTile(
                icon: Icons.history_toggle_off,
                label: l10n.eggsSameWeekLastYear,
                value:
                    '${sumRange(days, weekLastYear, weekLastYear.add(const Duration(days: 6)))}',
                caption:
                    '${l10n.weekLabel(isoWeekNumber(weekLastYear))} · ${weekLastYear.year}',
                accent: sunnyDark,
              ),
              StatTile(
                icon: Icons.date_range_outlined,
                label: l10n.eggsSameMonthLastYear,
                value:
                    '${sumRange(days, DateTime(lastYearDay.year, lastYearDay.month), DateTime(lastYearDay.year, lastYearDay.month + 1, 0))}',
                caption: periodLabel(context, EggPeriod.month, lastYearDay),
                accent: sunnyDark,
              ),
              StatTile(
                icon: Icons.inventory_2_outlined,
                label: l10n.eggsLastYear,
                value:
                    '${sumRange(days, lastYear, DateTime(lastYear.year, 12, 31))}',
                caption: '${lastYear.year}',
                accent: sunnyDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Big number with minus and plus buttons; writes increments for [day].
class EggCounter extends ConsumerWidget {
  const EggCounter({
    super.key,
    required this.day,
    required this.count,
    this.onDark = false,
    this.placeId,
    required this.canRemove,
  });

  final DateTime day;
  final int count;
  final bool onDark;

  /// Location the eggs are assigned to; null for eggs without a location.
  final String? placeId;
  final bool canRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repo = ref.watch(eggsRepositoryProvider);
    final style = onDark
        ? IconButton.styleFrom(
            backgroundColor: theme.colorScheme.onPrimary,
            foregroundColor: theme.colorScheme.primary,
            disabledBackgroundColor: theme.colorScheme.onPrimary.withValues(
              alpha: 0.3,
            ),
          )
        : null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton.filled(
          tooltip: l10n.removeEgg,
          style: style,
          iconSize: 32,
          icon: const Icon(Icons.remove),
          onPressed: canRemove
              ? () => repo?.add(day, -1, placeId: placeId)
              : null,
        ),
        Text(
          '$count',
          style: theme.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: onDark ? theme.colorScheme.onPrimary : null,
          ),
        ),
        IconButton.filled(
          tooltip: l10n.addEgg,
          style: style,
          iconSize: 32,
          icon: const Icon(Icons.add),
          onPressed: () => repo?.add(day, 1, placeId: placeId),
        ),
      ],
    );
  }
}

/// Lets the user correct the count of a past (or current) day.
Future<void> showEggEditor(
  BuildContext context,
  WidgetRef ref,
  DateTime day,
  int current, {
  String? placeId,
}) async {
  final l10n = AppLocalizations.of(context);
  var value = current;
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(periodLabel(context, EggPeriod.day, day)),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton.filled(
              iconSize: 32,
              icon: const Icon(Icons.remove),
              onPressed: value > 0 ? () => setState(() => value--) : null,
            ),
            Text('$value', style: Theme.of(context).textTheme.displaySmall),
            IconButton.filled(
              iconSize: 32,
              icon: const Icon(Icons.add),
              onPressed: () => setState(() => value++),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  if (saved == true) {
    ref
        .read(eggsRepositoryProvider)
        ?.add(day, value - current, placeId: placeId);
  }
}

/// Eggs per day for one address; [takesUnassigned] adds eggs that were never given an address.
Map<String, int> eggsForPlace(
  Map<String, int> allDays,
  Map<String, Map<String, int>> byPlace,
  String placeId,
  bool takesUnassigned,
) {
  final result = <String, int>{};
  for (final e in allDays.entries) {
    final perPlace = byPlace[e.key] ?? const <String, int>{};
    final unassigned = e.value - perPlace.values.fold<int>(0, (a, b) => a + b);
    final count = (perPlace[placeId] ?? 0) + (takesUnassigned ? unassigned : 0);
    if (count != 0) result[e.key] = count;
  }
  return result;
}

/// Egg totals per day/week/month/year, with day editing.
class _EggsHistoryPage extends ConsumerStatefulWidget {
  const _EggsHistoryPage();

  @override
  ConsumerState<_EggsHistoryPage> createState() => _EggsHistoryPageState();
}

class _EggsHistoryPageState extends ConsumerState<_EggsHistoryPage> {
  EggPeriod _period = EggPeriod.day;

  Future<void> _pickDay(Map<String, int> days, String? placeId) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    await showEggEditor(
      context,
      ref,
      picked,
      eggsOnDay(days, picked),
      placeId: placeId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final allDays = ref.watch(eggLogsProvider).value ?? const <String, int>{};
    final byPlace =
        ref.watch(eggsByPlaceProvider).value ??
        const <String, Map<String, int>>{};
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final place = currentPlace(places, ref.watch(selectedPlaceProvider));
    final placeId = place?.id;
    final days = place == null
        ? allDays
        : eggsForPlace(allDays, byPlace, place.id, place.id == places.first.id);
    final totals = totalsByPeriod(days, _period);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.history)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.eggsOverview,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.editEggs,
                        icon: const Icon(Icons.edit_calendar_outlined),
                        onPressed: () => _pickDay(days, placeId),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<EggPeriod>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: EggPeriod.day,
                          label: Text(l10n.periodDay),
                        ),
                        ButtonSegment(
                          value: EggPeriod.week,
                          label: Text(l10n.periodWeek),
                        ),
                        ButtonSegment(
                          value: EggPeriod.month,
                          label: Text(l10n.periodMonth),
                        ),
                        ButtonSegment(
                          value: EggPeriod.year,
                          label: Text(l10n.periodYear),
                        ),
                      ],
                      selected: {_period},
                      onSelectionChanged: (s) =>
                          setState(() => _period = s.first),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (totals.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          l10n.noEggsYet,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  for (final (start, count) in totals) ...[
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(periodLabel(context, _period, start)),
                      trailing: Text(
                        l10n.eggsCount(count),
                        style: theme.textTheme.titleMedium,
                      ),
                      onTap: _period == EggPeriod.day
                          ? () => showEggEditor(
                              context,
                              ref,
                              start,
                              count,
                              placeId: placeId,
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
