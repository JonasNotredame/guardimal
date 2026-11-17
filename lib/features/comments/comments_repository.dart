import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../animals/animals_repository.dart';
import '../household/household_repository.dart';

class Comment {
  const Comment({
    required this.id,
    required this.text,
    required this.byName,
    required this.byUid,
    required this.createdAt,
  });

  final String id;
  final String text;
  final String byName;
  final String byUid;
  final DateTime createdAt;
}

class CommentsRepository {
  CommentsRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('households').doc(_householdId).collection('comments');

  Stream<List<Comment>> watch() => _col
      .orderBy('createdAt', descending: true)
      .limit(200)
      .snapshots()
      .map(
        (snap) => snap.docs
            .map(
              (d) => Comment(
                id: d.id,
                text: d.data()['text'] as String? ?? '',
                byName: d.data()['byName'] as String? ?? '',
                byUid: d.data()['byUid'] as String? ?? '',
                createdAt:
                    (d.data()['createdAt'] as Timestamp?)?.toDate() ??
                    DateTime.now(),
              ),
            )
            .toList(),
      );

  void add(String text, Actor actor) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    unawaited(
      _col
          .add({
            'text': trimmed,
            'byUid': actor.uid,
            'byName': actor.name,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .then((_) {})
          .catchError(_log),
    );
  }

  void delete(String id) => unawaited(_col.doc(id).delete().catchError(_log));

  void _log(Object e) => debugPrint('Firestore write failed: $e');
}

final commentsRepositoryProvider = Provider<CommentsRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return CommentsRepository(ref.watch(firestoreProvider), householdId);
});

final commentsProvider = StreamProvider<List<Comment>>((ref) {
  final repo = ref.watch(commentsRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watch();
});
