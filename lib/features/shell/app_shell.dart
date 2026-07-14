import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_user.dart';
import '../../providers/session_providers.dart';
import '../../providers/ui_providers.dart';
import '../../theme/app_colors.dart';
import '../admin/admin_screen.dart';
import '../applications/applications_screen.dart';
import '../applications/org_applications_screen.dart';
import '../home/home_screen.dart';
import '../opportunities/explore_screen.dart';
import '../organizations/founder_dashboard_screen.dart';
import '../profile/profile_screen.dart';

class _Tab {
  const _Tab(this.icon, this.label, this.page);
  final IconData icon;
  final String label;
  final Widget page;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  List<_Tab> _tabsFor(AppUser user) {
    if (user.isFounder) {
      return const [
        _Tab(Icons.dashboard_outlined, 'Dashboard', FounderDashboardScreen()),
        _Tab(Icons.inbox_outlined, 'Applicants', OrgApplicationsScreen()),
        _Tab(Icons.person_outline, 'Profile', ProfileScreen()),
      ];
    }
    if (user.isAdmin) {
      return const [
        _Tab(Icons.verified_outlined, 'Verify', AdminScreen()),
        _Tab(Icons.person_outline, 'Profile', ProfileScreen()),
      ];
    }
    return const [
      _Tab(Icons.home_outlined, 'Home', HomeScreen()),
      _Tab(Icons.search, 'Explore', ExploreScreen()),
      _Tab(Icons.assignment_outlined, 'Applications', ApplicationsScreen()),
      _Tab(Icons.person_outline, 'Profile', ProfileScreen()),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(child: Text('Could not load your profile.\n$error')),
      ),
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final tabs = _tabsFor(user);
        final index = ref.watch(shellIndexProvider).clamp(0, tabs.length - 1);

        return Scaffold(
          body: IndexedStack(
            index: index,
            children: tabs.map((t) => t.page).toList(),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: BottomNavigationBar(
              currentIndex: index,
              onTap: (i) => ref.read(shellIndexProvider.notifier).select(i),
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.surface,
              elevation: 0,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textMuted,
              selectedLabelStyle: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 11.5),
              items: [
                for (final tab in tabs)
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Icon(tab.icon),
                    ),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
