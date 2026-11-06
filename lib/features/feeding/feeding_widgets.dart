import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../broods/broods_repository.dart';
import '../eggs/eggs_repository.dart';
import '../household/home_screen.dart';
import '../incubator/incubator_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/catalog_screens.dart';
import '../comments/comments_screen.dart';
import 'feeding_detail_screen.dart';
import 'feeding_repository.dart';

String planSummary(AppLocalizations l10n, FeedingPlan plan) {
  final parts = <String>[
    if (plan.food.isNotEmpty) plan.food,
    if (plan.amount.isNotEmpty) plan.amount,
    if (plan.times.isNotEmpty) plan.times.join(', '),
    if (plan.notes.isNotEmpty) plan.notes,
  ];
  return parts.isEmpty ? l10n.noFeedingPlan : parts.join(' · ');
}

Future<FeedingPlan?> showPlanEditor(
  BuildContext context, {
  required String title,
  FeedingPlan? initial,
}) {
  final l10n = AppLocalizations.of(context);
  final food = TextEditingController(text: initial?.food ?? '');
  final amount = TextEditingController(text: initial?.amount ?? '');
  final notes = TextEditingController(text: initial?.notes ?? '');
  final times = <String>[...?initial?.times];

  return showDialog<FeedingPlan>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: food,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.feedFood),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amount,
              decoration: InputDecoration(
                labelText: l10n.feedAmount,
                hintText: l10n.feedAmountHint,
              ),
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.feedTimes),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final t in times)
                    InputChip(
                      label: Text(t),
                      onDeleted: () => setState(() => times.remove(t)),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add),
                    label: Text(l10n.addTime),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 8, minute: 0),
                      );
                      if (picked == null) return;
                      final value =
                          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                      if (!times.contains(value)) {
                        setState(() => times.add(value));
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notes,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.feedNotes),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              FeedingPlan(
                food: food.text,
                amount: amount.text,
                times: [...times]..sort(),
                notes: notes.text,
              ),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
}

/// Default feeding plan on a kind's detail screen.
class KindFeedingSection extends ConsumerWidget {
  const KindFeedingSection({super.key, required this.kind});

  final CatalogItem kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(canEditProvider);
    final plan = ref.watch(feedingPlansProvider).value?[kind.id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.feedingPlan,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (canEdit)
              TextButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.edit),
                onPressed: () async {
                  final result = await showPlanEditor(
                    context,
                    title: l10n.feedingPlan,
                    initial: plan,
                  );
                  if (result == null) return;
                  ref
                      .read(feedingRepositoryProvider)
                      ?.savePlan(kind.id, result);
                },
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            plan == null || plan.isEmpty
                ? l10n.noFeedingPlan
                : planSummary(l10n, plan),
          ),
        ),
      ],
    );
  }
}

