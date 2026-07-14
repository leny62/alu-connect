import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../models/opportunity.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import 'bookmark_button.dart';
import 'org_avatar.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    this.showBookmark = true,
  });

  final Opportunity opportunity;
  final bool showBookmark;

  @override
  Widget build(BuildContext context) {
    final shortCommitment = opportunity.commitment.split(' (').first;
    return GestureDetector(
      onTap: () => context.push('/opportunity/${opportunity.id}'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OrgAvatar(
              name: opportunity.orgName,
              logoUrl: opportunity.orgLogoUrl,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    opportunity.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    opportunity.orgName,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$shortCommitment  ·  ${opportunity.locationType.label}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (showBookmark) BookmarkButton(opportunityId: opportunity.id),
          ],
        ),
      ),
    );
  }
}
