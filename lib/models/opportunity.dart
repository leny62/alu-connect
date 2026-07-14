import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

class Opportunity {
  const Opportunity({
    required this.id,
    required this.orgId,
    required this.orgName,
    required this.title,
    required this.category,
    required this.description,
    required this.commitment,
    required this.locationType,
    required this.status,
    required this.postedBy,
    this.orgLogoUrl,
    this.skillsRequired = const [],
    this.tags = const [],
    this.applicantCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String orgId;
  final String orgName;
  final String title;
  final OppCategory category;
  final String description;
  final String commitment;
  final LocationType locationType;
  final OpportunityStatus status;
  final String postedBy;
  final String? orgLogoUrl;
  final List<String> skillsRequired;
  final List<String> tags;
  final int applicantCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isOpen => status == OpportunityStatus.open;

  factory Opportunity.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Opportunity(
      id: doc.id,
      orgId: (data['orgId'] ?? '') as String,
      orgName: (data['orgName'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      category: enumFromName(
        OppCategory.values,
        data['category'] as String?,
        OppCategory.other,
      ),
      description: (data['description'] ?? '') as String,
      commitment: (data['commitment'] ?? '') as String,
      locationType: enumFromName(
        LocationType.values,
        data['locationType'] as String?,
        LocationType.onCampus,
      ),
      status: enumFromName(
        OpportunityStatus.values,
        data['status'] as String?,
        OpportunityStatus.open,
      ),
      postedBy: (data['postedBy'] ?? '') as String,
      orgLogoUrl: data['orgLogoUrl'] as String?,
      skillsRequired: List<String>.from(
        data['skillsRequired'] as List? ?? const [],
      ),
      tags: List<String>.from(data['tags'] as List? ?? const []),
      applicantCount: (data['applicantCount'] ?? 0) as int,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orgId': orgId,
      'orgName': orgName,
      'title': title,
      'category': category.name,
      'description': description,
      'commitment': commitment,
      'locationType': locationType.name,
      'status': status.name,
      'postedBy': postedBy,
      'orgLogoUrl': orgLogoUrl,
      'skillsRequired': skillsRequired,
      'tags': tags,
      'applicantCount': applicantCount,
      'searchIndex': _searchIndex(),
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  List<String> _searchIndex() {
    final source =
        '$title $orgName ${category.label} ${skillsRequired.join(' ')} ${tags.join(' ')}';
    return source
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.length > 1)
        .toSet()
        .toList();
  }

  Opportunity copyWith({
    String? title,
    OppCategory? category,
    String? description,
    String? commitment,
    LocationType? locationType,
    OpportunityStatus? status,
    String? orgLogoUrl,
    List<String>? skillsRequired,
    List<String>? tags,
    int? applicantCount,
  }) {
    return Opportunity(
      id: id,
      orgId: orgId,
      orgName: orgName,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      commitment: commitment ?? this.commitment,
      locationType: locationType ?? this.locationType,
      status: status ?? this.status,
      postedBy: postedBy,
      orgLogoUrl: orgLogoUrl ?? this.orgLogoUrl,
      skillsRequired: skillsRequired ?? this.skillsRequired,
      tags: tags ?? this.tags,
      applicantCount: applicantCount ?? this.applicantCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
