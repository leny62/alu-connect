import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../providers/data_providers.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radii.dart';
import '../../widgets/app_pill.dart';
import '../../widgets/org_avatar.dart';
import '../../widgets/primary_button.dart';
import '../applications/apply_controller.dart';
import 'widgets/apply_sheet.dart';

class OpportunityDetailScreen extends ConsumerWidget {
  const OpportunityDetailScreen({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opportunityAsync = ref.watch(opportunityByIdProvider(opportunityId));
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Opportunity Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: opportunityAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (opportunity) {
          if (opportunity == null) {
            return const Center(
              child: Text('This opportunity is no longer available.'),
            );
          }
          final isOwner = user != null && opportunity.postedBy == user.uid;
          return _DetailBody(opportunity: opportunity, isOwner: isOwner);
        },
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.opportunity, required this.isOwner});

  final Opportunity opportunity;
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final myApplications = ref.watch(myApplicationsProvider).value ?? const [];
    final alreadyApplied = myApplications.any(
      (a) => a.opportunityId == opportunity.id,
    );
    final applyState = ref.watch(applyControllerProvider);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  OrgAvatar(
                    name: opportunity.orgName,
                    logoUrl: opportunity.orgLogoUrl,
                    size: 54,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          opportunity.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          opportunity.orgName,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppPill(label: opportunity.category.label),
                  for (final skill in opportunity.skillsRequired.take(3))
                    AppPill(label: skill),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),
              _InfoRow(
                icon: Icons.schedule_rounded,
                text: opportunity.commitment,
              ),
              const SizedBox(height: 14),
              _InfoRow(
                icon: Icons.place_outlined,
                text: opportunity.locationType.label,
              ),
              const SizedBox(height: 14),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                text: opportunity.createdAt == null
                    ? 'Recently posted'
                    : 'Posted ${timeago.format(opportunity.createdAt!)}',
              ),
              const SizedBox(height: 24),
              const _SectionTitle('About'),
              const SizedBox(height: 8),
              Text(
                opportunity.description,
                style: const TextStyle(
                  height: 1.55,
                  fontSize: 14.5,
                  color: AppColors.textSecondary,
                ),
              ),
              if (opportunity.skillsRequired.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _SectionTitle('Skills required'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final skill in opportunity.skillsRequired)
                      AppPill(label: skill),
                  ],
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
        _BottomBar(
          opportunity: opportunity,
          isOwner: isOwner,
          isStudent: user?.isStudent ?? false,
          alreadyApplied: alreadyApplied,
          isApplying: applyState.isLoading,
        ),
      ],
    );
  }
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({
    required this.opportunity,
    required this.isOwner,
    required this.isStudent,
    required this.alreadyApplied,
    required this.isApplying,
  });

  final Opportunity opportunity;
  final bool isOwner;
  final bool isStudent;
  final bool alreadyApplied;
  final bool isApplying;

  Future<void> _apply(BuildContext context, WidgetRef ref) async {
    final coverNote = await showApplySheet(context, opportunity);
    if (coverNote == null) return;
    final ok = await ref
        .read(applyControllerProvider.notifier)
        .apply(opportunity, coverNote.isEmpty ? null : coverNote);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Application submitted.' : 'Could not submit. Try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(top: false, child: _buildAction(context, ref)),
    );
  }

  Widget _buildAction(BuildContext context, WidgetRef ref) {
    if (isOwner) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => context.push('/post?id=${opportunity.id}'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
              child: const Text('Edit'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: 'Applicants (${opportunity.applicantCount})',
              onPressed: () => context.push('/applicants/${opportunity.id}'),
            ),
          ),
        ],
      );
    }
    if (!isStudent) {
      return const SizedBox.shrink();
    }
    if (alreadyApplied) {
      return OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
        child: const Text('Application submitted'),
      );
    }
    return PrimaryButton(
      label: 'Apply Now',
      isLoading: isApplying,
      onPressed: () => _apply(context, ref),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }
}
