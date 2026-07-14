import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

class Application {
  const Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.orgId,
    required this.orgName,
    required this.studentUid,
    required this.studentName,
    required this.status,
    this.orgLogoUrl,
    this.studentPhotoUrl,
    this.coverNote,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String orgId;
  final String orgName;
  final String studentUid;
  final String studentName;
  final ApplicationStatus status;
  final String? orgLogoUrl;
  final String? studentPhotoUrl;
  final String? coverNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Application.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Application(
      id: doc.id,
      opportunityId: (data['opportunityId'] ?? '') as String,
      opportunityTitle: (data['opportunityTitle'] ?? '') as String,
      orgId: (data['orgId'] ?? '') as String,
      orgName: (data['orgName'] ?? '') as String,
      studentUid: (data['studentUid'] ?? '') as String,
      studentName: (data['studentName'] ?? '') as String,
      status: enumFromName(
        ApplicationStatus.values,
        data['status'] as String?,
        ApplicationStatus.applied,
      ),
      orgLogoUrl: data['orgLogoUrl'] as String?,
      studentPhotoUrl: data['studentPhotoUrl'] as String?,
      coverNote: data['coverNote'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'orgId': orgId,
      'orgName': orgName,
      'studentUid': studentUid,
      'studentName': studentName,
      'status': status.name,
      'orgLogoUrl': orgLogoUrl,
      'studentPhotoUrl': studentPhotoUrl,
      'coverNote': coverNote,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
