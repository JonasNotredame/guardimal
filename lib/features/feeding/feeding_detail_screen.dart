import 'package:flutter/material.dart';

import '../../core/main_nav_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import '../breeding/breeding_repository.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/catalog_screens.dart';
import '../catalog/photo_strip.dart';
import 'feeding_repository.dart';

void toggleFeedingCheck(
  WidgetRef ref, {
  required String day,
  required String linkId,
  required int slot,
  required bool checked,
}) {
  final actor = currentActor(ref);
  if (actor == null) return;
  ref.read(feedingRepositoryProvider)?.setChecked(
        day: day,
        linkId: linkId,
        slot: slot,
        checked: checked,
        actor: actor,
      );
}

/// Everything about one animal kind in one specific location: where, how
/// many, when and what to feed, with today's check-offs.
class FeedingDetailScreen extends ConsumerWidget {
  const FeedingDetailScreen({super.key, required this.hutchId, required this.kindId});

  final String hutchId;
  final String kindId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final day = dayKey(DateTime.now());
    final linkId = AnimalsRepository.linkId(hutchId, kindId);
    final hutches = ref.watch(itemsProvider(CatalogKind.hutches)).value ?? const <CatalogItem>[];
    final places = ref.watch(itemsProvider(CatalogKind.places)).value ?? const <CatalogItem>[];
    final kinds = ref.watch(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
    final hutch = hutches.where((h) => h.id == hutchId).firstOrNull;
    final kind = kinds.where((k) => k.id == kindId).firstOrNull;
    if (hutch == null || kind == null) return Scaffold(appBar: AppBar());

    final place = places.where((p) => p.id == hutch.parentId).firstOrNull;
    final count = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
            .where((l) => l.id == linkId)
            .firstOrNull
            ?.count ??
        0;
    final plans = ref.watch(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
    final plan = effectivePlan(plans, hutchId, kindId);
    final checks = ref.watch(feedingChecksProvider(day)).value ?? const <String, FeedingCheck>{};
    final breeding = ref.watch(breedingPlansProvider).value?[kindId];
    final locale = Localizations.localeOf(context).toString();
    final dayMonth = DateFormat.MMMd(locale);

    return Scaffold(
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      appBar: AppBar(title: Text(kind.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            children: [
              ItemThumb(ownerId: kind.id, icon: Icons.pets, size: 96),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(kind.name, style: theme.textTheme.headlineMedium),
                    Text(l10n.animalsCount(count),
                        style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _InfoCard(
            icon: Icons.place,
            color: berry,
            title: l10n.whereLabel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (place != null) Text(place.name, style: theme.textTheme.bodyLarge),
                Text(hutch.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.house_siding),
                  label: Text(l10n.openLocation),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ItemDetailScreen(kind: CatalogKind.hutches, itemId: hutch.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _InfoCard(
            icon: Icons.pets,
            color: theme.colorScheme.primary,
            title: l10n.howManyLabel,
            child: Text('$count', style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
          ),
          _InfoCard(
            icon: Icons.schedule,
            color: sunny,
            title: l10n.whenLabel,
            child: plan == null || plan.times.isEmpty
                ? Text(l10n.noFeedingPlan)
                : Column(
                    children: [
                      for (var slot = 0; slot < plan.times.length; slot++)
                        _SlotRow(
                          time: plan.times[slot],
                          check: checks[checkId(day, linkId, slot)],
                          onToggle: (v) => toggleFeedingCheck(ref,
                              day: day, linkId: linkId, slot: slot, checked: v),
                        ),
                    ],
                  ),
          ),
          if (plan != null && (plan.food.isNotEmpty || plan.amount.isNotEmpty || plan.notes.isNotEmpty))
            _InfoCard(
              icon: Icons.restaurant,
              color: berry,
              title: l10n.whatLabel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (plan.food.isNotEmpty) Text(plan.food, style: theme.textTheme.titleLarge),
                  if (plan.amount.isNotEmpty) Text(plan.amount, style: theme.textTheme.titleMedium),
                  if (plan.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(plan.notes),
                  ],
                ],
              ),
            ),
          if (breeding != null)
            _InfoCard(
              icon: Icons.egg,
              color: sunny,
              title: l10n.breeding,
              child: Text(
                '${dayMonth.format(DateTime(2000, breeding.startMonth, breeding.startDay))} – '
                '${dayMonth.format(DateTime(2000, breeding.endMonth, breeding.endDay))}\n'
                '${l10n.checkEveryDays(breeding.intervalDays)}'
                '${breeding.note.isEmpty ? '' : '\n${breeding.note}'}',
                style: theme.textTheme.bodyLarge,
              ),
            ),
          PhotoStrip(ownerId: kind.id),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.pets),
            label: Text(l10n.openKind),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ItemDetailScreen(kind: CatalogKind.kinds, itemId: kind.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.color, required this.title, required this.child});

  final IconData icon;
  final Color color;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color),
                    ),
                    const SizedBox(width: 10),
                    Text(title, style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.time, required this.check, required this.onToggle});

  final String time;
  final FeedingCheck? check;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = check != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(time, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                if (done) Text(l10n.doneBy(check!.byName), style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Transform.scale(
            scale: 1.5,
            child: Checkbox(
              value: done,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              onChanged: (v) => onToggle(v ?? false),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
