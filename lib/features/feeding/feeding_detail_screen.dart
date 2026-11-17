import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../animals/animals_widgets.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/hutch_picker.dart';
import 'feeding_repository.dart';
import 'feeding_widgets.dart';

void toggleFeedingCheck(
  WidgetRef ref, {
  required String day,
  required String linkId,
  required int slot,
  required bool checked,
}) {
  final actor = currentActor(ref);
  if (actor == null) return;
  ref
      .read(feedingRepositoryProvider)
      ?.setChecked(
        day: day,
        linkId: linkId,
        slot: slot,
        checked: checked,
        actor: actor,
      );
}

/// The animal screen below its photos: the feeding plan and where the animals are.
class KindOverview extends StatelessWidget {
  const KindOverview({super.key, required this.kind});

  final CatalogItem kind;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PlaceFilter(),
        KindFeedingSection(kind: kind),
        const SizedBox(height: 16),
        KindWhereSection(kind: kind),
      ],
    );
  }
}
