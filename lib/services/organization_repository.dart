import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/enums.dart';
import '../models/organization.dart';

class OrganizationRepository {
  OrganizationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('organizations');

  Future<String> createOrganization(Organization org) async {
    final ref = _col.doc();
    await ref.set(org.toMap());
    return ref.id;
  }

  Stream<Organization?> watchByOwner(String ownerUid) {
    return _col.where('ownerUid', isEqualTo: ownerUid).snapshots().map((snap) {
      if (snap.docs.isEmpty) return null;
      return Organization.fromDoc(snap.docs.first);
    });
  }

  Stream<Organization?> watchOne(String orgId) {
    return _col.doc(orgId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Organization.fromDoc(doc);
    });
  }

  Stream<List<Organization>> watchByStatus(VerificationStatus status) {
    return _col
        .where('verificationStatus', isEqualTo: status.name)
        .snapshots()
        .map((snap) {
          final items = snap.docs.map(Organization.fromDoc).toList();
          items.sort((a, b) => _compareCreated(b.createdAt, a.createdAt));
          return items;
        });
  }

  Future<void> updateOrganization(String orgId, Map<String, dynamic> data) {
    return _col.doc(orgId).update(data);
  }

  Future<void> setVerification(
    String orgId,
    VerificationStatus status, {
    String? note,
  }) {
    return _col.doc(orgId).update({
      'verificationStatus': status.name,
      'verificationNote': note,
    });
  }

  int _compareCreated(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return -1;
    if (b == null) return 1;
    return a.compareTo(b);
  }
}
