import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../broods/broods_repository.dart';
import '../eggs/eggs_repository.dart';
import '../broods/broods_screen.dart';
import '../eggs/eggs_screen.dart';
import '../household/home_screen.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/catalog_screens.dart';
import '../catalog/hutch_picker.dart';
import '../comments/comments_screen.dart';
import 'feeding_detail_screen.dart';
import 'feeding_repository.dart';

String planSummary(AppLocalizations l10n, FeedingPlan plan) {
  final parts = <String>[
    if (plan.food.isNotEmpty) plan.food,
    if (plan.amount.isNotEmpty) plan.amount,
    if (plan.times.isNotEmpty) plan.times.join(', '),
    if (plan.drink.isNotEmpty) plan.drink,
    if (plan.drinkAmount.isNotEmpty) plan.drinkAmount,
    if (plan.drinkTimes.isNotEmpty)
      '${l10n.drinkLabel} ${plan.drinkTimes.join(', ')}',
    if (plan.notes.isNotEmpty) plan.notes,
  ];
  return parts.isEmpty ? l10n.noFeedingPlan : parts.join(' · ');
}

/// Result of the plan editor; empty [hutchIds] means the plan applies to all locations.
class PlanEdit {
  const PlanEdit(this.plan, this.hutchIds) : delete = false;
  const PlanEdit.delete()
    : plan = const FeedingPlan(),
      hutchIds = const {},
      delete = true;

  final FeedingPlan plan;
  final Set<String> hutchIds;
  final bool delete;
}

Future<PlanEdit?> showPlanEditor(
  BuildContext context, {
  required String title,
  FeedingPlan? initial,
  List<CatalogItem> locations = const [],
  Set<String> initialScope = const {},
}) {
  return Navigator.push<PlanEdit>(
    context,
    MaterialPageRoute(
      builder: (_) => _PlanEditorPage(
        title: title,
        initial: initial,
        locations: locations,
        initialScope: initialScope,
      ),
    ),
  );
}

class _PlanEditorPage extends StatefulWidget {
  const _PlanEditorPage({
    required this.title,
    required this.initial,
    required this.locations,
    required this.initialScope,
  });

  final String title;
  final FeedingPlan? initial;
  final List<CatalogItem> locations;
  final Set<String> initialScope;

  @override
  State<_PlanEditorPage> createState() => _PlanEditorPageState();
}

class _PlanEditorPageState extends State<_PlanEditorPage> {
  late final food = TextEditingController(text: widget.initial?.food ?? '');
  late final amount = TextEditingController(text: widget.initial?.amount ?? '');
  late final drink = TextEditingController(text: widget.initial?.drink ?? '');
  late final drinkAmount = TextEditingController(
    text: widget.initial?.drinkAmount ?? '',
  );
  late final notes = TextEditingController(text: widget.initial?.notes ?? '');
  late final times = <String>[...?widget.initial?.times];
  late final drinkTimes = <String>[...?widget.initial?.drinkTimes];
  late final scope = <String>{...widget.initialScope};

