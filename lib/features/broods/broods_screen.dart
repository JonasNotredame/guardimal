import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/main_nav_bar.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/catalog_screens.dart';
import '../catalog/hutch_picker.dart';
import '../eggs/egg_stats.dart';
import '../incubator/incubator_widgets.dart';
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
    final kinds =
        ref.watch(itemsProvider(CatalogKind.kinds)).value ??
        const <CatalogItem>[];
    final kind = kinds.where((k) => k.id == brood.kindId).firstOrNull;
    final canEdit = ref.watch(canEditProvider);

    final dayNumber = brood.dayNumberOn(today);
    final headline = switch (status) {
      BroodStatus.active => l10n.broodDayOf(dayNumber!, brood.days),
      BroodStatus.upcoming => l10n.broodStartsIn(brood.daysUntilStartOn(today)),
      BroodStatus.finished => l10n.broodDaysTotal(brood.days),
    };
    final details = status == BroodStatus.active
        ? l10n.broodDaysLeft(brood.daysLeftOn(today))
        : l10n.broodPeriod(fmt.format(brood.start), fmt.format(brood.end));

    return Card(
      clipBehavior: Clip.antiAlias,
      color: status == BroodStatus.finished
          ? theme.colorScheme.surfaceContainerLow
          : null,
      child: InkWell(
        onTap: canEdit
            ? () => showBroodEditor(context, ref, initial: brood)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ItemThumb(
                    ownerId: brood.kindId,
                    icon: Icons.egg_outlined,
                    size: compact ? 48 : 56,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kind?.name ?? '',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          headline,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: status == BroodStatus.active
                                ? theme.colorScheme.primary
                                : null,
                          ),
                        ),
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
              const SizedBox(height: 8),
              Text(details, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Finished broods, newest first.
class BroodHistoryScreen extends StatelessWidget {
  const BroodHistoryScreen({super.key, required this.finished});

  final List<Brood> finished;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.history)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: finished.isEmpty
          ? Center(child: Text(l10n.noHistoryYet))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final b in finished)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BroodTile(brood: b),
                  ),
              ],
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
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final place = currentPlace(places, ref.watch(selectedPlaceProvider));
    final broods = (ref.watch(broodsProvider).value ?? const <Brood>[])
        .where(
          (b) => place == null || broodPlaceId(b, hutches, places) == place.id,
        )
        .toList();
    final now = DateTime.now();

    List<Brood> byStatus(BroodStatus s) =>
        broods.where((b) => b.statusOn(now) == s).toList();
    final active = byStatus(BroodStatus.active);
    final planned = byStatus(BroodStatus.upcoming);
    final finished = byStatus(BroodStatus.finished)
      ..sort((a, b) => b.end.compareTo(a.end));

    Widget section(String title, List<Brood> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Text(
                  '$title (${items.length})',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              for (final b in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: BroodTile(brood: b),
                ),
            ],
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.brooding),
        actions: [
          IconButton(
            tooltip: l10n.history,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => BroodHistoryScreen(finished: finished),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.addBrood),
              onPressed: () =>
                  showBroodEditor(context, ref, placeId: place?.id),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          const PlaceFilter(),
          const IncubatorCard(),
          if (active.isEmpty && planned.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(l10n.noBroodsYet, textAlign: TextAlign.center),
            ),
          section(l10n.broodingNow, active),
          section(l10n.broodingPlanned, planned),
        ],
      ),
    );
  }
}

Future<void> showBroodEditor(
  BuildContext context,
  WidgetRef ref, {
  Brood? initial,
  String? placeId,
}) async {
  final l10n = AppLocalizations.of(context);
  final kinds =
      ref.read(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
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
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
    return;
  }
  if (!context.mounted) return;

  var kindId = initial?.kindId ?? kinds.first.id;
  var start = initial?.start ?? dateOnly(DateTime.now());
  var days = initial?.days ?? 21;
  var end = initial?.end ?? endFromDays(start, days);

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(initial == null ? l10n.addBrood : l10n.editBrood),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: kindId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.animalKind),
              items: [
                for (final k in kinds)
                  DropdownMenuItem(value: k.id, child: Text(k.name)),
              ],
              onChanged: (v) => setState(() => kindId = v ?? kindId),
            ),
            const SizedBox(height: 16),
            PickerField(
              label: l10n.broodStart,
              value: fmt.format(start),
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
            const SizedBox(height: 16),
            StepperField(
              label: l10n.broodDays,
              value: days,
              onChanged: (v) => setState(() {
                days = v;
                end = endFromDays(start, days);
              }),
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.broodEnd}: ${fmt.format(end)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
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
  if (result != true) return;
  repo?.save(
    Brood(
      id: initial?.id ?? '',
      kindId: kindId,
      hutchId: initial?.hutchId,
      placeId: initial?.placeId ?? placeId,
      start: start,
      end: end,
      eggs: initial?.eggs,
      note: initial?.note ?? '',
    ),
  );
}

/// Address of a brood; older broods fall back to their location's address, then the first address.
String? broodPlaceId(
  Brood b,
  List<CatalogItem> hutches,
  List<CatalogItem> places,
) {
  if (b.placeId != null) return b.placeId;
  final hutch = hutches.where((h) => h.id == b.hutchId).firstOrNull;
  return hutch?.parentId ?? places.firstOrNull?.id;
}
