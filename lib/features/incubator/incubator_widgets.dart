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

/// Eggs from the last fill, and how many of those hatched since.
({int inside, int hatched}) incubatorTotals(List<IncubatorLog> logs) {
  final lastFill = logs.where((l) => l.action == IncubatorAction.filled).firstOrNull;
  if (lastFill == null) return (inside: 0, hatched: 0);
  final hatched = logs
      .where((l) => l.action == IncubatorAction.hatched && !l.at.isBefore(lastFill.at))
      .fold(0, (sum, l) => sum + (l.eggs ?? 0));
  return (inside: ((lastFill.eggs ?? 0) - hatched).clamp(0, 1 << 20), hatched: hatched);
}

class IncubatorCard extends ConsumerWidget {
  const IncubatorCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString()).add_Hm();
    final logs = ref.watch(incubatorLogsProvider).value ?? const <IncubatorLog>[];
    final canEdit = ref.watch(canEditProvider);
    final totals = incubatorTotals(logs);

    Widget row(IncubatorAction a) {
      final log = logs.where((l) => l.action == a).firstOrNull;
      final detail = log == null ? '' : incubatorDetail(l10n, log);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(incubatorIcon(a), size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(incubatorLabel(l10n, a))),
            Text(
              log == null
                  ? l10n.incubatorNever
                  : [fmt.format(log.at), if (detail.isNotEmpty) detail].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.kitchen_outlined),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.incubator, style: theme.textTheme.titleLarge)),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ActivityScreen(incubatorOnly: true),
                    ),
                  ),
                  child: Text(l10n.logbook),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.incubatorInside(totals.inside)} · ${l10n.incubatorHatchedCount(totals.hatched)}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final a in IncubatorAction.values) row(a),
            if (canEdit) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in IncubatorAction.values)
                    ActionChip(
                      avatar: Icon(incubatorIcon(a), size: 18),
                      label: Text(incubatorLabel(l10n, a)),
                      onPressed: () => _log(context, ref, a, logs),
                    ),
                ],
              ),
            ],
          ],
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
  var eggs = action == IncubatorAction.hatched ? 1 : 10;
  final lastSettings = logs.where((l) => l.action == IncubatorAction.settings).firstOrNull;
  final temp = TextEditingController(text: '${lastSettings?.temperature ?? 37.5}');
  final humidity = TextEditingController(text: '${lastSettings?.humidity ?? 55}');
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
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.incubatorTemperature),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: humidity,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.incubatorHumidity),
              ),
            ] else
              StepperField(
                label: l10n.incubatorEggs,
                value: eggs,
                onChanged: (v) => setState(() => eggs = v),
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
    repo.add(action, actor, at: at, temperature: parse(temp.text), humidity: parse(humidity.text));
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
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toString()).add_Hm();
    final canEdit = ref.watch(canEditProvider);
    final logs = ref.watch(incubatorLogsProvider).value ?? const <IncubatorLog>[];
    final counts = incubatorOnly
        ? const <CountEvent>[]
        : ref.watch(countEventsProvider).value ?? const <CountEvent>[];

    final entries = <_Entry>[
      for (final l in logs)
        _Entry(
          at: l.at,
          icon: incubatorIcon(l.action),
          title: [incubatorLabel(l10n, l.action), incubatorDetail(l10n, l)]
              .where((s) => s.isNotEmpty)
              .join(' · '),
          subtitle: '${fmt.format(l.at)} · ${l.byName}',
          logId: l.id,
        ),
      for (final e in counts)
        _Entry(
          at: e.createdAt,
          icon: Icons.pets,
          leading: e.delta > 0 ? '+${e.delta}' : '${e.delta}',
          title: '${e.kindName} · ${e.hutchName} · ${reasonLabel(l10n, e.reason)}',
          subtitle: '${fmt.format(e.createdAt)} · ${e.byName}',
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      appBar: AppBar(title: Text(incubatorOnly ? l10n.logbook : l10n.activity)),
      bottomNavigationBar: const MainNavBar(popToRoot: true),
      body: entries.isEmpty
          ? Center(child: Text(l10n.noHistoryYet))
          : ListView(
              children: [
                for (final e in entries)
                  ListTile(
                    leading: CircleAvatar(
                      child: e.leading != null ? Text(e.leading!) : Icon(e.icon, size: 20),
                    ),
                    title: Text(e.title),
                    subtitle: Text(e.subtitle),
                    trailing: canEdit && e.logId != null
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                ref.read(incubatorRepositoryProvider)?.delete(e.logId!),
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}
