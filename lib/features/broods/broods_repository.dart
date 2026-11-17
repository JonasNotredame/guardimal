import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../eggs/egg_stats.dart';
import '../household/household_repository.dart';

enum BroodStatus { upcoming, active, finished }

/// A real brooding period. [start] and [end] are both brooding days, so [days] is inclusive.
class Brood {
  const Brood({
    required this.id,
    required this.kindId,
    required this.start,
    required this.end,
    this.hutchId,
    this.placeId,
    this.eggs,
    this.note = '',
  });

  final String id;
  final String kindId;
  final String? hutchId;
  final String? placeId;
  final DateTime start;
  final DateTime end;
  final int? eggs;
  final String note;

  int get days => end.difference(start).inDays + 1;

  BroodStatus statusOn(DateTime today) {
    final t = dateOnly(today);
    if (t.isBefore(start)) return BroodStatus.upcoming;
    if (t.isAfter(end)) return BroodStatus.finished;
    return BroodStatus.active;
  }

  /// 1-based brooding day, or null outside the period.
  int? dayNumberOn(DateTime today) => statusOn(today) == BroodStatus.active
      ? dateOnly(today).difference(start).inDays + 1
      : null;

  int daysLeftOn(DateTime today) => end.difference(dateOnly(today)).inDays;

  int daysUntilStartOn(DateTime today) =>
      start.difference(dateOnly(today)).inDays;
}

DateTime endFromDays(DateTime start, int days) =>
    DateTime(start.year, start.month, start.day + (days < 1 ? 0 : days - 1));

int daysBetween(DateTime start, DateTime end) =>
    end.difference(dateOnly(start)).inDays + 1;

class BroodsRepository {
  BroodsRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('households').doc(_householdId).collection('broods');

  Stream<List<Brood>> watch() => _col.snapshots().map(
    (snap) => snap.docs.map((d) {
      final data = d.data();
      return Brood(
        id: d.id,
        kindId: data['kindId'] as String,
        hutchId: data['hutchId'] as String?,
        placeId: data['placeId'] as String?,
        start: parseEggDay(data['start'] as String),
        end: parseEggDay(data['end'] as String),
        eggs: (data['eggs'] as num?)?.toInt(),
        note: data['note'] as String? ?? '',
      );
    }).toList()..sort((a, b) => a.start.compareTo(b.start)),
  );

  void save(Brood brood) {
    final doc = brood.id.isEmpty ? _col.doc() : _col.doc(brood.id);
    unawaited(
      doc
          .set({
            'kindId': brood.kindId,
            'hutchId': brood.hutchId,
            'placeId': brood.placeId,
            'start': eggDayKey(brood.start),
            'end': eggDayKey(brood.end),
            'eggs': brood.eggs,
            'note': brood.note.trim(),
          })
          .catchError(_log),
    );
  }

  void delete(String id) => unawaited(_col.doc(id).delete().catchError(_log));

  void _log(Object e) => debugPrint('Firestore write failed: $e');
}

final broodsRepositoryProvider = Provider<BroodsRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return BroodsRepository(ref.watch(firestoreProvider), householdId);
});

final broodsProvider = StreamProvider<List<Brood>>((ref) {
  final repo = ref.watch(broodsRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watch();
});
