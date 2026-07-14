import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/application.dart';
import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../providers/repositories.dart';
import '../../providers/session_providers.dart';

class ApplyController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> apply(Opportunity opportunity, String? coverNote) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return false;

    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final applications = ref.read(applicationRepositoryProvider);
      final already = await applications.hasApplied(opportunity.id, user.uid);
      if (already) return;

      await applications.create(
        Application(
          id: '',
          opportunityId: opportunity.id,
          opportunityTitle: opportunity.title,
          orgId: opportunity.orgId,
          orgName: opportunity.orgName,
          orgLogoUrl: opportunity.orgLogoUrl,
          studentUid: user.uid,
          studentName: user.name,
          studentPhotoUrl: user.photoUrl,
          coverNote: coverNote,
          status: ApplicationStatus.applied,
        ),
      );
      await ref
          .read(opportunityRepositoryProvider)
          .incrementApplicants(opportunity.id, 1);
    });

    state = result;
    return !result.hasError;
  }
}

final applyControllerProvider = AsyncNotifierProvider<ApplyController, void>(
  ApplyController.new,
);
