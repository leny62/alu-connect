import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.headline,
    this.bio,
    this.campus,
    this.skills = const [],
    this.interests = const [],
    this.savedOpportunityIds = const [],
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? photoUrl;
  final String? headline;
  final String? bio;
  final String? campus;
  final List<String> skills;
  final List<String> interests;
  final List<String> savedOpportunityIds;
  final DateTime? createdAt;

  bool get isStudent => role == UserRole.student;
  bool get isFounder => role == UserRole.founder;
  bool get isAdmin => role == UserRole.admin;

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      name: (data['name'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      role: enumFromName(
        UserRole.values,
        data['role'] as String?,
        UserRole.student,
      ),
      photoUrl: data['photoUrl'] as String?,
      headline: data['headline'] as String?,
      bio: data['bio'] as String?,
      campus: data['campus'] as String?,
      skills: List<String>.from(data['skills'] as List? ?? const []),
      interests: List<String>.from(data['interests'] as List? ?? const []),
      savedOpportunityIds: List<String>.from(
        data['savedOpportunityIds'] as List? ?? const [],
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role.name,
      'photoUrl': photoUrl,
      'headline': headline,
      'bio': bio,
      'campus': campus,
      'skills': skills,
      'interests': interests,
      'savedOpportunityIds': savedOpportunityIds,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  AppUser copyWith({
    String? name,
    String? photoUrl,
    String? headline,
    String? bio,
    String? campus,
    List<String>? skills,
    List<String>? interests,
    List<String>? savedOpportunityIds,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      headline: headline ?? this.headline,
      bio: bio ?? this.bio,
      campus: campus ?? this.campus,
      skills: skills ?? this.skills,
      interests: interests ?? this.interests,
      savedOpportunityIds: savedOpportunityIds ?? this.savedOpportunityIds,
      createdAt: createdAt,
    );
  }
}
