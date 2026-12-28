import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/access_grant.dart';
import '../models/user_profile.dart';
import 'user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final snapshot =
        await _firestore.collection('users').doc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) return null;
    return UserProfile.fromFirestore(uid, snapshot.data()!);
  }

  @override
  Future<void> createProfile(UserProfile profile) async {
    await _firestore
        .collection('users')
        .doc(profile.uid)
        .set(profile.toFirestore());
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _firestore
        .collection('users')
        .doc(profile.uid)
        .set(profile.toFirestore(), SetOptions(merge: true));
  }

  @override
  Future<List<UserProfile>> loadProfiles() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs
        .map((doc) => UserProfile.fromFirestore(doc.id, doc.data()))
        .toList();
  }
}

class FirestoreAccessGrantRepository implements AccessGrantRepository {
  FirestoreAccessGrantRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<AccessGrant?> loadAccessGrant(String uid) async {
    final snapshot =
        await _firestore.collection('accessGrants').doc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) return null;
    return AccessGrant.fromFirestore(snapshot.data()!);
  }
}
