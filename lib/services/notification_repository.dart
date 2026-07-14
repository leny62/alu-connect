import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification.dart';

class NotificationRepository {
  NotificationRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('notifications');

  Future<void> create(AppNotification notification) {
    return _col.add(notification.toMap());
  }

  Stream<List<AppNotification>> watchForUser(String uid) {
    return _col.where('recipientUid', isEqualTo: uid).snapshots().map((snap) {
      final items = snap.docs.map(AppNotification.fromDoc).toList();
      items.sort((a, b) {
        if (a.createdAt == null && b.createdAt == null) return 0;
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;
        return b.createdAt!.compareTo(a.createdAt!);
      });
      return items;
    });
  }

  Future<void> markRead(String id) {
    return _col.doc(id).update({'read': true});
  }
}
