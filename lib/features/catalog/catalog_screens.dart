import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import '../breeding/breeding_widgets.dart';
import '../feeding/feeding_widgets.dart';
import 'catalog_repository.dart';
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
    final repo = ref.watch(catalogRepositoryProvider);
    final links = ref.watch(hutchKindsProvider).value ?? const <HutchKind>[];
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final isPlaces = kind == CatalogKind.places;
    // One automatic place: show its specific locations directly, as "locations".
    final singlePlace = isPlaces && items.length == 1 && items.first.single
        ? items.first
        : null;
    final shownKind = singlePlace != null ? CatalogKind.hutches : kind;
    final shown = singlePlace != null
        ? hutches.where((h) => h.parentId == singlePlace.id).toList()
        : items;

    int countFor(CatalogItem item) {
      if (isPlaces && singlePlace == null) {
        final ids = {
          for (final h in hutches.where((h) => h.parentId == item.id)) h.id,
        };
        return links
            .where((l) => ids.contains(l.hutchId))
            .fold(0, (sum, l) => sum + l.count);
      }
      if (singlePlace != null) {
        return links
            .where((l) => l.hutchId == item.id)
            .fold(0, (sum, l) => sum + l.count);
      }
      return links
          .where((l) => l.kindId == item.id)
          .fold(0, (sum, l) => sum + l.count);
    }

    final counts = {for (final item in shown) item.id: countFor(item)};
    final total = counts.values.fold(0, (sum, c) => sum + c);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(addLabel),
              onPressed: () async {
                if (singlePlace != null) {
                  final result = await showItemForm(context, title: addLabel);
                  if (result == null) return;
                  repo?.saveItem(
                    CatalogKind.hutches,
                    name: result.name,
                    description: result.description,
                    parentId: singlePlace.id,
                  );
                  return;
                }
                if (isPlaces && items.isEmpty) {
                  final multiple = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => SimpleDialog(
                      title: Text(l10n.multiplePlacesQuestion),
                      children: [
                        for (final (value, icon, label) in [
                          (false, Icons.home, l10n.onePlaceAnswer),
                          (true, Icons.home_work, l10n.multiplePlacesAnswer),
                        ])
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(dialogContext, value),
                            child: ListTile(
                              leading: Icon(icon),
                              title: Text(label),
                              shape: RoundedRectangleBorder(
                                side: BorderSide(color: Theme.of(context).dividerColor),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                  if (multiple == null || !context.mounted) return;
                  if (!multiple) {
                    repo?.saveItem(
                      CatalogKind.places,
                      name: l10n.defaultPlaceName,
                      description: '',
                      single: true,
                    );
                    return;
                  }
                }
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
      body: shown.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(emptyText, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                StatTile(
                  icon: Icons.pets,
                  label: l10n.totalAnimals,
                  value: '$total',
                  accent: sunnyDark,
                ),
                const SizedBox(height: 12),
                TileGrid(
                  children: [
                    for (final item in shown)
                      ItemTile(
                        item: item,
                        icon: icon,
                        count: counts[item.id] ?? 0,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ItemDetailScreen(
                              kind: shownKind,
                              itemId: item.id,
                            ),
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
      appBar: AppBar(
        title: Text(item.name),
        actions: [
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
            const SizedBox(height: 24),
            HutchAnimalsSection(hutch: item),
          ],
          if (kind == CatalogKind.kinds) ...[
            const SizedBox(height: 24),
            KindFeedingSection(kind: item),
            const SizedBox(height: 16),
            KindBreedingSection(kind: item),
            const SizedBox(height: 16),
            KindWhereSection(kind: item),
          ],
        ],
      ),
    );
  }
}
