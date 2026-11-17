import '../../core/main_nav_bar.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_repository.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/hutch_picker.dart';
import '../catalog/catalog_screens.dart';
import '../feeding/feeding_repository.dart';
import 'animals_repository.dart';

String reasonLabel(AppLocalizations l10n, CountReason reason) =>
    switch (reason) {
      CountReason.initial => l10n.reasonInitial,
      CountReason.born => l10n.reasonBorn,
      CountReason.died => l10n.reasonDied,
      CountReason.sold => l10n.reasonSold,
      CountReason.bought => l10n.reasonBought,
      CountReason.moved => l10n.reasonMoved,
      CountReason.other => l10n.reasonOther,
    };

Actor? currentActor(WidgetRef ref) {
  final user = ref.read(authStateProvider).value;
  if (user == null) return null;
  final name = (user.displayName?.isNotEmpty ?? false)
      ? user.displayName!
      : (user.email ?? '');
  return Actor(uid: user.uid, name: name);
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int? min;
  final int? max;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filled(
          iconSize: 32,
          icon: const Icon(Icons.remove),
          onPressed: (min != null && value <= min!)
              ? null
              : () => onChanged(value - 1),
        ),
        SizedBox(
          width: 80,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        IconButton.filled(
          iconSize: 32,
          icon: const Icon(Icons.add),
          onPressed: (max != null && value >= max!)
              ? null
              : () => onChanged(value + 1),
        ),
      ],
    );
  }
}

