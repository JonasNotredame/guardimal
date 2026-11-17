import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/main_nav_bar.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../animals/animals_repository.dart';
import '../animals/animals_widgets.dart';
import '../catalog/catalog_repository.dart';
import 'incubator_repository.dart';

String incubatorLabel(AppLocalizations l10n, IncubatorAction a) => switch (a) {
  IncubatorAction.filled => l10n.incubatorFilled,
  IncubatorAction.turned => l10n.incubatorTurned,
  IncubatorAction.water => l10n.incubatorWater,
  IncubatorAction.settings => l10n.incubatorSettings,
  IncubatorAction.hatched => l10n.incubatorHatched,
};

IconData incubatorIcon(IncubatorAction a) => switch (a) {
  IncubatorAction.filled => Icons.egg_alt,
  IncubatorAction.turned => Icons.autorenew,
  IncubatorAction.water => Icons.water_drop_outlined,
  IncubatorAction.settings => Icons.thermostat,
  IncubatorAction.hatched => Icons.cruelty_free,
};

String incubatorDetail(AppLocalizations l10n, IncubatorLog log) {
  final nf = NumberFormat('0.#');
  return [
    if (log.eggs != null) l10n.eggsCount(log.eggs!),
    if (log.temperature != null) '${nf.format(log.temperature)} °C',
    if (log.humidity != null) '${nf.format(log.humidity)} %',
  ].join(' · ');
}

/// Eggs now inside and how many hatched in the current batch. Fills add up until the
/// incubator is empty; the next fill after that starts a new batch.
({int inside, int hatched}) incubatorTotals(List<IncubatorLog> logs) {
  final sorted = [
    ...logs.where(
      (l) =>
          l.action == IncubatorAction.filled ||
          l.action == IncubatorAction.hatched,
    ),
  ]..sort((a, b) => a.at.compareTo(b.at));
  var inside = 0;
  var hatched = 0;
  for (final l in sorted) {
    final n = l.eggs ?? 0;
    if (l.action == IncubatorAction.filled) {
      if (inside == 0) hatched = 0;
      inside += n;
    } else {
      hatched += n;
      inside = (inside - n).clamp(0, 1 << 20);
    }
  }
  return (inside: inside, hatched: hatched);
}

/// The actions offered on the incubator screen; water in old logs still shows in the history.
const _shown = [
  IncubatorAction.filled,
  IncubatorAction.hatched,
  IncubatorAction.turned,
  IncubatorAction.settings,
];

