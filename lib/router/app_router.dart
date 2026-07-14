import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/applications/applicants_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/admin/admin_screen.dart';
import '../features/opportunities/opportunity_detail_screen.dart';
import '../features/opportunities/opportunity_form_screen.dart';
import '../features/opportunities/saved_screen.dart';
import '../features/organizations/organization_form_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/shell/app_shell.dart';
import '../providers/repositories.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: GoRouterRefreshStream(authRepository.authStateChanges()),
    redirect: (context, state) {
      final loggedIn = authRepository.currentUser != null;
      final onAuthFlow = const {
        '/welcome',
        '/login',
        '/signup',
      }.contains(state.matchedLocation);

      if (!loggedIn) return onAuthFlow ? null : '/welcome';
      if (onAuthFlow) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignupScreen()),
      GoRoute(path: '/home', builder: (_, _) => const AppShell()),
      GoRoute(
        path: '/opportunity/:id',
        builder: (_, state) =>
            OpportunityDetailScreen(opportunityId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/post',
        builder: (_, state) => OpportunityFormScreen(
          opportunityId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        path: '/org/edit',
        builder: (_, _) => const OrganizationFormScreen(),
      ),
      GoRoute(
        path: '/applicants/:oppId',
        builder: (_, state) =>
            ApplicantsScreen(opportunityId: state.pathParameters['oppId']!),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(path: '/saved', builder: (_, _) => const SavedScreen()),
      GoRoute(path: '/admin', builder: (_, _) => const AdminScreen()),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
