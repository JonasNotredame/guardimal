import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../household/household_repository.dart';

enum CountReason { initial, born, died, sold, bought, moved, other }

CountReason _reasonFrom(String? name) => CountReason.values.firstWhere(
  (r) => r.name == name,
  orElse: () => CountReason.other,
);

class HutchKind {
  const HutchKind({
    required this.id,
    required this.hutchId,
    required this.kindId,
    required this.count,
  });

  final String id;
  final String hutchId;
  final String kindId;
  final int count;
}

class CountEvent {
  const CountEvent({
    required this.id,
    required this.hutchId,
    required this.kindId,
    required this.hutchName,
    required this.kindName,
    required this.delta,
    required this.reason,
    required this.byName,
    required this.createdAt,
  });

  final String id;
  final String hutchId;
  final String kindId;
  final String hutchName;
  final String kindName;
  final int delta;
  final CountReason reason;
  final String byName;
  final DateTime createdAt;
}

class Actor {
  const Actor({required this.uid, required this.name});

  final String uid;
  final String name;
}

/// Counts change through atomic increments, so two people editing offline
/// never overwrite each other. Every change also leaves a [CountEvent].
class AnimalsRepository {
  AnimalsRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  DocumentReference<Map<String, dynamic>> get _household =>
      _db.collection('households').doc(_householdId);

  CollectionReference<Map<String, dynamic>> get _links =>
      _household.collection('hutchKinds');
  CollectionReference<Map<String, dynamic>> get _events =>
      _household.collection('countEvents');

  static String linkId(String hutchId, String kindId) => '${hutchId}_$kindId';

  Stream<List<HutchKind>> watchLinks() => _links.snapshots().map(
    (snap) => snap.docs
        .map(
          (d) => HutchKind(
            id: d.id,
            hutchId: d.data()['hutchId'] as String,
            kindId: d.data()['kindId'] as String,
            count: (d.data()['count'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((l) => l.count > 0) // old zero-count links no longer show
        .toList(),
  );

  Stream<List<CountEvent>> watchEvents() {
    return _events
        .orderBy('createdAt', descending: true)
        .limit(300)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return CountEvent(
              id: d.id,
              hutchId: data['hutchId'] as String,
              kindId: data['kindId'] as String,
              hutchName: data['hutchName'] as String? ?? '',
              kindName: data['kindName'] as String? ?? '',
              delta: (data['delta'] as num).toInt(),
              reason: _reasonFrom(data['reason'] as String?),
              byName: data['byName'] as String? ?? '',
              createdAt:
                  (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            );
          }).toList(),
        );
  }

  void _stage(
    WriteBatch batch, {
    required String hutchId,
    required String kindId,
    required String hutchName,
    required String kindName,
    required int delta,
    required CountReason reason,
    required Actor actor,
    int? currentCount,
  }) {
    final link = _links.doc(linkId(hutchId, kindId));
    // An animal that reaches 0 leaves the location.
    if (currentCount != null && currentCount + delta <= 0) {
      batch.delete(link);
    } else {
      batch.set(link, {
        'hutchId': hutchId,
        'kindId': kindId,
        'count': FieldValue.increment(delta),
      }, SetOptions(merge: true));
    }
    batch.set(_events.doc(), {
      'hutchId': hutchId,
      'kindId': kindId,
      'hutchName': hutchName,
      'kindName': kindName,
      'delta': delta,
      'reason': reason.name,
      'byUid': actor.uid,
      'byName': actor.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void changeCount({
    required String hutchId,
    required String kindId,
    required String hutchName,
    required String kindName,
    required int delta,
    required CountReason reason,
    required Actor actor,
    int? currentCount,
  }) {
    final batch = _db.batch();
    _stage(
      batch,
      currentCount: currentCount,
      hutchId: hutchId,
      kindId: kindId,
      hutchName: hutchName,
      kindName: kindName,
      delta: delta,
      reason: reason,
      actor: actor,
    );
    _commit(batch);
  }

  void move({
    required String fromHutchId,
    required String fromHutchName,
    required String toHutchId,
    required String toHutchName,
    required String kindId,
    required String kindName,
    required int amount,
    required Actor actor,
    int? fromCount,
  }) {
    final batch = _db.batch();
    _stage(
      batch,
      currentCount: fromCount,
      hutchId: fromHutchId,
      kindId: kindId,
      hutchName: fromHutchName,
      kindName: kindName,
      delta: -amount,
      reason: CountReason.moved,
      actor: actor,
    );
    _stage(
      batch,
      hutchId: toHutchId,
      kindId: kindId,
      hutchName: toHutchName,
      kindName: kindName,
      delta: amount,
      reason: CountReason.moved,
      actor: actor,
    );
    _commit(batch);
  }

  void removeFromHutch({
    required HutchKind link,
    required String hutchName,
    required String kindName,
    required Actor actor,
  }) {
    final batch = _db.batch()..delete(_links.doc(link.id));
    if (link.count != 0) {
      batch.set(_events.doc(), {
        'hutchId': link.hutchId,
        'kindId': link.kindId,
        'hutchName': hutchName,
        'kindName': kindName,
        'delta': -link.count,
        'reason': CountReason.other.name,
        'byUid': actor.uid,
        'byName': actor.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    _commit(batch);
  }

  void _commit(WriteBatch batch) {
    unawaited(
      batch.commit().catchError(
        (Object e) => debugPrint('Firestore write failed: $e'),
      ),
    );
  }
}

final animalsRepositoryProvider = Provider<AnimalsRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return AnimalsRepository(ref.watch(firestoreProvider), householdId);
});

final hutchKindsProvider = StreamProvider<List<HutchKind>>((ref) {
  final repo = ref.watch(animalsRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchLinks();
});

final countEventsProvider = StreamProvider<List<CountEvent>>((ref) {
  final repo = ref.watch(animalsRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchEvents();
});
