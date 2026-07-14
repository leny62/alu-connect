import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/application.dart';
import '../models/enums.dart';
import '../models/opportunity.dart';
import '../models/organization.dart';
import 'repositories.dart';
import 'session_providers.dart';

final openOpportunitiesProvider = StreamProvider.autoDispose<List<Opportunity>>(
  (ref) {
    return ref.watch(opportunityRepositoryProvider).watchOpen();
  },
);

final opportunityByIdProvider = StreamProvider.autoDispose
    .family<Opportunity?, String>((ref, id) {
      return ref.watch(opportunityRepositoryProvider).watchOne(id);
    });

final searchResultsProvider = StreamProvider.autoDispose
    .family<List<Opportunity>, String>((ref, term) {
      return ref.watch(opportunityRepositoryProvider).search(term);
    });

final myApplicationsProvider = StreamProvider.autoDispose<List<Application>>((
  ref,
) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(applicationRepositoryProvider).watchByStudent(user.uid);
});

final applicationsForOpportunityProvider = StreamProvider.autoDispose
    .family<List<Application>, String>((ref, oppId) {
      return ref.watch(applicationRepositoryProvider).watchByOpportunity(oppId);
    });

final orgOpportunitiesProvider = StreamProvider.autoDispose
    .family<List<Opportunity>, String>((ref, orgId) {
      return ref.watch(opportunityRepositoryProvider).watchByOrg(orgId);
    });

final orgApplicationsProvider = StreamProvider.autoDispose
    .family<List<Application>, String>((ref, orgId) {
      return ref.watch(applicationRepositoryProvider).watchByOrg(orgId);
    });

final pendingOrganizationsProvider =
    StreamProvider.autoDispose<List<Organization>>((ref) {
      return ref
          .watch(organizationRepositoryProvider)
          .watchByStatus(VerificationStatus.pending);
    });

final unreadNotificationsCountProvider = StreamProvider.autoDispose<int>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(0);
  return ref
      .watch(notificationRepositoryProvider)
      .watchForUser(user.uid)
      .map((items) => items.where((n) => !n.read).length);
});
