import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/application.dart';
import '../models/enums.dart';

class ApplicationRepository {
  ApplicationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('applications');

  Future<void> create(Application application) {
    return _col.add(application.toMap());
  }

  Future<bool> hasApplied(String opportunityId, String studentUid) async {
    final snap = await _col
        .where('opportunityId', isEqualTo: opportunityId)
        .where('studentUid', isEqualTo: studentUid)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<void> setStatus(String applicationId, ApplicationStatus status) {
    return _col.doc(applicationId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Application>> watchByStudent(String studentUid) {
    return _col
        .where('studentUid', isEqualTo: studentUid)
        .snapshots()
        .map(_toSortedList);
  }

  Stream<List<Application>> watchByOpportunity(String opportunityId) {
    return _col
        .where('opportunityId', isEqualTo: opportunityId)
        .snapshots()
        .map(_toSortedList);
  }

  Stream<List<Application>> watchByOrg(String orgId) {
    return _col.where('orgId', isEqualTo: orgId).snapshots().map(_toSortedList);
  }

  List<Application> _toSortedList(QuerySnapshot<Map<String, dynamic>> snap) {
    final items = snap.docs.map(Application.fromDoc).toList();
    items.sort((a, b) {
      final left = a.createdAt;
      final right = b.createdAt;
      if (left == null && right == null) return 0;
      if (left == null) return 1;
      if (right == null) return -1;
      return right.compareTo(left);
    });
    return items;
  }
}
