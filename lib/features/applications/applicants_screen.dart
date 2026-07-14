import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/application.dart';
import '../../models/enums.dart';
import '../../models/notification.dart';
import '../../providers/data_providers.dart';
import '../../providers/repositories.dart';
import '../../theme/app_radii.dart';
import '../../widgets/empty_state.dart';
import 'widgets/applicant_card.dart';

class ApplicantsScreen extends ConsumerWidget {
  const ApplicantsScreen({super.key, required this.opportunityId});

  final String opportunityId;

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
    final applicantsAsync = ref.watch(
      applicationsForOpportunityProvider(opportunityId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: applicantsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No applicants yet',
              message:
                  'When students apply, they will appear here for you to review.',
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
              showRole: false,
              onChangeStatus: () => _updateStatus(context, ref, items[i]),
            ),
          );
        },
      ),
    );
  }
}
