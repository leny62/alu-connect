import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_user.dart';
import '../../models/enums.dart';
import '../../providers/repositories.dart';

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() {
      return ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password);
    });
    state = result.whenData((_) {});
    return !result.hasError;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final authUser = await ref
          .read(authRepositoryProvider)
          .register(email: email, password: password);
      final profile = AppUser(
        uid: authUser.uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
      );
      await ref.read(userRepositoryProvider).createUser(profile);
    });
    state = result;
    return !result.hasError;
  }

  Future<void> signOut() {
    return ref.read(authRepositoryProvider).signOut();
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
