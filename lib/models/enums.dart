import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum UserRole { student, founder, admin }

enum VerificationStatus { pending, verified, rejected }

enum OpportunityStatus { open, closed }

enum ApplicationStatus {
  applied,
  underReview,
  interview,
  shortlisted,
  accepted,
  rejected,
}

enum LocationType { onCampus, remote, hybrid }

enum OppCategory {
  design,
  engineering,
  marketing,
  data,
  operations,
  research,
  content,
  community,
  other,
}

T enumFromName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.student => 'Student',
    UserRole.founder => 'Startup',
    UserRole.admin => 'Admin',
  };
}

extension VerificationStatusX on VerificationStatus {
  String get label => switch (this) {
    VerificationStatus.pending => 'Pending review',
    VerificationStatus.verified => 'Verified',
    VerificationStatus.rejected => 'Not approved',
  };

  Color get color => switch (this) {
    VerificationStatus.pending => AppColors.amber,
    VerificationStatus.verified => AppColors.green,
    VerificationStatus.rejected => AppColors.red,
  };

  Color get softColor => switch (this) {
    VerificationStatus.pending => AppColors.amberSoft,
    VerificationStatus.verified => AppColors.greenSoft,
    VerificationStatus.rejected => AppColors.redSoft,
  };
}

extension ApplicationStatusX on ApplicationStatus {
  String get label => switch (this) {
    ApplicationStatus.applied => 'Applied',
    ApplicationStatus.underReview => 'Under Review',
    ApplicationStatus.interview => 'Interview',
    ApplicationStatus.shortlisted => 'Shortlisted',
    ApplicationStatus.accepted => 'Accepted',
    ApplicationStatus.rejected => 'Closed',
  };

  Color get color => switch (this) {
    ApplicationStatus.applied => AppColors.primary,
    ApplicationStatus.underReview => AppColors.amber,
    ApplicationStatus.interview => AppColors.blue,
    ApplicationStatus.shortlisted => AppColors.green,
    ApplicationStatus.accepted => AppColors.green,
    ApplicationStatus.rejected => AppColors.grey,
  };

  Color get softColor => switch (this) {
    ApplicationStatus.applied => AppColors.primarySoft,
    ApplicationStatus.underReview => AppColors.amberSoft,
    ApplicationStatus.interview => AppColors.blueSoft,
    ApplicationStatus.shortlisted => AppColors.greenSoft,
    ApplicationStatus.accepted => AppColors.greenSoft,
    ApplicationStatus.rejected => AppColors.greySoft,
  };
}

extension LocationTypeX on LocationType {
  String get label => switch (this) {
    LocationType.onCampus => 'On-campus',
    LocationType.remote => 'Remote',
    LocationType.hybrid => 'Hybrid',
  };
}

extension OppCategoryX on OppCategory {
  String get label => switch (this) {
    OppCategory.design => 'Design',
    OppCategory.engineering => 'Engineering',
    OppCategory.marketing => 'Marketing',
    OppCategory.data => 'Data',
    OppCategory.operations => 'Operations',
    OppCategory.research => 'Research',
    OppCategory.content => 'Content',
    OppCategory.community => 'Community',
    OppCategory.other => 'Other',
  };

  IconData get icon => switch (this) {
    OppCategory.design => Icons.design_services_outlined,
    OppCategory.engineering => Icons.code_rounded,
    OppCategory.marketing => Icons.campaign_outlined,
    OppCategory.data => Icons.insights_outlined,
    OppCategory.operations => Icons.settings_suggest_outlined,
    OppCategory.research => Icons.science_outlined,
    OppCategory.content => Icons.edit_note_outlined,
    OppCategory.community => Icons.groups_outlined,
    OppCategory.other => Icons.auto_awesome_outlined,
  };
}
