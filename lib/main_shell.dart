import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/navigation.dart';
import 'features/breeding/breeding_repository.dart';
import 'features/notifications/reminder_service.dart';

import 'features/catalog/catalog_repository.dart';
import 'features/catalog/catalog_screens.dart';
import 'features/feeding/feeding_widgets.dart';
import 'features/broods/broods_screen.dart';
import 'features/eggs/eggs_screen.dart';
import 'l10n/app_localizations.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  void _scheduleReminders() {
    if (!ref.read(canEditProvider)) return;
    final plans = ref.read(breedingPlansProvider).value ?? const <String, BreedingPlan>{};
    final kinds = ref.read(itemsProvider(CatalogKind.kinds)).value ?? const <CatalogItem>[];
    final l10n = AppLocalizations.of(context);
    final byName = <String, BreedingPlan>{
      for (final k in kinds) k.name: ?plans[k.id],
    };
    ReminderService.instance.reschedule(byName, l10n.breedingReminderBody);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(breedingPlansProvider, (_, _) => _scheduleReminders());
    ref.listen(itemsProvider(CatalogKind.kinds), (_, _) => _scheduleReminders());
    ref.listen(canEditProvider, (_, _) => _scheduleReminders());
    final l10n = AppLocalizations.of(context);
    final index = ref.watch(tabIndexProvider);
    final pages = <Widget>[
      const TodayScreen(),
      ItemListScreen(
        kind: CatalogKind.places,
        title: l10n.places,
        addLabel: l10n.addPlace,
        emptyText: l10n.noPlacesYet,
        icon: Icons.landscape,
      ),
      ItemListScreen(
        kind: CatalogKind.kinds,
        title: l10n.animalKinds,
        addLabel: l10n.addKind,
        emptyText: l10n.noKindsYet,
        icon: Icons.pets,
      ),
      const EggsScreen(),
      const BroodsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => ref.read(tabIndexProvider.notifier).select(i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.today), label: l10n.today),
          NavigationDestination(icon: const Icon(Icons.landscape), label: l10n.places),
          NavigationDestination(icon: const Icon(Icons.pets), label: l10n.animalKinds),
          NavigationDestination(icon: const Icon(Icons.egg), label: l10n.eggs),
          NavigationDestination(icon: const Icon(Icons.egg_alt), label: l10n.brooding),
        ],
      ),
    );
  }
}
