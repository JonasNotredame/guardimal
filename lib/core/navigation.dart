import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Index of the selected bottom navigation tab, so other screens can switch tabs.
class TabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final tabIndexProvider = NotifierProvider<TabIndexNotifier, int>(
  TabIndexNotifier.new,
);

const tabToday = 0;
const tabPlaces = 1;
const tabKinds = 2;
const tabEggs = 3;
const tabBrooding = 4;
