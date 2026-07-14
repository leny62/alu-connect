import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../models/organization.dart';
import '../../providers/data_providers.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radii.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/org_avatar.dart';
import '../../widgets/status_badge.dart';

class FounderDashboardScreen extends ConsumerWidget {
  const FounderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgAsync = ref.watch(myOrganizationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      floatingActionButton: orgAsync.value?.isVerified == true
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/post'),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Post', style: TextStyle(color: Colors.white)),
            )
          : null,
      body: orgAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (org) {
          if (org == null) {
            return EmptyState(
              icon: Icons.add_business_outlined,
              title: 'Create your startup',
              message:
                  'Set up a verified startup profile to post opportunities and reach ALU students.',
              action: FilledButton(
                onPressed: () => context.push('/org/edit'),
                child: const Text('Get started'),
              ),
            );
          }
          return _DashboardBody(org: org);
        },
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.org});

  final Organization org;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opportunitiesAsync = ref.watch(orgOpportunitiesProvider(org.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
      children: [
        Row(
          children: [
            OrgAvatar(name: org.name, logoUrl: org.logoUrl, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    org.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge(
                    label: org.verificationStatus.label,
                    color: org.verificationStatus.color,
                    background: org.verificationStatus.softColor,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/org/edit'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (!org.isVerified) _PendingNotice(status: org.verificationStatus),
        const Text(
          'Your opportunities',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        opportunitiesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Error: $error'),
          data: (items) {
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No opportunities yet. Tap Post to create your first one.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            return Column(
              children: [
                for (final opp in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FounderOpportunityTile(opportunity: opp),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FounderOpportunityTile extends StatelessWidget {
  const _FounderOpportunityTile({required this.opportunity});

  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/applicants/${opportunity.id}'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    opportunity.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${opportunity.applicantCount} applicant(s)  ·  ${opportunity.isOpen ? 'Open' : 'Closed'}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _PendingNotice extends StatelessWidget {
  const _PendingNotice({required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: status.softColor,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: status.color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              status == VerificationStatus.rejected
                  ? 'Verification was not approved. Update your details and resubmit.'
                  : 'Posting unlocks once an admin verifies your startup.',
              style: TextStyle(color: status.color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
