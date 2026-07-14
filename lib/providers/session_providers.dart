import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/organization.dart';
import 'firebase_providers.dart';
import 'repositories.dart';

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final firebaseUser = ref.watch(authStateProvider).value;
  if (firebaseUser == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(firebaseUser.uid);
});

final myOrganizationProvider = StreamProvider<Organization?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null || !user.isFounder) return Stream.value(null);
  return ref.watch(organizationRepositoryProvider).watchByOwner(user.uid);
});
