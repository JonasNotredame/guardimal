import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../catalog/catalog_repository.dart';
import 'breeding_repository.dart';

String _dayMonth(BuildContext context, int month, int day) =>
    DateFormat.MMMd(Localizations.localeOf(context).toString()).format(DateTime(2024, month, day));

class KindBreedingSection extends ConsumerWidget {
  const KindBreedingSection({super.key, required this.kind});

  final CatalogItem kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(canEditProvider);
    final plan = ref.watch(breedingPlansProvider).value?[kind.id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.breeding, style: Theme.of(context).textTheme.titleMedium)),
            if (canEdit)
              TextButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.edit),
                onPressed: () async {
                  final result = await _showEditor(context, plan);
                  if (result == null) return;
                  final repo = ref.read(breedingRepositoryProvider);
                  if (result.remove) {
                    repo?.delete(kind.id);
                  } else {
                    repo?.save(kind.id, result.plan!);
                  }
                },
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(plan == null
              ? l10n.noBreedingPlan
              : '${_dayMonth(context, plan.startMonth, plan.startDay)} – '
                  '${_dayMonth(context, plan.endMonth, plan.endDay)} · '
                  '${l10n.checkEveryDays(plan.intervalDays)}'
                  '${plan.note.isEmpty ? '' : '\n${plan.note}'}'),
        ),
      ],
    );
  }
}

class _EditorResult {
  const _EditorResult.save(BreedingPlan this.plan) : remove = false;
  const _EditorResult.remove()
      : plan = null,
        remove = true;

  final BreedingPlan? plan;
  final bool remove;
}

Future<_EditorResult?> _showEditor(BuildContext context, BreedingPlan? initial) {
  final l10n = AppLocalizations.of(context);
  var start = DateTime(2024, initial?.startMonth ?? 3, initial?.startDay ?? 1);
  var end = DateTime(2024, initial?.endMonth ?? 6, initial?.endDay ?? 30);
  var interval = initial?.intervalDays ?? 3;
  final note = TextEditingController(text: initial?.note ?? '');

  Future<DateTime?> pick(BuildContext c, DateTime current) => showDatePicker(
        context: c,
        initialDate: current,
        firstDate: DateTime(2024, 1, 1),
        lastDate: DateTime(2024, 12, 31),
        helpText: l10n.pickDayMonth,
      );

  return showDialog<_EditorResult>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(l10n.breeding),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.breedingStart),
                trailing: Text(_dayMonth(context, start.month, start.day)),
                onTap: () async {
                  final p = await pick(context, start);
                  if (p != null) setState(() => start = p);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.breedingEnd),
                trailing: Text(_dayMonth(context, end.month, end.day)),
                onTap: () async {
                  final p = await pick(context, end);
                  if (p != null) setState(() => end = p);
                },
              ),
              Row(
                children: [
                  Expanded(child: Text(l10n.checkEveryDays(interval))),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: interval > 1 ? () => setState(() => interval--) : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: interval < 60 ? () => setState(() => interval++) : null,
                  ),
                ],
              ),
              TextField(
                controller: note,
                minLines: 1,
            maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.feedNotes),
              ),
            ],
          ),
        ),
        actions: [
          if (initial != null)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, const _EditorResult.remove()),
              child: Text(l10n.delete),
            ),
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              _EditorResult.save(BreedingPlan(
                startMonth: start.month,
                startDay: start.day,
                endMonth: end.month,
                endDay: end.day,
                intervalDays: interval,
                note: note.text,
              )),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
}
