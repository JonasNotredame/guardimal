import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import '../catalog/catalog_repository.dart';
import '../comments/comments_screen.dart';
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
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: food,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.feedFood),
              ),
              TextField(
                controller: amount,
                decoration: InputDecoration(labelText: l10n.feedAmount, hintText: l10n.feedAmountHint),
              ),
              const SizedBox(height: 16),
              Text(l10n.feedTimes, style: Theme.of(context).textTheme.labelLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in times)
                    InputChip(label: Text(t), onDeleted: () => setState(() => times.remove(t))),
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
                      if (!times.contains(value)) setState(() => times.add(value));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notes,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.feedNotes),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)),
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
            Expanded(child: Text(l10n.feedingPlan, style: Theme.of(context).textTheme.titleMedium)),
            if (canEdit)
              TextButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.edit),
                onPressed: () async {
                  final result =
                      await showPlanEditor(context, title: l10n.feedingPlan, initial: plan);
                  if (result == null) return;
                  ref.read(feedingRepositoryProvider)?.savePlan(kind.id, result);
                },
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(plan == null || plan.isEmpty ? l10n.noFeedingPlan : planSummary(l10n, plan)),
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
  final plans = ref.read(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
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
    final day = dayKey(DateTime.now());
    final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where((l) => l.count > 0)
        .toList();
    final hutches = ref.watch(itemsProvider(CatalogKind.hutches)).value ?? const <CatalogItem>[];
    final places = ref.watch(itemsProvider(CatalogKind.places)).value ?? const <CatalogItem>[];
    final kinds = ref.watch(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
    final plans = ref.watch(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
    final checks = ref.watch(feedingChecksProvider(day)).value ?? const <String, FeedingCheck>{};

    final groups = <(CatalogItem, List<Widget>)>[];
    for (final hutch in hutches) {
      final rows = <Widget>[];
      for (final link in links.where((l) => l.hutchId == hutch.id)) {
        final kind = kinds.where((k) => k.id == link.kindId).firstOrNull;
        final plan = effectivePlan(plans, hutch.id, link.kindId);
        if (kind == null || plan == null) continue;
        for (var slot = 0; slot < plan.times.length; slot++) {
          final id = checkId(day, link.id, slot);
          final check = checks[id];
          final s = slot;
          rows.add(CheckboxListTile(
            value: check != null,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('${plan.times[slot]} · ${link.count}× ${kind.name}',
                style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text([
              if (plan.food.isNotEmpty) plan.food,
              if (plan.amount.isNotEmpty) plan.amount,
              if (plan.notes.isNotEmpty) plan.notes,
              if (check != null) l10n.doneBy(check.byName),
            ].join(' · ')),
            onChanged: (v) {
              final actor = currentActor(ref);
              if (actor == null) return;
              ref.read(feedingRepositoryProvider)?.setChecked(
                    day: day,
                    linkId: link.id,
                    slot: s,
                    checked: v ?? false,
                    actor: actor,
                  );
            },
          ));
        }
      }
      if (rows.isNotEmpty) groups.add((hutch, rows));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.today),
        actions: [
          IconButton(
            tooltip: l10n.comments,
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const CommentsScreen()),
            ),
          ),
        ],
      ),
      body: groups.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.nothingToFeed, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                for (final (hutch, rows) in groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(hutchLabel(hutch, places),
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  ...rows,
                ],
              ],
            ),
    );
  }
}
