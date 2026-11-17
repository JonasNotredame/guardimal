import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'catalog_repository.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import 'catalog_screens.dart';

class SelectedPlaceNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedPlaceProvider = NotifierProvider<SelectedPlaceNotifier, String?>(
  SelectedPlaceNotifier.new,
);

/// Specific locations of one address; the address is picked in the header.
class PlacesScreen extends ConsumerWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final allHutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final links = ref.watch(hutchKindsProvider).value ?? const <HutchKind>[];
    final canEdit = ref.watch(canEditProvider);
    final repo = ref.watch(catalogRepositoryProvider);
    final selectedId = ref.watch(selectedPlaceProvider);
    final place =
        places.where((p) => p.id == selectedId).firstOrNull ??
        places.firstOrNull;
    final hutches = place == null
        ? const <CatalogItem>[]
        : allHutches.where((h) => h.parentId == place.id).toList();
    final counts = {
      for (final h in hutches)
        h.id: links
            .where((l) => l.hutchId == h.id)
            .fold(0, (sum, l) => sum + l.count),
    };

    Future<void> addAddress() async {
      final result = await showItemForm(context, title: l10n.addOtherAddress);
      if (result == null || repo == null) return;
      final id = repo.saveItem(
        CatalogKind.places,
        name: result.name,
        description: result.description,
      );
      if (place != null && place.single) repo.clearSingle(place.id);
      ref.read(selectedPlaceProvider.notifier).select(id);
    }

    Future<void> addFirst() async {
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
      final result = await showItemForm(context, title: l10n.addPlace);
      if (result == null) return;
      repo?.saveItem(
        CatalogKind.places,
        name: result.name,
        description: result.description,
      );
    }

    Future<void> addHutch() async {
      final result = await showItemForm(context, title: l10n.addPlace);
      if (result == null || place == null) return;
      repo?.saveItem(
        CatalogKind.hutches,
        name: result.name,
        description: result.description,
        parentId: place.id,
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final header = place == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                if (!place.single)
                  Expanded(
                    child: PlaceDropdown(
                      names: {for (final p in places) p.id: p.name},
                      value: place.id,
                      onChanged: (id) =>
                          ref.read(selectedPlaceProvider.notifier).select(id),
                    ),
                  )
                else
                  const Spacer(),
                if (!place.single || canEdit) ...[
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!place.single)
                          IconButton(
                            icon: const Icon(Icons.edit_location_alt),
                            tooltip: l10n.edit,
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ItemDetailScreen(
                                  kind: CatalogKind.places,
                                  itemId: place.id,
                                ),
                              ),
                            ),
                          ),
                        if (canEdit)
                          IconButton(
                            icon: const Icon(Icons.add_location_alt),
                            tooltip: l10n.addOtherAddress,
                            onPressed: addAddress,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.places),
        actions: [
          IconButton(
            tooltip: l10n.history,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) =>
                    HistoryScreen(hutchIds: {for (final h in hutches) h.id}),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.addPlace),
              onPressed: place == null ? addFirst : addHutch,
            )
          : null,
      body: Column(
        children: [
          ?header,
          Expanded(
            child: hutches.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.noPlacesYet,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    children: [
                      TileGrid(
                        children: [
                          for (final h in hutches)
                            ItemTile(
                              item: h,
                              icon: Icons.house_siding,
                              count: counts[h.id] ?? 0,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ItemDetailScreen(
                                    kind: CatalogKind.hutches,
                                    itemId: h.id,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
