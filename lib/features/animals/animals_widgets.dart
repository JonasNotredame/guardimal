import '../../core/main_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_repository.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/catalog_screens.dart';
import '../feeding/feeding_widgets.dart';
import 'animals_repository.dart';

String reasonLabel(AppLocalizations l10n, CountReason reason) => switch (reason) {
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
  final name = (user.displayName?.isNotEmpty ?? false) ? user.displayName! : (user.email ?? '');
  return Actor(uid: user.uid, name: name);
}

String hutchLabel(CatalogItem hutch, List<CatalogItem> places) {
  final place = places.where((p) => p.id == hutch.parentId).firstOrNull;
  return place == null ? hutch.name : '${place.name} › ${hutch.name}';
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged, this.min, this.max});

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
          onPressed: (min != null && value <= min!) ? null : () => onChanged(value - 1),
        ),
        SizedBox(
          width: 80,
          child: Text('$value',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        IconButton.filled(
          iconSize: 32,
          icon: const Icon(Icons.add),
          onPressed: (max != null && value >= max!) ? null : () => onChanged(value + 1),
        ),
      ],
    );
  }
}

Future<void> showAddAnimalDialog(BuildContext context, WidgetRef ref, CatalogItem hutch) async {
  final l10n = AppLocalizations.of(context);
  final kinds = ref.read(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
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
                for (final k in kinds) DropdownMenuItem(value: k.id, child: Text(k.name)),
                DropdownMenuItem(
                  value: newKind,
                  child: Text('+ ${l10n.addKind}',
                      style: TextStyle(color: Theme.of(context).colorScheme.primary)),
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
            _Stepper(value: count, min: 1, onChanged: (v) => setState(() => count = v)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)),
          FilledButton(
              onPressed: kindId == newKind && newName.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: Text(l10n.save)),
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
  ref.read(animalsRepositoryProvider)?.changeCount(
        hutchId: hutch.id,
        kindId: resolvedId,
        hutchName: hutch.name,
        kindName: resolvedName,
        delta: count,
        reason: CountReason.initial,
        actor: actor,
      );
}

class HutchAnimalsSection extends ConsumerWidget {
  const HutchAnimalsSection({super.key, required this.hutch});

  final CatalogItem hutch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(canEditProvider);
    final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where((l) => l.hutchId == hutch.id)
        .toList();
    final kinds = ref.watch(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
    final rows = <(HutchKind, CatalogItem)>[
      for (final link in links)
        if (kinds.where((k) => k.id == link.kindId).firstOrNull case final kind?) (link, kind),
    ]..sort((a, b) => a.$2.name.toLowerCase().compareTo(b.$2.name.toLowerCase()));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.animals, style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(
              icon: const Icon(Icons.history),
              label: Text(l10n.history),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HistoryScreen(hutchId: hutch.id, title: hutch.name),
                ),
              ),
            ),
          ],
        ),
        if (rows.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.noAnimalsYet)),
        for (final (link, kind) in rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ItemThumb(ownerId: kind.id, icon: Icons.pets),
            title: Text(kind.name),
            trailing: Text('${link.count}', style: Theme.of(context).textTheme.headlineSmall),
            onTap: canEdit
                ? () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => _CountSheet(hutch: hutch, kind: kind, link: link),
                    )
                : null,
          ),
      ],
    );
  }
}

class _CountSheet extends ConsumerStatefulWidget {
  const _CountSheet({required this.hutch, required this.kind, required this.link});

  final CatalogItem hutch;
  final CatalogItem kind;
  final HutchKind link;