Future<void> showAddAnimalDialog(
  BuildContext context,
  WidgetRef ref,
  CatalogItem hutch,
) async {
  final l10n = AppLocalizations.of(context);
  final kinds =
      ref.read(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
  final actor = currentActor(ref);
  if (actor == null || !context.mounted) return;

  const newKind = '\u0000new';
  String kindId = kinds.isEmpty ? newKind : kinds.first.id;
  final newName = TextEditingController();
  int count = 1;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(l10n.addAnimals),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: kindId,
              decoration: InputDecoration(labelText: l10n.animalKind),
              items: [
                for (final k in kinds)
                  DropdownMenuItem(value: k.id, child: Text(k.name)),
                DropdownMenuItem(
                  value: newKind,
                  child: Text(
                    '+ ${l10n.addKind}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => kindId = v ?? kindId),
            ),
            if (kindId == newKind) ...[
              const SizedBox(height: 12),
              TextField(
                controller: newName,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.name),
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: 16),
            _Stepper(
              value: count,
              min: 1,
              onChanged: (v) => setState(() => count = v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: kindId == newKind && newName.text.trim().isEmpty
                ? null
                : () => Navigator.pop(dialogContext, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
  final typedName = newName.text.trim();
  if (confirmed != true) return;
  final String resolvedId;
  final String resolvedName;
  if (kindId == newKind) {
    final created = ref
        .read(catalogRepositoryProvider)
        ?.saveItem(CatalogKind.kinds, name: typedName, description: '');
    if (created == null) return;
    resolvedId = created;
    resolvedName = typedName;
  } else {
    final kind = kinds.firstWhere((k) => k.id == kindId);
    resolvedId = kind.id;
    resolvedName = kind.name;
  }
  ref
      .read(animalsRepositoryProvider)
      ?.changeCount(
        hutchId: hutch.id,
        kindId: resolvedId,
        hutchName: hutch.name,
        kindName: resolvedName,
        delta: count,
        reason: CountReason.initial,
        actor: actor,
      );
}

void _markCleaned(WidgetRef ref, CatalogItem hutch, DateTime date) {
  final actor = currentActor(ref);
  if (actor == null) return;
  ref
      .read(catalogRepositoryProvider)
      ?.setLastCleaned(hutch, date, byUid: actor.uid, byName: actor.name);
}

/// Rows of animals in [hutch], sorted by name.
List<(HutchKind, CatalogItem)> _hutchRows(WidgetRef ref, CatalogItem hutch) {
  final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
      .where((l) => l.hutchId == hutch.id);
  final kinds =
      ref.watch(itemsProvider(CatalogKind.kinds)).value ??
      const <CatalogItem>[];
  return [
    for (final link in links)
      if (kinds.where((k) => k.id == link.kindId).firstOrNull case final kind?)
        (link, kind),
  ]..sort((a, b) => a.$2.name.toLowerCase().compareTo(b.$2.name.toLowerCase()));
}

/// The things an owner can do at a location, in one visible bar.
class HutchActionBar extends ConsumerWidget {
  const HutchActionBar({super.key, required this.hutch});

  final CatalogItem hutch;

  Future<void> _withAnimal(
    BuildContext context,
    WidgetRef ref, {
    bool move = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final rows = _hutchRows(ref, hutch);
    if (rows.isEmpty) return;
    var chosen = rows.first;
    if (rows.length > 1) {
      final picked = await showModalBottomSheet<(HutchKind, CatalogItem)>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.pickAnimal,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              for (final row in rows)
                ListTile(
                  leading: ItemThumb(ownerId: row.$2.id, icon: Icons.pets),
                  title: Text(row.$2.name),
                  trailing: Text('${row.$1.count}'),
                  onTap: () => Navigator.pop(sheetContext, row),
                ),
            ],
          ),
        ),
      );
      if (picked == null) return;
      chosen = picked;
    }
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CountSheet(
        hutch: hutch,
        kind: chosen.$2,
        link: chosen.$1,
        startMove: move,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasAnimals = _hutchRows(ref, hutch).isNotEmpty;

    return ActionBar(
      actions: [
        ActionTile(
          icon: Icons.cleaning_services_outlined,
          label: l10n.actionCleaned,
          onTap: () {
            _markCleaned(ref, hutch, DateTime.now());
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.cleanedNow)));
          },
        ),
        ActionTile(
          icon: Icons.pets,
          label: l10n.actionCount,
          onTap: hasAnimals ? () => _withAnimal(context, ref) : null,
        ),
        ActionTile(
          icon: Icons.swap_horiz,
          label: l10n.move,
          onTap: hasAnimals
              ? () => _withAnimal(context, ref, move: true)
              : null,
        ),
      ],
    );
  }
}

class HutchAnimalsSection extends ConsumerWidget {
  const HutchAnimalsSection({super.key, required this.hutch});

  final CatalogItem hutch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rows = _hutchRows(ref, hutch);

    final total = rows.fold(0, (sum, r) => sum + r.$1.count);

    return SectionCard(
      icon: Icons.pets,
      title: '${l10n.animals} ($total)',
      children: [
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l10n.noAnimalsYet),
          ),
        for (final (link, kind) in rows)
          RowTile(
            leading: ItemThumb(ownerId: kind.id, icon: Icons.pets),
            title: kind.name,
            value: '${link.count}',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) =>
                    ItemDetailScreen(kind: CatalogKind.kinds, itemId: kind.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _CountSheet extends ConsumerStatefulWidget {
  const _CountSheet({
    required this.hutch,
    required this.kind,
    required this.link,
    this.startMove = false,
  });

  final CatalogItem hutch;
  final CatalogItem kind;
  final HutchKind link;

  /// Opens the move dialog straight away and closes the sheet when it is dismissed.
  final bool startMove;

  @override
  ConsumerState<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends ConsumerState<_CountSheet> {
  int _delta = 0;
  CountReason? _reason;

  @override
  void initState() {
    super.initState();
    if (widget.startMove) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final moved = await _move();
        if (!moved && mounted) Navigator.pop(context);
      });
    }
  }

  List<CountReason> get _reasons => _delta > 0
      ? const [CountReason.born, CountReason.bought, CountReason.other]
      : const [CountReason.died, CountReason.sold, CountReason.other];

  void _save() {
    final actor = currentActor(ref);
    if (actor == null || _delta == 0) return;
    ref
        .read(animalsRepositoryProvider)
        ?.changeCount(
          hutchId: widget.hutch.id,
          kindId: widget.kind.id,
          hutchName: widget.hutch.name,
          kindName: widget.kind.name,
          delta: _delta,
          currentCount: widget.link.count,
          reason: _reason ?? CountReason.other,
          actor: actor,
        );
    Navigator.pop(context);
  }

  Future<bool> _move() async {
    final l10n = AppLocalizations.of(context);
    final hutches =
        (ref.read(itemsProvider(CatalogKind.hutches)).value ??
                const <CatalogItem>[])
            .where((h) => h.id != widget.hutch.id)
            .toList();
    final places =
        ref.read(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final actor = currentActor(ref);
    if (actor == null) return false;
    final navigator = Navigator.of(context);
    final repo = ref.read(animalsRepositoryProvider);
    if (hutches.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          content: Text(l10n.noOtherHutches),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
      return false;
    }
    if (!mounted) return false;
    String targetId = hutches.first.id;
    int amount = widget.link.count.clamp(
      1,
      widget.link.count > 0 ? widget.link.count : 1,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: Text(l10n.moveTo),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: targetId,
                isExpanded: true,
                items: [
                  for (final h in hutches)
                    DropdownMenuItem(
                      value: h.id,
                      child: Text(hutchDisplayName(h, places)),
                    ),
                ],
                onChanged: (v) => setState(() => targetId = v ?? targetId),
              ),
              const SizedBox(height: 16),
              _Stepper(
                value: amount,
                min: 1,
                max: widget.link.count,
                onChanged: (v) => setState(() => amount = v),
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
              child: Text(l10n.move),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || widget.link.count < 1) return false;
    final target = hutches.firstWhere((h) => h.id == targetId);
    repo?.move(
      fromHutchId: widget.hutch.id,
      fromHutchName: widget.hutch.name,
      toHutchId: target.id,
      toHutchName: target.name,
      kindId: widget.kind.id,
      kindName: widget.kind.name,
      amount: amount,
      fromCount: widget.link.count,
      actor: actor,
    );
    navigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final newCount = widget.link.count + _delta;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.kind.name} · ${widget.hutch.name}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(l10n.currentCount(widget.link.count)),
            const SizedBox(height: 16),
            Center(
              child: _Stepper(
                value: newCount,
                min: 0,
                onChanged: (v) => setState(() {
                  _delta = v - widget.link.count;
                  _reason = null;
                }),
              ),
            ),
            if (_delta != 0) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final reason in _reasons)
                    ChoiceChip(
                      label: Text(reasonLabel(l10n, reason)),
                      selected: _reason == reason,
                      onSelected: (_) => setState(() => _reason = reason),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: Text(l10n.save)),
            ],
          ],
        ),
      ),
    );
  }
}

