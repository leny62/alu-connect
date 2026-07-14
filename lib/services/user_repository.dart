import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('users');

  Future<void> createUser(AppUser user) {
    return _col.doc(user.uid).set(user.toMap());
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  Stream<AppUser?> watchUser(String uid) {
    return _col.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.id, doc.data()!);
    });
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> data) {
    return _col.doc(uid).update(data);
  }

  Future<void> toggleBookmark(String uid, String opportunityId, bool save) {
    return _col.doc(uid).update({
      'savedOpportunityIds': save
          ? FieldValue.arrayUnion([opportunityId])
          : FieldValue.arrayRemove([opportunityId]),
    });
  }
}
