import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets.dart';
import 'catalog_repository.dart';

/// Name of a specific location; the address is only added when there are several.
String hutchDisplayName(CatalogItem hutch, List<CatalogItem> places) {
  final place = places.where((p) => p.id == hutch.parentId).firstOrNull;
  return places.length > 1 && place != null
      ? '${place.name} › ${hutch.name}'
      : hutch.name;
}

class SelectedPlaceNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

/// The address shown on Today, Eggs and Brooding; null means the first address.
final selectedPlaceProvider = NotifierProvider<SelectedPlaceNotifier, String?>(
  SelectedPlaceNotifier.new,
);

/// The selected address, falling back to the first one.
CatalogItem? currentPlace(List<CatalogItem> places, String? picked) =>
    places.where((p) => p.id == picked).firstOrNull ?? places.firstOrNull;

/// Address dropdown shared by Today, Eggs and Brooding; hidden with a single address.
class PlaceFilter extends ConsumerWidget {
  const PlaceFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final place = currentPlace(places, ref.watch(selectedPlaceProvider));
    if (places.length < 2 || place == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PlaceDropdown(
        names: {for (final p in places) p.id: p.name},
        value: place.id,
        onChanged: (id) => ref.read(selectedPlaceProvider.notifier).select(id),
      ),
    );
  }
}