  @override
  ConsumerState<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends ConsumerState<_CountSheet> {
  int _delta = 0;
  CountReason? _reason;

  List<CountReason> get _reasons => _delta > 0
      ? const [CountReason.born, CountReason.bought, CountReason.other]
      : const [CountReason.died, CountReason.sold, CountReason.other];

  void _save() {
    final actor = currentActor(ref);
    if (actor == null || _delta == 0) return;
    ref.read(animalsRepositoryProvider)?.changeCount(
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

  Future<void> _move() async {
    final l10n = AppLocalizations.of(context);
    final hutches = (ref.read(itemsProvider(CatalogKind.hutches)).value ?? const <CatalogItem>[])
        .where((h) => h.id != widget.hutch.id)
        .toList();
    final places = ref.read(itemsProvider(CatalogKind.places)).value ?? const <CatalogItem>[];
    final actor = currentActor(ref);
    if (actor == null) return;
    final navigator = Navigator.of(context);
    final repo = ref.read(animalsRepositoryProvider);
    if (hutches.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
        scrollable: true,
          content: Text(l10n.noOtherHutches),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.close)),
          ],
        ),
      );
      return;
    }
    if (!mounted) return;
    String targetId = hutches.first.id;
    int amount = widget.link.count.clamp(1, widget.link.count > 0 ? widget.link.count : 1);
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
                    DropdownMenuItem(value: h.id, child: Text(hutchLabel(h, places))),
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
                child: Text(l10n.cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.move)),
          ],
        ),
      ),
    );
    if (confirmed != true || widget.link.count < 1) return;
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
  }

  void _remove() {
    final actor = currentActor(ref);
    if (actor == null) return;
    ref.read(animalsRepositoryProvider)?.removeFromHutch(
          link: widget.link,
          hutchName: widget.hutch.name,
          kindName: widget.kind.name,
          actor: actor,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final newCount = widget.link.count + _delta;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.kind.name} · ${widget.hutch.name}', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l10n.currentCount(widget.link.count)),
            const SizedBox(height: 16),
            Center(
              child: _Stepper(
                value: _delta,
                min: -widget.link.count,
                onChanged: (v) => setState(() {
                  _delta = v;
                  _reason = null;
                }),
              ),
            ),
            if (_delta != 0) ...[
              const SizedBox(height: 8),
              Center(child: Text(l10n.newCount(newCount), style: theme.textTheme.titleMedium)),
              const SizedBox(height: 12),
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
            const Divider(height: 32),
            Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(l10n.move),
                  onPressed: widget.link.count > 0 ? _move : null,
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.removeFromHutch),
                  onPressed: _remove,
                ),
              ],
            ),
            TextButton.icon(
              icon: const Icon(Icons.restaurant),
              label: Text(l10n.feedingForThisHutch),
              onPressed: () => editHutchPlan(context, ref, hutch: widget.hutch, kind: widget.kind),
            ),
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
    final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where((l) => l.kindId == kind.id && l.count > 0)
        .toList();
    final hutches = ref.watch(itemsProvider(CatalogKind.hutches)).value ?? const <CatalogItem>[];
    final places = ref.watch(itemsProvider(CatalogKind.places)).value ?? const <CatalogItem>[];
    final total = links.fold<int>(0, (sum, l) => sum + l.count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${l10n.whereAreThey} ($total)',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            TextButton.icon(
              icon: const Icon(Icons.history),
              label: Text(l10n.history),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HistoryScreen(kindId: kind.id, title: kind.name),
                ),
              ),
            ),
          ],
        ),
        if (links.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.notInAnyHutch)),
        for (final link in links)
          if (hutches.where((h) => h.id == link.hutchId).firstOrNull case final hutch?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ItemThumb(ownerId: hutch.id, icon: Icons.house_siding),
              title: Text(hutchLabel(hutch, places)),
              trailing: Text('${link.count}', style: Theme.of(context).textTheme.headlineSmall),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ItemDetailScreen(kind: CatalogKind.hutches, itemId: hutch.id),
                ),
              ),
            ),
      ],
    );
  }
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, this.hutchId, this.kindId, required this.title});

  final String? hutchId;
  final String? kindId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString()).add_Hm();
    final events = (ref.watch(countEventsProvider).value ?? const <CountEvent>[])
        .where((e) => (hutchId == null || e.hutchId == hutchId) && (kindId == null || e.kindId == kindId))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('${l10n.history} · $title')),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: events.isEmpty
          ? Center(child: Text(l10n.noHistoryYet))
          : ListView(
              children: [
                for (final e in events)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: e.delta >= 0
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      child: Text(e.delta > 0 ? '+${e.delta}' : '${e.delta}'),
                    ),
                    title: Text(
                        '${e.kindName} · ${e.hutchName} · ${reasonLabel(l10n, e.reason)}'),
                    subtitle: Text('${fmt.format(e.createdAt)} · ${e.byName}'),
                  ),
              ],
            ),
    );
  }
}
