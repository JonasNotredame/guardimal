import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../animals/animals_repository.dart';
import '../household/household_repository.dart';

enum IncubatorAction { filled, turned, water, settings, hatched }

class IncubatorLog {
  const IncubatorLog({
    required this.id,
    required this.action,
    required this.at,
    required this.byName,
    this.eggs,
    this.temperature,
    this.humidity,
  });

  final String id;
  final IncubatorAction action;
  final DateTime at;
  final String byName;
  final int? eggs;
  final double? temperature;
  final double? humidity;
}

/// Append-only log of what was done to the incubator.
class IncubatorRepository {
  IncubatorRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  CollectionReference<Map<String, dynamic>> get _col => _db
      .collection('households')
      .doc(_householdId)
      .collection('incubatorLogs');

  Stream<List<IncubatorLog>> watch() => _col.snapshots().map(
    (snap) => snap.docs.map((d) {
      final data = d.data();
      return IncubatorLog(
        id: d.id,
        action: IncubatorAction.values.firstWhere(
          (a) => a.name == data['action'],
          orElse: () => IncubatorAction.turned,
        ),
        at: (data['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
        byName: data['byName'] as String? ?? '',
        eggs: (data['eggs'] as num?)?.toInt(),
        temperature: (data['temperature'] as num?)?.toDouble(),
        humidity: (data['humidity'] as num?)?.toDouble(),
      );
    }).toList()..sort((a, b) => b.at.compareTo(a.at)),
  );

  void add(
    IncubatorAction action,
    Actor actor, {
    DateTime? at,
    int? eggs,
    double? temperature,
    double? humidity,
  }) {
    unawaited(
      _col
          .add({
            'action': action.name,
            'at': Timestamp.fromDate(at ?? DateTime.now()),
            'byUid': actor.uid,
            'byName': actor.name,
            'eggs': ?eggs,
            'temperature': ?temperature,
            'humidity': ?humidity,
          })
          .catchError((Object e) {
            debugPrint('Firestore write failed: $e');
            return _col.doc();
          }),
    );
  }

  void delete(String id) => unawaited(
    _col
        .doc(id)
        .delete()
        .catchError((Object e) => debugPrint('Firestore write failed: $e')),
  );
}

final incubatorRepositoryProvider = Provider<IncubatorRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return IncubatorRepository(ref.watch(firestoreProvider), householdId);
});

final incubatorLogsProvider = StreamProvider<List<IncubatorLog>>((ref) {
  final repo = ref.watch(incubatorRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watch();
});
