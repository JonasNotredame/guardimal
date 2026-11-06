import 'package:flutter/material.dart';

import 'features/catalog/catalog_repository.dart';
import 'features/catalog/catalog_screens.dart';
import 'features/feeding/feeding_widgets.dart';
import 'features/household/home_screen.dart';
import 'l10n/app_localizations.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
      const HomeScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.today), label: l10n.today),
          NavigationDestination(icon: const Icon(Icons.landscape), label: l10n.places),
          NavigationDestination(icon: const Icon(Icons.pets), label: l10n.animalKinds),
          NavigationDestination(icon: const Icon(Icons.home), label: l10n.household),
        ],
      ),
    );
  }
}
