import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../household/household_repository.dart';

const maxPhotosPerItem = 5;

enum CatalogKind {
  places('places'),
  hutches('hutches'),
  kinds('kinds');

  const CatalogKind(this.path);
  final String path;
}

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.description,
    this.parentId,
    this.single = false,
    this.lastCleaned,
  });

  final String id;
  final String name;
  final String description;
  final String? parentId;

  /// Automatically created place when the household has only one location.
  final bool single;

  /// When a hutch was last cleaned; null if never recorded.
  final DateTime? lastCleaned;
}

class Photo {
  const Photo({required this.id, required this.bytes, required this.createdAt});

  final String id;
  final Uint8List bytes;
  final DateTime createdAt;
}

/// Writes are never awaited by the UI: while offline a Firestore write only
/// completes after the server acknowledged it, so awaiting would hang.
class CatalogRepository {
  CatalogRepository(this._db, this._householdId);

  final FirebaseFirestore _db;
  final String _householdId;

  DocumentReference<Map<String, dynamic>> get _household =>
      _db.collection('households').doc(_householdId);

  CollectionReference<Map<String, dynamic>> _col(CatalogKind kind) =>
      _household.collection(kind.path);

  CollectionReference<Map<String, dynamic>> get _photos =>
      _household.collection('photos');

  Stream<List<CatalogItem>> watchItems(CatalogKind kind) {
    return _col(kind).snapshots().map((snap) {
      final items =
          snap.docs.map((d) {
            final data = d.data();
            return CatalogItem(
              id: d.id,
              name: data['name'] as String? ?? '',
              description: data['description'] as String? ?? '',
              parentId: data['parentId'] as String?,
              single: data['single'] as bool? ?? false,
              lastCleaned: (data['lastCleaned'] as Timestamp?)?.toDate(),
            );
          }).toList()..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
      return items;
    });
  }

  String saveItem(
    CatalogKind kind, {
    String? id,
    required String name,
    required String description,
    String? parentId,
    bool single = false,
  }) {
    final doc = id == null ? _col(kind).doc() : _col(kind).doc(id);
    final data = <String, dynamic>{
      'name': name.trim(),
      'description': description.trim(),
      if (id == null) 'createdAt': FieldValue.serverTimestamp(),
      if (id == null && parentId != null) 'parentId': parentId,
      if (id == null && single) 'single': true,
    };
    unawaited(doc.set(data, SetOptions(merge: true)).catchError(_logError));
    return doc.id;
  }

  void setLastCleaned(
    CatalogItem hutch,
    DateTime date, {
    required String byUid,
    required String byName,
  }) {
    unawaited(
      _col(CatalogKind.hutches)
          .doc(hutch.id)
          .update({'lastCleaned': Timestamp.fromDate(date)})
          .catchError(_logError),
    );
    unawaited(
      _household
          .collection('cleanings')
          .doc()
          .set({
            'hutchId': hutch.id,
            'hutchName': hutch.name,
            'date': Timestamp.fromDate(date),
            'byUid': byUid,
            'byName': byName,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .catchError(_logError),
    );
  }

  Stream<List<CleaningEntry>> watchCleanings() => _household
      .collection('cleanings')
      .orderBy('createdAt', descending: true)
      .limit(300)
      .snapshots()
      .map(
        (snap) => [
          for (final d in snap.docs)
            if (d.data()['date'] != null)
              CleaningEntry(
                hutchId: d.data()['hutchId'] as String? ?? '',
                hutchName: d.data()['hutchName'] as String? ?? '',
                byName: d.data()['byName'] as String? ?? '',
                at: (d.data()['date'] as Timestamp).toDate(),
              ),
        ],
      );

  /// Turns the automatic single place into a normal place.
  void clearSingle(String id) {
    unawaited(
      _col(CatalogKind.places)
          .doc(id)
          .update({'single': false})
          .catchError(_logError),
    );
  }

  /// Removes an item with its photos and, for places, its hutches.
  Future<void> deleteItem(CatalogKind kind, String id) async {
    final batch = _db.batch();
    final ownerIds = <String>[id];
    if (kind == CatalogKind.places) {
      final hutches = await _col(CatalogKind.hutches)
          .where('parentId', isEqualTo: id)
          .get();
      for (final h in hutches.docs) {
        ownerIds.add(h.id);
        batch.delete(h.reference);
      }
    }
    final linkField = kind == CatalogKind.kinds ? 'kindId' : 'hutchId';
    for (final ownerId in ownerIds) {
      if (kind != CatalogKind.places || ownerId != id) {
        final links = await _household
            .collection('hutchKinds')
            .where(linkField, isEqualTo: ownerId)
            .get();
        for (final l in links.docs) {
          batch.delete(l.reference);
        }
      }
      final photos = await _photos.where('ownerId', isEqualTo: ownerId).get();
      for (final p in photos.docs) {
        batch.delete(p.reference);
      }
    }
    batch.delete(_col(kind).doc(id));
    unawaited(batch.commit().catchError(_logError));
  }

  Stream<List<Photo>> watchPhotos(String ownerId) {
    return _photos.where('ownerId', isEqualTo: ownerId).snapshots().map((snap) {
      final photos = snap.docs.map((d) {
        final data = d.data();
        return Photo(
          id: d.id,
          bytes: (data['data'] as Blob).bytes,
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return photos;
    });
  }

  void addPhoto(String ownerId, Uint8List bytes, String uid) {
    unawaited(
      _photos
          .add({
            'ownerId': ownerId,
            'data': Blob(bytes),
            'createdBy': uid,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .then((_) {})
          .catchError(_logError),
    );
  }

  void deletePhoto(String photoId) {
    unawaited(_photos.doc(photoId).delete().catchError(_logError));
  }

  void _logError(Object error) => debugPrint('Firestore write failed: $error');
}

/// One logged cleaning of a hutch, for the history.
class CleaningEntry {
  const CleaningEntry({
    required this.hutchId,
    required this.hutchName,
    required this.byName,
    required this.at,
  });

  final String hutchId;
  final String hutchName;
  final String byName;
  final DateTime at;
}

final cleaningsProvider = StreamProvider<List<CleaningEntry>>((ref) {
  final repo = ref.watch(catalogRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchCleanings();
});

final catalogRepositoryProvider = Provider<CatalogRepository?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return null;
  return CatalogRepository(ref.watch(firestoreProvider), householdId);
});

final itemsProvider = StreamProvider.family<List<CatalogItem>, CatalogKind>((
  ref,
  kind,
) {
  final repo = ref.watch(catalogRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchItems(kind);
});

final photosProvider = StreamProvider.family<List<Photo>, String>((
  ref,
  ownerId,
) {
  final repo = ref.watch(catalogRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watchPhotos(ownerId);
});

final canEditProvider = Provider<bool>(
  (ref) => ref.watch(membershipProvider).value?.isOwner ?? false,
);
