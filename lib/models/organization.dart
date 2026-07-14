import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

class Organization {
  const Organization({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.tagline,
    required this.description,
    required this.verificationStatus,
    this.logoUrl,
    this.website,
    this.aluAffiliation,
    this.verificationNote,
    this.createdAt,
  });

  final String id;
  final String ownerUid;
  final String name;
  final String tagline;
  final String description;
  final VerificationStatus verificationStatus;
  final String? logoUrl;
  final String? website;
  final String? aluAffiliation;
  final String? verificationNote;
  final DateTime? createdAt;

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  factory Organization.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Organization(
      id: doc.id,
      ownerUid: (data['ownerUid'] ?? '') as String,
      name: (data['name'] ?? '') as String,
      tagline: (data['tagline'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      verificationStatus: enumFromName(
        VerificationStatus.values,
        data['verificationStatus'] as String?,
        VerificationStatus.pending,
      ),
      logoUrl: data['logoUrl'] as String?,
      website: data['website'] as String?,
      aluAffiliation: data['aluAffiliation'] as String?,
      verificationNote: data['verificationNote'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'tagline': tagline,
      'description': description,
      'verificationStatus': verificationStatus.name,
      'logoUrl': logoUrl,
      'website': website,
      'aluAffiliation': aluAffiliation,
      'verificationNote': verificationNote,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  Organization copyWith({
    String? name,
    String? tagline,
    String? description,
    VerificationStatus? verificationStatus,
    String? logoUrl,
    String? website,
    String? aluAffiliation,
    String? verificationNote,
  }) {
    return Organization(
      id: id,
      ownerUid: ownerUid,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      logoUrl: logoUrl ?? this.logoUrl,
      website: website ?? this.website,
      aluAffiliation: aluAffiliation ?? this.aluAffiliation,
      verificationNote: verificationNote ?? this.verificationNote,
      createdAt: createdAt,
    );
  }
}
