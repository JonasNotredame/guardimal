import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../animals/animals_repository.dart';
import '../household/household_repository.dart';

class FeedingPlan {
  const FeedingPlan({
    this.food = '',
    this.amount = '',
    this.times = const [],
    this.notes = '',
  });

  final String food;
  final String amount;

  /// Feeding moments as "HH:mm", sorted.
  final List<String> times;
  final String notes;

  bool get isEmpty => food.isEmpty && amount.isEmpty && times.isEmpty && notes.isEmpty;
}

class FeedingCheck {
  const FeedingCheck({required this.id, required this.byName, required this.createdAt});

  final String id;
  final String byName;
  final DateTime createdAt;
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String checkId(String day, String linkId, int slot) => '${day}_${linkId}_$slot';

/// The plan for one kind in one hutch: the hutch override wins over the kind default.
FeedingPlan? effectivePlan(Map<String, FeedingPlan> plans, String hutchId, String kindId) {
  final override = plans[AnimalsRepository.linkId(hutchId, kindId)];
  if (override != null && !override.isEmpty) return override;
  return plans[kindId];
}

class FeedingRepository {
  FeedingRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  DocumentReference<Map<String, dynamic>> get _household =>
      _db.collection('households').doc(_householdId);

  CollectionReference<Map<String, dynamic>> get _plans => _household.collection('feedingPlans');
  CollectionReference<Map<String, dynamic>> get _checks => _household.collection('feedingChecks');

  Stream<Map<String, FeedingPlan>> watchPlans() => _plans.snapshots().map((snap) => {
        for (final d in snap.docs)
          d.id: FeedingPlan(
            food: d.data()['food'] as String? ?? '',
            amount: d.data()['amount'] as String? ?? '',
            times: List<String>.from(d.data()['times'] as List? ?? const []),
            notes: d.data()['notes'] as String? ?? '',
          ),
      });

  /// [planId] is the kind id for a default plan, or the hutch-kind link id for an override.
  void savePlan(String planId, FeedingPlan plan) {
    final times = [...plan.times]..sort();
    unawaited(_plans.doc(planId).set({
      'food': plan.food.trim(),
      'amount': plan.amount.trim(),
      'times': times,
      'notes': plan.notes.trim(),
    }).catchError(_log));
  }

  void deletePlan(String planId) => unawaited(_plans.doc(planId).delete().catchError(_log));

  Stream<Map<String, FeedingCheck>> watchChecks(String day) =>
      _checks.where('date', isEqualTo: day).snapshots().map((snap) => {
            for (final d in snap.docs)
              d.id: FeedingCheck(
                id: d.id,
                byName: d.data()['byName'] as String? ?? '',
                createdAt: (d.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              ),
          });

  void setChecked({
    required String day,
    required String linkId,
    required int slot,
    required bool checked,
    required Actor actor,
  }) {
    final doc = _checks.doc(checkId(day, linkId, slot));
    if (checked) {
      unawaited(doc.set({
        'date': day,
        'linkId': linkId,
        'slot': slot,
        'byUid': actor.uid,
        'byName': actor.name,
        'createdAt': FieldValue.serverTimestamp(),
      }).catchError(_log));
    } else {
      unawaited(doc.delete().catchError(_log));
    }
  }

  void _log(Object e) => debugPrint('Firestore write failed: $e');
}

final feedingRepositoryProvider = Provider<FeedingRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return FeedingRepository(ref.watch(firestoreProvider), householdId);
});

final feedingPlansProvider = StreamProvider<Map<String, FeedingPlan>>((ref) {
  final repo = ref.watch(feedingRepositoryProvider);
  if (repo == null) return Stream.value(const {});
  return repo.watchPlans();
});

final feedingChecksProvider = StreamProvider.family<Map<String, FeedingCheck>, String>((ref, day) {
  final repo = ref.watch(feedingRepositoryProvider);
  if (repo == null) return Stream.value(const {});
  return repo.watchChecks(day);
});