class KindWhereSection extends ConsumerWidget {
  const KindWhereSection({super.key, required this.kind});

  final CatalogItem kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final place = currentPlace(places, ref.watch(selectedPlaceProvider));
    final inPlace = {
      for (final h in hutches)
        if (place == null || h.parentId == place.id) h.id,
    };
    final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where(
          (l) =>
              l.kindId == kind.id && l.count > 0 && inPlace.contains(l.hutchId),
        )
        .toList();
    final total = links.fold<int>(0, (sum, l) => sum + l.count);

    return SectionCard(
      icon: Icons.place_outlined,
      title: '${l10n.whereAreThey} ($total)',
      children: [
        if (links.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l10n.notInAnyHutch),
          ),
        for (final link in links)
          if (hutches.where((h) => h.id == link.hutchId).firstOrNull
              case final hutch?)
            RowTile(
              leading: ItemThumb(ownerId: hutch.id, icon: Icons.house_siding),
              title: hutch.name,
              value: '${link.count}',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ItemDetailScreen(
                    kind: CatalogKind.hutches,
                    itemId: hutch.id,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, this.hutchId, this.kindId, this.hutchIds});

  final Set<String>? hutchIds;
  final String? hutchId;
  final String? kindId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString())
        .add_Hm();
    final theme = Theme.of(context);
    final kinds =
        ref.watch(itemsProvider(CatalogKind.kinds)).value ??
        const <CatalogItem>[];
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final plans =
        ref.watch(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
    bool visible(String hId, String kId) =>
        (hutchId == null || hId == hutchId) &&
        (hutchIds == null || hutchIds!.contains(hId)) &&
        (kindId == null || kId == kindId);

    final entries = <({DateTime at, Widget leading, String title, String sub})>[
      for (final e
          in ref.watch(countEventsProvider).value ?? const <CountEvent>[])
        if (visible(e.hutchId, e.kindId))
          (
            at: e.createdAt,
            leading: CircleAvatar(
              backgroundColor: e.delta >= 0
                  ? Colors.green.shade700
                  : Colors.red.shade700,
              foregroundColor: Colors.white,
              child: Text(e.delta > 0 ? '+${e.delta}' : '${e.delta}'),
            ),
            title:
                '${e.kindName} · ${e.hutchName} · ${reasonLabel(l10n, e.reason)}',
            sub: '${fmt.format(e.createdAt)} · ${e.byName}',
          ),
      for (final c
          in ref.watch(recentFeedingChecksProvider).value ??
              const <FeedingEntry>[])
        ...() {
          final parts = c.linkId.split('_');
          if (parts.length != 2 || !visible(parts[0], parts[1])) return [];
          final hutch = hutches.where((h) => h.id == parts[0]).firstOrNull;
          final kind = kinds.where((k) => k.id == parts[1]).firstOrNull;
          if (hutch == null || kind == null) return [];
          final isDrink = c.slot >= drinkSlotOffset;
          final plan = effectivePlan(plans, hutch.id, kind.id);
          final slots = isDrink ? plan?.drinkTimes : plan?.times;
          final index = c.slot % drinkSlotOffset;
          final time = slots != null && index < slots.length
              ? ' ${slots[index]}'
              : '';
          final what = isDrink ? l10n.drinkLabel : l10n.eatLabel;
          return [
            (
              at: c.createdAt,
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: const Icon(Icons.check, size: 20),
              ),
              title:
                  '${kind.name} · ${hutch.name} · ${l10n.historyFeedDone(what)}$time',
              sub: '${fmt.format(c.createdAt)} · ${c.byName}',
            ),
          ];
        }(),
      if (kindId == null)
        for (final c
            in ref.watch(cleaningsProvider).value ?? const <CleaningEntry>[])
          if (visible(c.hutchId, ''))
            (
              at: c.at,
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: const Icon(Icons.cleaning_services_outlined, size: 20),
              ),
              title: '${c.hutchName} · ${l10n.historyCleaned}',
              sub: '${fmt.format(c.at)} · ${c.byName}',
            ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.history)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: entries.isEmpty
          ? Center(child: Text(l10n.noHistoryYet))
          : ListView(
              children: [
                for (final e in entries)
                  ListTile(
                    leading: e.leading,
                    title: Text(e.title),
                    subtitle: Text(e.sub),
                  ),
              ],
            ),
    );
  }
}
