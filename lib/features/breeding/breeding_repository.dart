import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../household/household_repository.dart';

/// A yearly breeding window with a recurring "go check" interval.
class BreedingPlan {
  const BreedingPlan({
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
    required this.intervalDays,
    this.note = '',
  });

  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
  final int intervalDays;
  final String note;
}

const reminderHour = 9;

/// Reminder moments (09:00 local) from [from] up to [horizonDays] ahead.
/// A window that crosses new year (for example Nov to Feb) is supported.
List<DateTime> reminderDates(
  BreedingPlan plan,
  DateTime from, {
  int horizonDays = 180,
  int max = 40,
}) {
  final interval = plan.intervalDays < 1 ? 1 : plan.intervalDays;
  final limit = from.add(Duration(days: horizonDays));
  final result = <DateTime>[];
  for (var year = from.year - 1; year <= limit.year; year++) {
    final start = DateTime(year, plan.startMonth, plan.startDay, reminderHour);
    var end = DateTime(year, plan.endMonth, plan.endDay, reminderHour);
    if (end.isBefore(start)) {
      end = DateTime(year + 1, plan.endMonth, plan.endDay, reminderHour);
    }
    for (
      var d = start;
      !d.isAfter(end);
      d = DateTime(d.year, d.month, d.day + interval, reminderHour)
    ) {
      if (d.isAfter(from) && !d.isAfter(limit)) result.add(d);
    }
  }
  result.sort();
  return result.take(max).toList();
}

class BreedingRepository {
  BreedingRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  CollectionReference<Map<String, dynamic>> get _col => _db
      .collection('households')
      .doc(_householdId)
      .collection('breedingPlans');

  Stream<Map<String, BreedingPlan>> watch() => _col.snapshots().map(
    (snap) => {
      for (final d in snap.docs)
        d.id: BreedingPlan(
          startMonth: (d.data()['startMonth'] as num).toInt(),
          startDay: (d.data()['startDay'] as num).toInt(),
          endMonth: (d.data()['endMonth'] as num).toInt(),
          endDay: (d.data()['endDay'] as num).toInt(),
          intervalDays: (d.data()['intervalDays'] as num).toInt(),
          note: d.data()['note'] as String? ?? '',
        ),
    },
  );

  void save(String kindId, BreedingPlan plan) {
    unawaited(
      _col
          .doc(kindId)
          .set({
            'startMonth': plan.startMonth,
            'startDay': plan.startDay,
            'endMonth': plan.endMonth,
            'endDay': plan.endDay,
            'intervalDays': plan.intervalDays,
            'note': plan.note.trim(),
          })
          .catchError(_log),
    );
  }

  void delete(String kindId) =>
      unawaited(_col.doc(kindId).delete().catchError(_log));

  void _log(Object e) => debugPrint('Firestore write failed: $e');
}

final breedingRepositoryProvider = Provider<BreedingRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return BreedingRepository(ref.watch(firestoreProvider), householdId);
});

final breedingPlansProvider = StreamProvider<Map<String, BreedingPlan>>((ref) {
  final repo = ref.watch(breedingRepositoryProvider);
  if (repo == null) return Stream.value(const {});
  return repo.watch();
});
