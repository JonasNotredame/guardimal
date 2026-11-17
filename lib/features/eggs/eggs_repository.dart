import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../household/household_repository.dart';
import 'egg_stats.dart';

/// One document per day with a count that only changes through increments,
/// so two people collecting offline never overwrite each other.
class EggsRepository {
  EggsRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('households').doc(_householdId).collection('eggLogs');

  Stream<Map<String, int>> watch() => _col.snapshots().map(
    (snap) => {
      for (final d in snap.docs)
        d.id: (d.data()['count'] as num?)?.toInt() ?? 0,
    },
  );

  /// Eggs per day per address. Eggs without an address (older data)
  /// are only part of the day total.
  Stream<Map<String, Map<String, int>>> watchByPlace() => _col.snapshots().map(
    (snap) => {
      for (final d in snap.docs)
        d.id: {
          for (final e in ((d.data()['byPlace'] as Map?) ?? const {}).entries)
            e.key as String: (e.value as num).toInt(),
        },
    },
  );

  void add(DateTime day, int delta, {String? placeId}) {
    if (delta == 0) return;
    final key = eggDayKey(day);
    unawaited(
      _col
          .doc(key)
          .set({
            'date': key,
            'count': FieldValue.increment(delta),
            if (placeId != null)
              'byPlace': {placeId: FieldValue.increment(delta)},
          }, SetOptions(merge: true))
          .catchError((Object e) => debugPrint('Firestore write failed: $e')),
    );
  }
}

final eggsRepositoryProvider = Provider<EggsRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return EggsRepository(ref.watch(firestoreProvider), householdId);
});

final eggLogsProvider = StreamProvider<Map<String, int>>((ref) {
  final repo = ref.watch(eggsRepositoryProvider);
  if (repo == null) return Stream.value(const {});
  return repo.watch();
});

final eggsByPlaceProvider = StreamProvider<Map<String, Map<String, int>>>((
  ref,
) {
  final repo = ref.watch(eggsRepositoryProvider);
  if (repo == null) return Stream.value(const {});
  return repo.watchByPlace();
});
