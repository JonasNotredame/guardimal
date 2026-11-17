import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'navigation.dart';

/// Bottom navigation shared by the main shell and pushed detail screens.
class MainNavBar extends ConsumerWidget {
  const MainNavBar({super.key, this.popToRoot = false});

  /// Detail screens go back to the main shell when a tab is picked.
  final bool popToRoot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return NavigationBar(
      selectedIndex: ref.watch(tabIndexProvider),
      onDestinationSelected: (i) {
        ref.read(tabIndexProvider.notifier).select(i);
        if (popToRoot) Navigator.of(context).popUntil((r) => r.isFirst);
      },
      destinations: [
        NavigationDestination(icon: const Icon(Icons.today), label: l10n.today),
        NavigationDestination(
          icon: const Icon(Icons.landscape),
          label: l10n.places,
        ),
        NavigationDestination(
          icon: const Icon(Icons.pets),
          label: l10n.animalKinds,
        ),
        NavigationDestination(icon: const Icon(Icons.egg), label: l10n.eggs),
        NavigationDestination(
          icon: const Icon(Icons.egg_alt),
          label: l10n.brooding,
        ),
      ],
    );
  }
}
