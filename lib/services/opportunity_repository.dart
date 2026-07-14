import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/enums.dart';
import '../models/opportunity.dart';

class OpportunityRepository {
  OpportunityRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('opportunities');

  Future<String> create(Opportunity opportunity) async {
    final ref = _col.doc();
    await ref.set(opportunity.toMap());
    return ref.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) {
    return _col.doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setStatus(String id, OpportunityStatus status) {
    return _col.doc(id).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String id) => _col.doc(id).delete();

  Future<void> incrementApplicants(String id, int delta) {
    return _col.doc(id).update({'applicantCount': FieldValue.increment(delta)});
  }

  Stream<Opportunity?> watchOne(String id) {
    return _col.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Opportunity.fromDoc(doc);
    });
  }

  Stream<List<Opportunity>> watchOpen() {
    return _col.snapshots().map((snap) {
      final items = snap.docs
          .map(Opportunity.fromDoc)
          .where((opp) => opp.isOpen)
          .toList();
      _sortNewestFirst(items);
      return items;
    });
  }

  Stream<List<Opportunity>> watchByCategory(OppCategory category) {
    return _col.where('category', isEqualTo: category.name).snapshots().map((
      snap,
    ) {
      final items = snap.docs
          .map(Opportunity.fromDoc)
          .where((opp) => opp.isOpen)
          .toList();
      _sortNewestFirst(items);
      return items;
    });
  }

  Stream<List<Opportunity>> watchByOrg(String orgId) {
    return _col.where('orgId', isEqualTo: orgId).snapshots().map((snap) {
      final items = snap.docs.map(Opportunity.fromDoc).toList();
      _sortNewestFirst(items);
      return items;
    });
  }

  Stream<List<Opportunity>> search(String term) {
    final token = term.trim().toLowerCase();
    if (token.isEmpty) return watchOpen();
    return _col.where('searchIndex', arrayContains: token).snapshots().map((
      snap,
    ) {
      final items = snap.docs
          .map(Opportunity.fromDoc)
          .where((opp) => opp.isOpen)
          .toList();
      _sortNewestFirst(items);
      return items;
    });
  }

  void _sortNewestFirst(List<Opportunity> items) {
    items.sort((a, b) {
      final left = a.createdAt;
      final right = b.createdAt;
      if (left == null && right == null) return 0;
      if (left == null) return 1;
      if (right == null) return -1;
      return right.compareTo(left);
    });
  }
}