  @override
  void dispose() {
    food.dispose();
    amount.dispose();
    drink.dispose();
    drinkAmount.dispose();
    notes.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.pop(
      context,
      PlanEdit(
        FeedingPlan(
          food: food.text,
          amount: amount.text,
          times: [...times]..sort(),
          notes: notes.text,
          drink: drink.text,
          drinkAmount: drinkAmount.text,
          drinkTimes: [...drinkTimes]..sort(),
        ),
        {...scope},
      ),
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle(widget.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) Navigator.pop(context, const PlanEdit.delete());
  }

  Widget _times(List<String> list, TimeOfDay initialTime) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final t in list)
          InputChip(
            label: Text(t),
            onDeleted: () => setState(() => list.remove(t)),
          ),
        ActionChip(
          avatar: const Icon(Icons.add),
          label: Text(l10n.addTime),
          onPressed: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: initialTime,
            );
            if (picked == null) return;
            final value =
                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
            if (!list.contains(value)) setState(() => list.add(value));
          },
        ),
      ],
    );
  }

  Widget _section(
    IconData icon,
    Color color,
    String title,
    List<Widget> children,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.initial != null && !widget.initial!.isEmpty)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          if (widget.locations.isNotEmpty)
            _section(Icons.place_outlined, scheme.primary, l10n.appliesTo, [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.allLocations),
                    selected: scope.isEmpty,
                    onSelected: (_) => setState(scope.clear),
                  ),
                  for (final h in widget.locations)
                    FilterChip(
                      label: Text(h.name),
                      selected: scope.contains(h.id),
                      onSelected: (on) => setState(
                        () => on ? scope.add(h.id) : scope.remove(h.id),
                      ),
                    ),
                ],
              ),
            ]),
          _section(Icons.restaurant, berry, l10n.eatLabel, [
            TextField(
              controller: food,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.feedFood),
            ),
            gap,
            TextField(
              controller: amount,
              decoration: InputDecoration(
                labelText: l10n.feedAmount,
                hintText: l10n.feedAmountHint,
              ),
            ),
            gap,
            Text(l10n.feedTimes, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            _times(times, const TimeOfDay(hour: 8, minute: 0)),
          ]),
          _section(Icons.water_drop, scheme.primary, l10n.drinkLabel, [
            TextField(
              controller: drink,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.drinkWhat,
                hintText: l10n.drinkHint,
              ),
            ),
            gap,
            TextField(
              controller: drinkAmount,
              decoration: InputDecoration(
                labelText: l10n.feedAmount,
                hintText: l10n.drinkAmountHint,
              ),
            ),
            gap,
            Text(l10n.feedTimes, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            _times(drinkTimes, const TimeOfDay(hour: 18, minute: 0)),
          ]),
          _section(Icons.notes, sunnyDark, l10n.feedNotesTitle, [
            TextField(
              controller: notes,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.feedNotes),
            ),
          ]),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(onPressed: _save, child: Text(l10n.save)),
        ),
      ),
    );
  }
}

/// Default feeding plan on a kind's detail screen.
class KindFeedingSection extends ConsumerWidget {
  const KindFeedingSection({super.key, required this.kind});

  final CatalogItem kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(canEditProvider);
    final allPlans =
        ref.watch(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
    final plan = allPlans[kind.id];
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final place = currentPlace(places, ref.watch(selectedPlaceProvider));
    final linked = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where((l) => l.kindId == kind.id && l.count > 0)
        .map((l) => l.hutchId)
        .toSet();
    final here = [
      for (final h in hutches)
        if (linked.contains(h.id) && (place == null || h.parentId == place.id))
          h,
    ];
    FeedingPlan? override(CatalogItem h) {
      final p = allPlans[AnimalsRepository.linkId(h.id, kind.id)];
      return p == null || p.isEmpty ? null : p;
    }

    final scheme = Theme.of(context).colorScheme;
    Widget tile(String title, FeedingPlan p, VoidCallback onEdit) => Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(planSummary(l10n, p)),
              ],
            ),
          ),
          if (canEdit)
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: onEdit,
            ),
        ],
      ),
    );

    final overrides = [
      for (final h in here)
        if (override(h) != null) h,
    ];
    final hasDefault = plan != null && !plan.isEmpty;

    return SectionCard(
      icon: Icons.restaurant,
      title: l10n.feedingPlan,
      trailing: canEdit
          ? IconButton(
              tooltip: l10n.feedingPlan,
              icon: const Icon(Icons.add),
              onPressed: () => editFeedingPlan(
                context,
                ref,
                kind: kind,
                blank: overrides.isNotEmpty || hasDefault,
              ),
            )
          : null,
      children: [
        if (!hasDefault && overrides.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.noFeedingPlan,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        if (hasDefault)
          tile(
            l10n.allLocations,
            plan,
            () => editFeedingPlan(context, ref, kind: kind),
          ),
        for (final h in overrides)
          tile(
            h.name,
            override(h)!,
            () => editHutchPlan(context, ref, hutch: h, kind: kind),
          ),
      ],
    );
  }
}

/// Opens the editor for a hutch-specific plan of [kind].
Future<void> editHutchPlan(
  BuildContext context,
  WidgetRef ref, {
  required CatalogItem hutch,
  required CatalogItem kind,
}) => editFeedingPlan(context, ref, kind: kind, from: hutch);

