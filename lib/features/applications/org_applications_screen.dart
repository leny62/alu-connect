import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/application.dart';
import '../../models/enums.dart';
import '../../models/notification.dart';
import '../../providers/data_providers.dart';
import '../../providers/repositories.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_radii.dart';
import '../../widgets/empty_state.dart';
import 'widgets/applicant_card.dart';

class OrgApplicationsScreen extends ConsumerWidget {
  const OrgApplicationsScreen({super.key});

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref,
    Application application,
  ) async {
    final next = await showStatusSheet(context, application.status);
    if (next == null || next == application.status) return;
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(application.id, next);

    await ref
        .read(notificationRepositoryProvider)
        .create(
          AppNotification(
            id: '',
            recipientUid: application.studentUid,
            title: 'Application updated',
            body:
                'Your application for ${application.opportunityTitle} is now ${next.label}.',
            applicationId: application.id,
            opportunityId: application.opportunityId,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(myOrganizationProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: org == null
          ? const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No startup yet',
              message:
                  'Create your startup profile to start receiving applicants.',
            )
          : _OrgApplicantsList(orgId: org.id, onChange: _updateStatus),
    );
  }
}

class _OrgApplicantsList extends ConsumerWidget {
  const _OrgApplicantsList({required this.orgId, required this.onChange});

  final String orgId;
  final Future<void> Function(BuildContext, WidgetRef, Application) onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicantsAsync = ref.watch(orgApplicationsProvider(orgId));

    return applicantsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.inbox_outlined,
            title: 'No applicants yet',
            message:
                'Applications across all your opportunities will show up here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            14,
            AppSpacing.page,
            28,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => ApplicantCard(
            application: items[i],
            onChangeStatus: () => onChange(context, ref, items[i]),
          ),
        );
      },
    );
  }
}
