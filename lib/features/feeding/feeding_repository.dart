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
    this.drink = '',
    this.drinkTimes = const [],
    this.drinkAmount = '',
  });

  final String food;
  final String amount;

  /// Feeding moments as "HH:mm", sorted.
  final List<String> times;
  final String notes;

  /// What to give to drink (optional) and its own moments as "HH:mm", sorted.
  final String drink;
  final List<String> drinkTimes;
  final String drinkAmount;

  bool sameAs(FeedingPlan? other) =>
      other != null &&
      food.trim() == other.food.trim() &&
      amount.trim() == other.amount.trim() &&
      notes.trim() == other.notes.trim() &&
      drink.trim() == other.drink.trim() &&
      drinkAmount.trim() == other.drinkAmount.trim() &&
      listEquals(([...times]..sort()), ([...other.times]..sort())) &&
      listEquals(([...drinkTimes]..sort()), ([...other.drinkTimes]..sort()));

  bool get isEmpty =>
      food.isEmpty &&
      amount.isEmpty &&
      times.isEmpty &&
      notes.isEmpty &&
      drink.isEmpty &&
      drinkAmount.isEmpty &&
      drinkTimes.isEmpty;
}

class FeedingCheck {
  const FeedingCheck({
    required this.id,
    required this.byName,
    required this.createdAt,
  });

  final String id;
  final String byName;
  final DateTime createdAt;
}

/// A ticked feeding moment, for the history.
class FeedingEntry {
  const FeedingEntry({
    required this.linkId,
    required this.slot,
    required this.byName,
    required this.createdAt,
  });

  final String linkId;
  final int slot;
  final String byName;
  final DateTime createdAt;
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Check slots of drink moments start here, so they never clash with food slots.
const drinkSlotOffset = 100;

String checkId(String day, String linkId, int slot) => '${day}_${linkId}_$slot';

/// The plan for one kind in one hutch: the hutch override wins over the kind default.
FeedingPlan? effectivePlan(
  Map<String, FeedingPlan> plans,
  String hutchId,
  String kindId,
) {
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

  CollectionReference<Map<String, dynamic>> get _plans =>
      _household.collection('feedingPlans');
  CollectionReference<Map<String, dynamic>> get _checks =>
      _household.collection('feedingChecks');

  Stream<Map<String, FeedingPlan>> watchPlans() => _plans.snapshots().map(
    (snap) => {
      for (final d in snap.docs)
        d.id: FeedingPlan(
          food: d.data()['food'] as String? ?? '',
          amount: d.data()['amount'] as String? ?? '',
          times: List<String>.from(d.data()['times'] as List? ?? const []),
          notes: d.data()['notes'] as String? ?? '',
          drink: d.data()['drink'] as String? ?? '',
          drinkAmount: d.data()['drinkAmount'] as String? ?? '',
          drinkTimes: List<String>.from(
            d.data()['drinkTimes'] as List? ?? const [],
          ),
        ),
    },
  );

  /// [planId] is the kind id for a default plan, or the hutch-kind link id for an override.
  void savePlan(String planId, FeedingPlan plan) {
    final times = [...plan.times]..sort();
    final drinkTimes = [...plan.drinkTimes]..sort();
    unawaited(
      _plans
          .doc(planId)
          .set({
            'food': plan.food.trim(),
            'amount': plan.amount.trim(),
            'times': times,
            'notes': plan.notes.trim(),
            'drink': plan.drink.trim(),
            'drinkAmount': plan.drinkAmount.trim(),
            'drinkTimes': drinkTimes,
          })
          .catchError(_log),
    );
  }

  void deletePlan(String planId) =>
      unawaited(_plans.doc(planId).delete().catchError(_log));

  Stream<Map<String, FeedingCheck>> watchChecks(String day) => _checks
      .where('date', isEqualTo: day)
      .snapshots()
      .map(
        (snap) => {
          for (final d in snap.docs)
            d.id: FeedingCheck(
              id: d.id,
              byName: d.data()['byName'] as String? ?? '',
              createdAt:
                  (d.data()['createdAt'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
            ),
        },
      );

  Stream<List<FeedingEntry>> watchRecentChecks() => _checks
      .orderBy('createdAt', descending: true)
      .limit(300)
      .snapshots()
      .map(
        (snap) => [
          for (final d in snap.docs)
            if (d.data()['linkId'] is String && d.data()['createdAt'] != null)
              FeedingEntry(
                linkId: d.data()['linkId'] as String,
                slot: (d.data()['slot'] as num?)?.toInt() ?? 0,
                byName: d.data()['byName'] as String? ?? '',
                createdAt: (d.data()['createdAt'] as Timestamp).toDate(),
              ),
        ],
      );

  void setChecked({
    required String day,
    required String linkId,
    required int slot,
    required bool checked,
    required Actor actor,
  }) {
    final doc = _checks.doc(checkId(day, linkId, slot));
    if (checked) {
      unawaited(
        doc
            .set({
              'date': day,
              'linkId': linkId,
              'slot': slot,
              'byUid': actor.uid,
              'byName': actor.name,
              'createdAt': FieldValue.serverTimestamp(),
            })
            .catchError(_log),
      );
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

final recentFeedingChecksProvider = StreamProvider<List<FeedingEntry>>((ref) {
  final repo = ref.watch(feedingRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchRecentChecks();
});

final feedingChecksProvider =
    StreamProvider.family<Map<String, FeedingCheck>, String>((ref, day) {
      final repo = ref.watch(feedingRepositoryProvider);
      if (repo == null) return Stream.value(const {});
      return repo.watchChecks(day);
    });