/// Opens the editor for a hutch-specific plan of [kind].
Future<void> editHutchPlan(
  BuildContext context,
  WidgetRef ref, {
  required CatalogItem hutch,
  required CatalogItem kind,
}) async {
  final l10n = AppLocalizations.of(context);
  final linkId = AnimalsRepository.linkId(hutch.id, kind.id);
  final plans =
      ref.read(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
  final result = await showPlanEditor(
    context,
    title: '${l10n.feedingPlan} · ${hutch.name}',
    initial: plans[linkId] ?? plans[kind.id],
  );
  if (result == null) return;
  final repo = ref.read(feedingRepositoryProvider);
  if (result.isEmpty) {
    repo?.deletePlan(linkId);
  } else {
    repo?.savePlan(linkId, result);
  }
}

/// Today's feeding list, grouped by hutch. Everyone, sitters included, can tick items off.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final day = dayKey(DateTime.now());
    final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where((l) => l.count > 0)
        .toList();
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final kinds =
        ref.watch(itemsProvider(CatalogKind.kinds)).value ??
        const <CatalogItem>[];
    final plans =
        ref.watch(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
    final checks =
        ref.watch(feedingChecksProvider(day)).value ??
        const <String, FeedingCheck>{};

    var total = 0;
    var done = 0;
    final groups = <(CatalogItem, List<Widget>)>[];
    for (final hutch in hutches) {
      final rows = <Widget>[];
      for (final link in links.where((l) => l.hutchId == hutch.id)) {
        final kind = kinds.where((k) => k.id == link.kindId).firstOrNull;
        final plan = effectivePlan(plans, hutch.id, link.kindId);
        if (kind == null || plan == null) continue;
        for (var slot = 0; slot < plan.times.length; slot++) {
          final check = checks[checkId(day, link.id, slot)];
          final s = slot;
          total++;
          if (check != null) done++;
          rows.add(
            _FeedCard(
              time: plan.times[slot],
              kind: kind,
              count: link.count,
              plan: plan,
              check: check,
              onToggle: () => toggleFeedingCheck(
                ref,
                day: day,
                linkId: link.id,
                slot: s,
                checked: check == null,
              ),
              onOpen: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => FeedingDetailScreen(
                    hutchId: hutch.id,
                    kindId: link.kindId,
                  ),
                ),
              ),
            ),
          );
        }
      }
      if (rows.isNotEmpty) groups.add((hutch, rows));
    }

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.greetingMorning
        : hour < 18
        ? l10n.greetingAfternoon
        : l10n.greetingEvening;

    final broods = (ref.watch(broodsProvider).value ?? const <Brood>[])
        .where((b) => b.statusOn(DateTime.now()) == BroodStatus.active)
        .toList();
    final eggsToday =
        ref.watch(eggLogsProvider).value?[dayKey(DateTime.now())] ?? 0;
    final tabs = ref.read(tabIndexProvider.notifier);
    final kindsForBroods =
        ref.watch(itemsProvider(CatalogKind.kinds)).value ??
        const <CatalogItem>[];
    final now = DateTime.now();
    final broodCaption = broods.isEmpty
        ? l10n.nobodyBrooding
        : broods.length == 1
        ? '${kindsForBroods.where((k) => k.id == broods.first.kindId).firstOrNull?.name ?? ''} · '
              '${l10n.broodDayOf(broods.first.dayNumberOn(now)!, broods.first.days)}'
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
        actions: [
          IconButton(
            tooltip: l10n.activity,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ActivityScreen()),
            ),
          ),
          IconButton(
            tooltip: l10n.comments,
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const CommentsScreen()),
            ),
          ),
          IconButton(
            tooltip: l10n.openSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          TileGrid(
            children: [
              StatTile(
                icon: Icons.egg_outlined,
                label: l10n.todayEggs,
                value: '$eggsToday',
                caption: l10n.eggsToday,
                accent: sunnyDark,
                onTap: () => tabs.select(tabEggs),
              ),
              StatTile(
                icon: Icons.egg_alt_outlined,
                label: l10n.brooding,
                value: '${broods.length}',
                caption: broodCaption,
                accent: berry,
                onTap: () => tabs.select(tabBrooding),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.checklist, size: 20, color: berry),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.todayTasks,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        if (total > 0)
                          Text(
                            '$done/$total',
                            style: theme.textTheme.titleMedium,
                          ),
                      ],
                    ),
                  ),
                  if (total > 0) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: done / total,
                        minHeight: 8,
                      ),
                    ),
                    if (done == total)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.allDone,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                  ],
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.nothingToFeed,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final (hutch, rows) in groups) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.place, size: 20, color: berry),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hutchLabel(hutch, places),
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final row in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: row,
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

class _FeedCard extends StatelessWidget {
  const _FeedCard({
    required this.time,
    required this.kind,
    required this.count,
    required this.plan,
    required this.check,
    required this.onToggle,
    required this.onOpen,
  });

  final String time;
  final CatalogItem kind;
  final int count;
  final FeedingPlan plan;
  final FeedingCheck? check;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = check != null;
    final details = [
      if (plan.food.isNotEmpty) plan.food,
      if (plan.amount.isNotEmpty) plan.amount,
    ].join(' · ');

    return Card(
      color: done
          ? theme.colorScheme.primary.withValues(alpha: 0.12)
          : theme.colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ItemThumb(ownerId: kind.id, icon: Icons.pets, size: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$time · ${kind.name}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      l10n.animalsCount(count),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (details.isNotEmpty)
                      Text(details, style: theme.textTheme.bodyMedium),
                    if (done)
                      Text(
                        l10n.doneBy(check!.byName),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 1.5,
                child: Checkbox(
                  value: done,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (_) => onToggle(),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