class IncubatorScreen extends ConsumerWidget {
  const IncubatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString())
        .add_Hm();
    final logs =
        ref.watch(incubatorLogsProvider).value ?? const <IncubatorLog>[];
    final canEdit = ref.watch(canEditProvider);
    final totals = incubatorTotals(logs);

    RowTile row(IncubatorAction a) {
      final log = logs.where((l) => l.action == a).firstOrNull;
      final detail = log == null ? '' : incubatorDetail(l10n, log);
      return RowTile(
        leading: Icon(incubatorIcon(a), size: 22, color: scheme.primary),
        title: incubatorLabel(l10n, a),
        subtitle: log == null
            ? l10n.incubatorNever
            : [fmt.format(log.at), if (detail.isNotEmpty) detail].join(' · '),
      );
    }

    ActionTile action(IncubatorAction a) => ActionTile(
      icon: incubatorIcon(a),
      label: incubatorLabel(l10n, a),
      onTap: () => _log(context, ref, a, logs),
    );

    Widget stat(IconData icon, String text) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.onPrimaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      appBar: AppBar(
        title: Text(l10n.incubator),
        actions: [
          IconButton(
            tooltip: l10n.history,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const ActivityScreen(incubatorOnly: true),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (canEdit) ...[
            ActionBar(actions: [action(_shown[0]), action(_shown[1])]),
            const SizedBox(height: 8),
            ActionBar(actions: [action(_shown[2]), action(_shown[3])]),
            const SizedBox(height: 16),
          ],
          SectionCard(
            icon: Icons.kitchen_outlined,
            title: l10n.incubator,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  stat(Icons.egg_alt, l10n.incubatorInside(totals.inside)),
                  const SizedBox(width: 8),
                  stat(
                    Icons.cruelty_free,
                    l10n.incubatorHatchedCount(totals.hatched),
                  ),
                ],
              ),
              for (final a in _shown) row(a),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact tile for the broods screen; opens [IncubatorScreen].
class IncubatorCard extends ConsumerWidget {
  const IncubatorCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final logs =
        ref.watch(incubatorLogsProvider).value ?? const <IncubatorLog>[];
    final totals = incubatorTotals(logs);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const IncubatorScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.kitchen_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.incubator, style: theme.textTheme.titleMedium),
                    Text(
                      '${l10n.incubatorInside(totals.inside)} · ${l10n.incubatorHatchedCount(totals.hatched)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _log(
  BuildContext context,
  WidgetRef ref,
  IncubatorAction action,
  List<IncubatorLog> logs,
) async {
  final actor = currentActor(ref);
  final repo = ref.read(incubatorRepositoryProvider);
  if (actor == null || repo == null) return;
  if (action == IncubatorAction.turned || action == IncubatorAction.water) {
    repo.add(action, actor);
    return;
  }
  final l10n = AppLocalizations.of(context);
  final fmt = DateFormat.yMMMd(Localizations.localeOf(context).toString());
  var day = DateTime.now();
  final isHatched = action == IncubatorAction.hatched;
  final totals = incubatorTotals(logs);
  final hatchedMax = isHatched && totals.inside > 0 ? totals.inside : null;
  var eggs = 1;
  final lastSettings = logs
      .where((l) => l.action == IncubatorAction.settings)
      .firstOrNull;
  final temp = TextEditingController(
    text: '${lastSettings?.temperature ?? 37.5}',
  );
  final humidity = TextEditingController(
    text: '${lastSettings?.humidity ?? 55}',
  );
  final isSettings = action == IncubatorAction.settings;

  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(incubatorLabel(l10n, action)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PickerField(
              label: l10n.incubatorWhen,
              value: fmt.format(day),
              onTap: () async {
                final p = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (p != null) setState(() => day = p);
              },
            ),
            const SizedBox(height: 16),
            if (isSettings) ...[
              TextField(
                controller: temp,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.incubatorTemperature,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: humidity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.incubatorHumidity),
              ),
            ] else
              StepperField(
                label: l10n.incubatorEggs,
                value: eggs,
                min: 1,
                max: hatchedMax,
                onChanged: (v) => setState(() => eggs = v),
              ),
            if (isHatched) ...[
              const SizedBox(height: 12),
              Text(
                l10n.incubatorHatchedTotal(totals.hatched + eggs),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ],
        ),
        actions: [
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
  if (ok != true) return;
  final now = DateTime.now();
  final at = DateTime(day.year, day.month, day.day, now.hour, now.minute);
  if (isSettings) {
    double? parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
    repo.add(
      action,
      actor,
      at: at,
      temperature: parse(temp.text),
      humidity: parse(humidity.text),
    );
  } else {
    repo.add(action, actor, at: at, eggs: eggs);
  }
}

class _Entry {
  const _Entry({
    required this.at,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.logId,
    this.leading,
  });

  final DateTime at;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? logId;
  final String? leading;
}

/// Everything that happened: animals added, removed or moved, and incubator work.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key, this.incubatorOnly = false});

  final bool incubatorOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString())
        .add_Hm();
    final canEdit = ref.watch(canEditProvider);
    final logs =
        ref.watch(incubatorLogsProvider).value ?? const <IncubatorLog>[];
    final counts = incubatorOnly
        ? const <CountEvent>[]
        : ref.watch(countEventsProvider).value ?? const <CountEvent>[];

    final entries = <_Entry>[
      for (final l in logs)
        _Entry(
          at: l.at,
          icon: incubatorIcon(l.action),
          title: [
            incubatorLabel(l10n, l.action),
            incubatorDetail(l10n, l),
          ].where((s) => s.isNotEmpty).join(' · '),
          subtitle: '${fmt.format(l.at)} · ${l.byName}',
          logId: l.id,
        ),
      for (final e in counts)
        _Entry(
          at: e.createdAt,
          icon: Icons.pets,
          leading: e.delta > 0 ? '+${e.delta}' : '${e.delta}',
          title:
              '${e.kindName} · ${e.hutchName} · ${reasonLabel(l10n, e.reason)}',
          subtitle: '${fmt.format(e.createdAt)} · ${e.byName}',
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      appBar: AppBar(title: Text(incubatorOnly ? l10n.history : l10n.activity)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: entries.isEmpty
          ? Center(child: Text(l10n.noHistoryYet))
          : ListView(
              children: [
                for (final e in entries)
                  ListTile(
                    leading: CircleAvatar(
                      child: e.leading != null
                          ? Text(e.leading!)
                          : Icon(e.icon, size: 20),
                    ),
                    title: Text(e.title),
                    subtitle: Text(e.subtitle),
                    trailing: canEdit && e.logId != null
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref
                                .read(incubatorRepositoryProvider)
                                ?.delete(e.logId!),
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}
