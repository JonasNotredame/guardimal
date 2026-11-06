import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_repository.dart';

enum Role { owner, sitter }

class Membership {
  const Membership({
    required this.householdId,
    required this.role,
    this.validFrom,
    this.validUntil,
  });

  final String householdId;
  final Role role;
  final DateTime? validFrom;
  final DateTime? validUntil;

  bool get isOwner => role == Role.owner;
}

class Household {
  const Household({
    required this.id,
    required this.name,
    required this.adminUid,
  });

  final String id;
  final String name;
  final String adminUid;
}

class InviteNotFound implements Exception {}

const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String generateInviteCode(int Function(int max) nextInt, {int length = 6}) {
  return List.generate(length, (_) => _codeAlphabet[nextInt(_codeAlphabet.length)])
      .join();
}

class HouseholdRepository {
  HouseholdRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  DocumentReference<Map<String, dynamic>> _member(String householdId, String uid) =>
      _db.collection('households').doc(householdId).collection('members').doc(uid);

  Stream<String?> watchHouseholdId(String uid) => _user(uid)
      .snapshots()
      .map((s) => s.data()?['householdId'] as String?);

  /// All households the user belongs to. Older accounts only have the active one.
  Stream<List<String>> watchHouseholdIds(String uid) => _user(uid).snapshots().map((s) {
        final data = s.data();
        return {
          ...List<String>.from(data?['householdIds'] as List? ?? const []),
          if (data?['householdId'] != null) data!['householdId'] as String,
        }.toList();
      });

  Future<void> setActiveHousehold(String uid, String householdId) =>
      _user(uid).set({'householdId': householdId}, SetOptions(merge: true));

  /// Leaves a household and falls back to another one, if any.
  Future<void> leaveHousehold({
    required String uid,
    required String householdId,
    required String? fallbackId,
  }) {
    final batch = _db.batch()
      ..delete(_member(householdId, uid))
      ..set(
        _user(uid),
        {
          'householdIds': FieldValue.arrayRemove([householdId]),
          'householdId': fallbackId,
        },
        SetOptions(merge: true),
      );
    return batch.commit();
  }

  Stream<Membership?> watchMembership(String householdId, String uid) {
    return _member(householdId, uid).snapshots().map((s) {
      final data = s.data();
      if (data == null) return null;
      return Membership(
        householdId: householdId,
        role: data['role'] == 'owner' ? Role.owner : Role.sitter,
        validFrom: (data['validFrom'] as Timestamp?)?.toDate(),
        validUntil: (data['validUntil'] as Timestamp?)?.toDate(),
      );
    });
  }

  Stream<Household?> watchHousehold(String householdId) {
    return _db.collection('households').doc(householdId).snapshots().map((s) {
      final data = s.data();
      if (data == null) return null;
      return Household(
        id: s.id,
        name: data['name'] as String,
        adminUid: data['adminUid'] as String,
      );
    });
  }

  Stream<String?> watchOwnerInviteCode(String householdId) => _db
      .collection('households')
      .doc(householdId)
      .collection('ownerOnly')
      .doc('invite')
      .snapshots()
      .map((s) => s.data()?['code'] as String?);

  Future<void> createHousehold({
    required User user,
    required String householdName,
    required String ownerCode,
  }) {
    final household = _db.collection('households').doc();
    final batch = _db.batch()
      ..set(household, {
        'name': householdName.trim(),
        'adminUid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(_member(household.id, user.uid), _memberData(user, 'owner', null, null, null))
      ..set(household.collection('ownerOnly').doc('invite'), {'code': ownerCode})
      ..set(_db.collection('invites').doc(ownerCode), {
        'householdId': household.id,
        'role': 'owner',
        'validFrom': null,
        'validUntil': null,
        'createdBy': user.uid,
      })
      ..set(
        _user(user.uid),
        {
          'householdId': household.id,
          'householdIds': FieldValue.arrayUnion([household.id]),
        },
        SetOptions(merge: true),
      );
    return batch.commit();
  }

  Future<void> joinWithCode({required User user, required String code}) async {
    final normalized = code.trim().toUpperCase();
    final invite = await _db.collection('invites').doc(normalized).get();
    final data = invite.data();
    if (data == null) throw InviteNotFound();
    final householdId = data['householdId'] as String;
    final existing = await _member(householdId, user.uid)
        .get()
        .then<bool>((s) => s.exists)
        .catchError((Object _) => false);
    if (existing) {
      await _user(user.uid).set({
        'householdId': householdId,
        'householdIds': FieldValue.arrayUnion([householdId]),
      }, SetOptions(merge: true));
      return;
    }
    final batch = _db.batch()
      ..set(
        _member(householdId, user.uid),
        _memberData(
          user,
          data['role'] as String,
          normalized,
          data['validFrom'] as Timestamp?,
          data['validUntil'] as Timestamp?,
        ),
      )
      ..set(
        _user(user.uid),
        {
          'householdId': householdId,
          'householdIds': FieldValue.arrayUnion([householdId]),
        },
        SetOptions(merge: true),
      );
    await batch.commit();
  }

  Future<void> createSitterInvite({
    required String householdId,
    required String createdBy,
    required String code,
    required DateTime from,
    required DateTime until,
  }) {
    return _db.collection('invites').doc(code).set({
      'householdId': householdId,
      'role': 'sitter',
      'validFrom': Timestamp.fromDate(from),
      'validUntil': Timestamp.fromDate(until),
      'createdBy': createdBy,
    });
  }

  Map<String, dynamic> _memberData(
    User user,
    String role,
    String? inviteCode,
    Timestamp? from,
    Timestamp? until,
  ) {
    return {
      'role': role,
      'displayName': user.displayName ?? user.email ?? '',
      'email': user.email ?? '',
      'inviteCode': inviteCode,
      'validFrom': from,
      'validUntil': until,
    };
  }
}

final householdRepositoryProvider =
    Provider((ref) => HouseholdRepository(ref.watch(firestoreProvider)));

final householdIdProvider = StreamProvider<String?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(householdRepositoryProvider).watchHouseholdId(user.uid);
});

final membershipProvider = StreamProvider<Membership?>((ref) {
  final user = ref.watch(authStateProvider).value;
  final householdId = ref.watch(householdIdProvider).value;
  if (user == null || householdId == null) return Stream.value(null);
  return ref.watch(householdRepositoryProvider).watchMembership(householdId, user.uid);
});

final householdProvider = StreamProvider<Household?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return Stream.value(null);
  return ref.watch(householdRepositoryProvider).watchHousehold(householdId);
});

final ownerInviteCodeProvider = StreamProvider<String?>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return Stream.value(null);
  return ref.watch(householdRepositoryProvider).watchOwnerInviteCode(householdId);
});

final householdIdsProvider = StreamProvider<List<String>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(householdRepositoryProvider).watchHouseholdIds(user.uid);
});

final householdByIdProvider = StreamProvider.family<Household?, String>(
    (ref, id) => ref.watch(householdRepositoryProvider).watchHousehold(id));

final membershipByIdProvider = StreamProvider.family<Membership?, String>((ref, id) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(householdRepositoryProvider).watchMembership(id, user.uid);
});
