import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.recipientUid,
    required this.title,
    required this.body,
    this.applicationId,
    this.opportunityId,
    this.read = false,
    this.createdAt,
  });

  final String id;
  final String recipientUid;
  final String title;
  final String body;
  final String? applicationId;
  final String? opportunityId;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return AppNotification(
      id: doc.id,
      recipientUid: (data['recipientUid'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      body: (data['body'] ?? '') as String,
      applicationId: data['applicationId'] as String?,
      opportunityId: data['opportunityId'] as String?,
      read: (data['read'] ?? false) as bool,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'recipientUid': recipientUid,
      'title': title,
      'body': body,
      'applicationId': applicationId,
      'opportunityId': opportunityId,
      'read': read,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
}