/// Edits the plan of [kind]. Starts from the plan of [from] (or the default) and lets the
/// user choose which locations it applies to; no locations means the default for all.
Future<void> editFeedingPlan(
  BuildContext context,
  WidgetRef ref, {
  required CatalogItem kind,
  CatalogItem? from,
  bool blank = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final plans =
      ref.read(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
  final linked = (ref.read(hutchKindsProvider).value ?? const <HutchKind>[])
      .where((l) => l.kindId == kind.id && l.count > 0)
      .map((l) => l.hutchId)
      .toSet();
  final locations = [
    for (final h
        in ref.read(itemsProvider(CatalogKind.hutches)).value ??
            const <CatalogItem>[])
      if (linked.contains(h.id) || h.id == from?.id) h,
  ];
  final fromPlan = from == null
      ? null
      : plans[AnimalsRepository.linkId(from.id, kind.id)];
  final result = await showPlanEditor(
    context,
    title: l10n.feedingPlan,
    initial: blank ? null : fromPlan ?? plans[kind.id],
    locations: locations,
    initialScope: from == null ? const {} : {from.id},
  );
  if (result == null) return;
  final repo = ref.read(feedingRepositoryProvider);
  if (result.delete) {
    repo?.deletePlan(
      from == null ? kind.id : AnimalsRepository.linkId(from.id, kind.id),
    );
    return;
  }
  final plan = result.plan;
  void applyOverride(CatalogItem h) {
    final id = AnimalsRepository.linkId(h.id, kind.id);
    if (plan.isEmpty || plan.sameAs(plans[kind.id])) {
      repo?.deletePlan(id);
    } else {
      repo?.savePlan(id, plan);
    }
  }

  if (result.hutchIds.isEmpty) {
    repo?.savePlan(kind.id, plan);
    // The location this edit started from now follows the default again.
    if (from != null) {
      repo?.deletePlan(AnimalsRepository.linkId(from.id, kind.id));
    }
    return;
  }
  for (final h in locations) {
    if (result.hutchIds.contains(h.id)) {
      applyOverride(h);
    } else if (h.id == from?.id) {
      repo?.deletePlan(AnimalsRepository.linkId(h.id, kind.id));
    }
  }
}

/// Today's feeding list, grouped by hutch. Everyone, sitters included, can tick items off.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final day = dayKey(DateTime.now());
    final links = (ref.watch(hutchKindsProvider).value ?? const <HutchKind>[])
        .where((l) => l.count > 0)
        .toList();
    final hutches =
        ref.watch(itemsProvider(CatalogKind.hutches)).value ??
        const <CatalogItem>[];
    final places =
        ref.watch(itemsProvider(CatalogKind.places)).value ??
        const <CatalogItem>[];
    final kinds =
        ref.watch(itemsProvider(CatalogKind.kinds)).value ??
        const <CatalogItem>[];
    final picked = ref.watch(selectedPlaceProvider);
    final place =
        places.where((p) => p.id == picked).firstOrNull ?? places.firstOrNull;
    final plans =
        ref.watch(feedingPlansProvider).value ?? const <String, FeedingPlan>{};
    final checks =
        ref.watch(feedingChecksProvider(day)).value ??
        const <String, FeedingCheck>{};

    var total = 0;
    var done = 0;
    final groups = <(CatalogItem, List<Widget>)>[];
    for (final hutch in hutches.where(
      (h) => place == null || h.parentId == place.id,
    )) {
      final rows = <Widget>[];
      for (final link in links.where((l) => l.hutchId == hutch.id)) {
        final kind = kinds.where((k) => k.id == link.kindId).firstOrNull;
        final plan = effectivePlan(plans, hutch.id, link.kindId);
        if (kind == null || plan == null) continue;
        final moments = <(int, String, bool)>[
          for (var i = 0; i < plan.times.length; i++) (i, plan.times[i], false),
          for (var i = 0; i < plan.drinkTimes.length; i++)
            (drinkSlotOffset + i, plan.drinkTimes[i], true),
        ]..sort((a, b) => a.$2.compareTo(b.$2));
        for (final (slot, time, isDrink) in moments) {
          final check = checks[checkId(day, link.id, slot)];
          total++;
          if (check != null) done++;
          rows.add(
            _FeedCard(
              time: time,
              kind: kind,
              count: link.count,
              plan: plan,
              isDrink: isDrink,
              check: check,
              onToggle: () => toggleFeedingCheck(
                ref,
                day: day,
                linkId: link.id,
                slot: slot,
                checked: check == null,
              ),
            ),
          );
        }
      }
      if (rows.isNotEmpty) groups.add((hutch, rows));
    }

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.greetingMorning
        : hour < 18
        ? l10n.greetingAfternoon
        : l10n.greetingEvening;

    final broods = (ref.watch(broodsProvider).value ?? const <Brood>[])
        .where(
          (b) =>
              b.statusOn(DateTime.now()) == BroodStatus.active &&
              (place == null || broodPlaceId(b, hutches, places) == place.id),
        )
        .toList();
    final allEggs = ref.watch(eggLogsProvider).value ?? const <String, int>{};
    final eggsByPlace =
        ref.watch(eggsByPlaceProvider).value ??
        const <String, Map<String, int>>{};
    final eggsToday = place == null
        ? 0
        : eggsForPlace(
                allEggs,
                eggsByPlace,
                place.id,
                place.id == places.first.id,
              )[dayKey(DateTime.now())] ??
              0;
    final tabs = ref.read(tabIndexProvider.notifier);
    final kindsForBroods =
        ref.watch(itemsProvider(CatalogKind.kinds)).value ??
        const <CatalogItem>[];
    final now = DateTime.now();
    final broodCaption = broods.isEmpty
        ? l10n.nobodyBrooding
        : broods.length == 1
        ? '${kindsForBroods.where((k) => k.id == broods.first.kindId).firstOrNull?.name ?? ''} · '
              '${l10n.broodDayOf(broods.first.dayNumberOn(now)!, broods.first.days)}'
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
        actions: [
          IconButton(
            tooltip: l10n.comments,
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const CommentsScreen()),
            ),
          ),
          IconButton(
            tooltip: l10n.openSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const PlaceFilter(),
          TileGrid(
            children: [
              StatTile(
                icon: Icons.egg_outlined,
                label: l10n.todayEggs,
                value: '$eggsToday',
                caption: l10n.eggsToday,
                accent: sunnyDark,
                onTap: () => tabs.select(tabEggs),
              ),
              StatTile(
                icon: Icons.egg_alt_outlined,
                label: l10n.brooding,
                value: '${broods.length}',
                caption: broodCaption,
                accent: berry,
                onTap: () => tabs.select(tabBrooding),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.checklist, size: 20, color: berry),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.todayTasks,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        if (total > 0)
                          Text(
                            '$done/$total',
                            style: theme.textTheme.titleMedium,
                          ),
                      ],
                    ),
                  ),
                  if (total > 0) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: done / total,
                        minHeight: 8,
                      ),
                    ),
                    if (done == total)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.allDone,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                  ],
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.nothingToFeed,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final (hutch, rows) in groups) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.place, size: 20, color: berry),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hutch.name,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final row in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: row,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({
    required this.time,
    required this.kind,
    required this.count,
    required this.plan,
    required this.isDrink,
    required this.check,
    required this.onToggle,
  });

  final String time;
  final CatalogItem kind;
  final int count;
  final FeedingPlan plan;
  final bool isDrink;
  final FeedingCheck? check;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = check != null;
    final details = [
      isDrink ? l10n.drinkLabel : l10n.eatLabel,
      if (isDrink && plan.drink.isNotEmpty) plan.drink,
      if (isDrink && plan.drinkAmount.isNotEmpty) plan.drinkAmount,
      if (!isDrink && plan.food.isNotEmpty) plan.food,
      if (!isDrink && plan.amount.isNotEmpty) plan.amount,
    ].join(' · ');

    return Card(
      color: done
          ? theme.colorScheme.primary.withValues(alpha: 0.12)
          : theme.colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ItemThumb(ownerId: kind.id, icon: Icons.pets, size: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$time · ${kind.name}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      l10n.animalsCount(count),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (details.isNotEmpty)
                      Text(details, style: theme.textTheme.bodyMedium),
                    if (done)
                      Text(
                        l10n.doneBy(check!.byName),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 1.5,
                child: Checkbox(
                  value: done,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (_) => onToggle(),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
