import 'package:flutter/material.dart';

import '../../core/main_nav_bar.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import '../feeding/feeding_detail_screen.dart';
import 'catalog_repository.dart';
import 'hutch_picker.dart';
import 'photo_strip.dart';

class ItemFormResult {
  const ItemFormResult(this.name, this.description);

  final String name;
  final String description;
}

Future<ItemFormResult?> showItemForm(
  BuildContext context, {
  required String title,
  CatalogItem? item,
}) {
  final name = TextEditingController(text: item?.name ?? '');
  final description = TextEditingController(text: item?.description ?? '');
  final l10n = AppLocalizations.of(context);
  return showDialog<ItemFormResult>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.name),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: description,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.description),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (name.text.trim().isEmpty) return;
            Navigator.pop(
              dialogContext,
              ItemFormResult(name.text, description.text),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    ),
  );
}

class ItemListScreen extends ConsumerWidget {
  const ItemListScreen({
    super.key,
    required this.kind,
    required this.title,
    required this.addLabel,
    required this.emptyText,
    required this.icon,
  });

  final CatalogKind kind;
  final String title;
  final String addLabel;
  final String emptyText;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsProvider(kind)).value ?? const <CatalogItem>[];
    final canEdit = ref.watch(canEditProvider);
    final links = ref.watch(hutchKindsProvider).value ?? const <HutchKind>[];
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
    int countFor(CatalogItem item) => links
        .where((l) => l.kindId == item.id && inPlace.contains(l.hutchId))
        .fold(0, (sum, l) => sum + l.count);

    final counts = {for (final item in items) item.id: countFor(item)};
    final total = counts.values.fold(0, (sum, c) => sum + c);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (kind == CatalogKind.kinds)
            IconButton(
              tooltip: l10n.history,
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HistoryScreen(hutchIds: inPlace),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(addLabel),
              onPressed: () async {
                final result = await showItemForm(context, title: addLabel);
                if (result == null) return;
                ref
                    .read(catalogRepositoryProvider)
                    ?.saveItem(
                      kind,
                      name: result.name,
                      description: result.description,
                    );
              },
            )
          : null,
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(emptyText, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                if (kind == CatalogKind.kinds) const PlaceFilter(),
                StatTile(
                  icon: Icons.pets,
                  label: l10n.totalAnimals,
                  value: '$total',
                  accent: sunnyDark,
                  compact: true,
                ),
                const SizedBox(height: 12),
                TileGrid(
                  children: [
                    for (final item in items)
                      ItemTile(
                        item: item,
                        icon: icon,
                        count: counts[item.id] ?? 0,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ItemDetailScreen(kind: kind, itemId: item.id),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Photo on top, name and animal count below.
class ItemTile extends ConsumerWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.icon,
    required this.onTap,
    this.count,
  });

  final CatalogItem item;
  final IconData icon;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final photos = ref.watch(photosProvider(item.id)).value;
    final photo = photos == null || photos.isEmpty ? null : photos.first;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: photo == null
                  ? ColoredBox(
                      color: sunny.withValues(alpha: 0.30),
                      child: Center(
                        child: Icon(
                          icon,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    )
                  : Image.memory(photo.bytes, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (count != null)
                    Text(
                      l10n.animalsCount(count!),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ItemThumb extends ConsumerWidget {
  const ItemThumb({
    super.key,
    required this.ownerId,
    required this.icon,
    this.size = 52,
  });

  final String ownerId;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosProvider(ownerId)).value;
    final radius = BorderRadius.circular(size * 0.32);
    if (photos == null || photos.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: sunny.withValues(alpha: 0.30),
          borderRadius: radius,
        ),
        child: Icon(
          icon,
          size: size * 0.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: Image.memory(
        photos.first.bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.kind, required this.itemId});

  final CatalogKind kind;
  final String itemId;

  /// For animal kinds: the location shown first.

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsProvider(kind)).value ?? const <CatalogItem>[];
    final item = items.where((i) => i.id == itemId).firstOrNull;
    final canEdit = ref.watch(canEditProvider);
    final repo = ref.watch(catalogRepositoryProvider);

    if (item == null) return Scaffold(appBar: AppBar());

    final isPlace = kind == CatalogKind.places;
    final hutches = isPlace
        ? (ref.watch(itemsProvider(CatalogKind.hutches)).value ??
                  const <CatalogItem>[])
              .where((h) => h.parentId == itemId)
              .toList()
        : const <CatalogItem>[];
    final hutchLinks =
        ref.watch(hutchKindsProvider).value ?? const <HutchKind>[];

    return Scaffold(
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          if (kind == CatalogKind.kinds || kind == CatalogKind.hutches)
            IconButton(
              tooltip: l10n.history,
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HistoryScreen(
                    kindId: kind == CatalogKind.kinds ? item.id : null,
                    hutchId: kind == CatalogKind.hutches ? item.id : null,
                  ),
                ),
              ),
            ),
          if (canEdit) ...[
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final result = await showItemForm(
                  context,
                  title: l10n.edit,
                  item: item,
                );
                if (result == null) return;
                repo?.saveItem(
                  kind,
                  id: item.id,
                  name: result.name,
                  description: result.description,
                );
              },
            ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    scrollable: true,
                    title: Text(l10n.deleteConfirmTitle(item.name)),
                    content: Text(
                      isPlace ? l10n.deletePlaceWarning : l10n.deleteWarning,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                await repo?.deleteItem(kind, item.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ],
      ),
      floatingActionButton: canEdit && isPlace
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.addHutch),
              onPressed: () async {
                final result = await showItemForm(
                  context,
                  title: l10n.addHutch,
                );
                if (result == null) return;
                repo?.saveItem(
                  CatalogKind.hutches,
                  name: result.name,
                  description: result.description,
                  parentId: itemId,
                );
              },
            )
          : canEdit && kind == CatalogKind.hutches
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.addAnimals),
              onPressed: () => showAddAnimalDialog(context, ref, item),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          PhotoStrip(ownerId: item.id),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(item.description),
          ],
          if (isPlace) ...[
            const SizedBox(height: 24),
            Text(l10n.hutches, style: Theme.of(context).textTheme.titleMedium),
            if (hutches.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(l10n.noHutchesYet),
              )
            else
              TileGrid(
                children: [
                  for (final hutch in hutches)
                    ItemTile(
                      item: hutch,
                      icon: Icons.house_siding,
                      count: hutchLinks
                          .where((l) => l.hutchId == hutch.id)
                          .fold<int>(0, (sum, l) => sum + l.count),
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
              ),
          ],
          if (kind == CatalogKind.hutches) ...[
            const SizedBox(height: 16),
            if (canEdit) ...[
              HutchActionBar(hutch: item),
              const SizedBox(height: 16),
            ],
            HutchAnimalsSection(hutch: item),
          ],
          if (kind == CatalogKind.kinds) ...[
            const SizedBox(height: 16),
            KindOverview(kind: item),
          ],
        ],
      ),
    );
  }
}
