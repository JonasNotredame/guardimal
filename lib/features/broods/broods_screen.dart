import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_widgets.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/catalog_screens.dart';
import '../eggs/egg_stats.dart';
import 'broods_repository.dart';

class BroodTile extends ConsumerWidget {
  const BroodTile({super.key, required this.brood, this.compact = false});

  final Brood brood;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.MMMd(locale);
    final today = DateTime.now();
    final status = brood.statusOn(today);
    final kinds = ref.watch(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
    final hutches = ref.watch(itemsProvider(CatalogKind.hutches)).value ?? const <CatalogItem>[];
    final places = ref.watch(itemsProvider(CatalogKind.places)).value ?? const <CatalogItem>[];
    final kind = kinds.where((k) => k.id == brood.kindId).firstOrNull;
    final hutch = hutches.where((h) => h.id == brood.hutchId).firstOrNull;
    final canEdit = ref.watch(canEditProvider);

    final dayNumber = brood.dayNumberOn(today);
    final headline = switch (status) {
      BroodStatus.active => l10n.broodDayOf(dayNumber!, brood.days),
      BroodStatus.upcoming => l10n.broodStartsIn(brood.daysUntilStartOn(today)),
      BroodStatus.finished => l10n.broodDaysTotal(brood.days),
    };
    final details = [
      l10n.broodPeriod(fmt.format(brood.start), fmt.format(brood.end)),
      if (status == BroodStatus.active) l10n.broodDaysLeft(brood.daysLeftOn(today)),
      if (brood.eggs != null) l10n.eggsCount(brood.eggs!),
      if (hutch != null) hutchLabel(hutch, places),
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      color: status == BroodStatus.finished ? theme.colorScheme.surfaceContainerLow : null,
      child: InkWell(
        onTap: canEdit ? () => showBroodEditor(context, ref, initial: brood) : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ItemThumb(ownerId: brood.kindId, icon: Icons.egg_outlined, size: compact ? 48 : 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kind?.name ?? '', style: theme.textTheme.titleMedium),
                        Text(headline,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: status == BroodStatus.active
                                  ? theme.colorScheme.primary
                                  : null,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
              if (status == BroodStatus.active) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: dayNumber! / brood.days,
                    minHeight: 10,
                    color: sunny,
                    backgroundColor: sunny.withValues(alpha: 0.25),
                  ),
                ),
              ],
              if (!compact || status != BroodStatus.active) ...[
                const SizedBox(height: 8),
                Text(details, style: theme.textTheme.bodySmall),
              ],
              if (!compact && brood.note.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(brood.note, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BroodsScreen extends ConsumerWidget {
  const BroodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canEdit = ref.watch(canEditProvider);
    final broods = ref.watch(broodsProvider).value ?? const <Brood>[];
    final now = DateTime.now();

    List<Brood> byStatus(BroodStatus s) => broods.where((b) => b.statusOn(now) == s).toList();
    final active = byStatus(BroodStatus.active);
    final planned = byStatus(BroodStatus.upcoming);
    final finished = byStatus(BroodStatus.finished)..sort((a, b) => b.end.compareTo(a.end));

    Widget section(String title, List<Brood> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Text('$title (${items.length})', style: theme.textTheme.titleLarge),
              ),
              for (final b in items)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: BroodTile(brood: b)),
            ],
          );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.brooding)),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.addBrood),
              onPressed: () => showBroodEditor(context, ref),
            )
          : null,
      body: broods.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.noBroodsYet, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                section(l10n.broodingNow, active),
                section(l10n.broodingPlanned, planned),
                section(l10n.broodingFinished, finished),
              ],
            ),
    );
  }
}

Future<void> showBroodEditor(BuildContext context, WidgetRef ref, {Brood? initial}) async {
  final l10n = AppLocalizations.of(context);
  final kinds = ref.read(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
  final hutches = ref.read(itemsProvider(CatalogKind.hutches)).value ?? const <CatalogItem>[];
  final places = ref.read(itemsProvider(CatalogKind.places)).value ?? const <CatalogItem>[];
  final repo = ref.read(broodsRepositoryProvider);
  final locale = Localizations.localeOf(context).toString();
  final fmt = DateFormat.yMMMd(locale);

  if (kinds.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        content: Text(l10n.createKindFirstShort),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.close)),
        ],
      ),
    );
    return;
  }
  if (!context.mounted) return;

  var kindId = initial?.kindId ?? kinds.first.id;
  String? hutchId = initial?.hutchId;
  var start = initial?.start ?? dateOnly(DateTime.now());
  var days = initial?.days ?? 21;
  var end = initial?.end ?? endFromDays(start, days);
  final eggs = TextEditingController(text: initial?.eggs?.toString() ?? '');
  final note = TextEditingController(text: initial?.note ?? '');

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(initial == null ? l10n.addBrood : l10n.editBrood),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: kindId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.animalKind),
                items: [
                  for (final k in kinds) DropdownMenuItem(value: k.id, child: Text(k.name)),
                ],
                onChanged: (v) => setState(() => kindId = v ?? kindId),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: hutchId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.broodWhere),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l10n.broodNoLocation)),
                  for (final h in hutches)
                    DropdownMenuItem<String?>(
                      value: h.id,
                      child: Text(hutchLabel(h, places), overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => hutchId = v),
              ),
              const SizedBox(height: 8),
              Text(l10n.broodHint, style: Theme.of(context).textTheme.bodySmall),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.broodStart),
                trailing: Text(fmt.format(start)),
                onTap: () async {
                  final p = await showDatePicker(
                    context: context,
                    initialDate: start,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (p != null) {
                    setState(() {
                      start = p;
                      end = endFromDays(start, days);
                    });
                  }
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.broodEnd),
                trailing: Text(fmt.format(end)),
                onTap: () async {
                  final p = await showDatePicker(
                    context: context,
                    initialDate: end.isBefore(start) ? start : end,
                    firstDate: start,
                    lastDate: DateTime(2100),
                  );
                  if (p != null) {
                    setState(() {
                      end = p;
                      days = daysBetween(start, end);
                    });
                  }
                },
              ),
              Row(
                children: [
                  Expanded(child: Text('${l10n.broodDays}: $days')),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: days > 1
                        ? () => setState(() {
                              days--;
                              end = endFromDays(start, days);
                            })
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setState(() {
                      days++;
                      end = endFromDays(start, days);
                    }),
                  ),
                ],
              ),
              TextField(
                controller: eggs,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.broodEggs),
              ),
              const SizedBox(height: 12),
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
              onPressed: () {
                repo?.delete(initial.id);
                Navigator.pop(dialogContext);
              },
              child: Text(l10n.delete),
            ),
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.save)),
        ],
      ),
    ),
  );
  final eggCount = int.tryParse(eggs.text.trim());
  final noteText = note.text;
  if (result != true) return;
  repo?.save(Brood(
    id: initial?.id ?? '',
    kindId: kindId,
    hutchId: hutchId,
    start: start,
    end: end,
    eggs: eggCount,
    note: noteText,
  ));
}
