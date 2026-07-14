import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_user.dart';
import '../../models/enums.dart';
import '../../providers/data_providers.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radii.dart';
import '../auth/auth_controller.dart';
import 'widgets/profile_header.dart';
import 'widgets/stat_row.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 22),
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                ProfileHeader(user: user),
                const SizedBox(height: 24),
                if (user.isStudent) _StudentStats(uid: user.uid),
                if (user.isFounder) _FounderSummary(user: user),
                const SizedBox(height: 24),
                ..._menuFor(context, ref, user),
              ],
            ),
    );
  }

  List<Widget> _menuFor(BuildContext context, WidgetRef ref, AppUser user) {
    final items = <Widget>[
      _MenuTile(
        icon: Icons.person_outline,
        label: 'My Profile',
        onTap: () => context.push('/profile/edit'),
      ),
    ];

    if (user.isStudent) {
      items.addAll([
        _MenuTile(
          icon: Icons.bookmark_border_rounded,
          label: 'Saved Opportunities',
          onTap: () => context.push('/saved'),
        ),
      ]);
    }

    if (user.isFounder) {
      items.addAll([
        _MenuTile(
          icon: Icons.apartment_outlined,
          label: 'Manage startup',
          onTap: () => context.push('/org/edit'),
        ),
      ]);
    }

    items.addAll([
      _MenuTile(
        icon: Icons.notifications_none_rounded,
        label: 'Notifications',
        onTap: () {},
      ),
      _MenuTile(
        icon: Icons.help_outline_rounded,
        label: 'Help & Support',
        onTap: () {},
      ),
      _MenuTile(
        icon: Icons.logout_rounded,
        label: 'Logout',
        danger: true,
        onTap: () => _confirmLogout(context, ref),
      ),
    ]);

    return items;
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign back in anytime.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Log out',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }
}

class _StudentStats extends ConsumerWidget {
  const _StudentStats({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(myApplicationsProvider).value ?? const [];
    final shortlisted = applications
        .where(
          (a) =>
              a.status == ApplicationStatus.shortlisted ||
              a.status == ApplicationStatus.interview,
        )
        .length;
    final accepted = applications
        .where((a) => a.status == ApplicationStatus.accepted)
        .length;

    return StatRow(
      stats: [
        StatItem('${applications.length}', 'Applications'),
        StatItem('$shortlisted', 'Shortlisted'),
        StatItem('$accepted', 'Accepted'),
      ],
    );
  }
}

class _FounderSummary extends ConsumerWidget {
  const _FounderSummary({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(myOrganizationProvider).value;
    if (org == null) {
      return _CreateOrgCard(onTap: () => context.push('/org/edit'));
    }
    final opportunities =
        ref.watch(orgOpportunitiesProvider(org.id)).value ?? const [];
    final applicants =
        ref.watch(orgApplicationsProvider(org.id)).value ?? const [];

    return StatRow(
      stats: [
        StatItem('${opportunities.length}', 'Posts'),
        StatItem('${applicants.length}', 'Applicants'),
        StatItem(org.verificationStatus.label, 'Status'),
      ],
    );
  }
}

class _CreateOrgCard extends StatelessWidget {
  const _CreateOrgCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Row(
          children: [
            const Icon(Icons.add_business_outlined, color: AppColors.primary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Create your startup profile to start posting opportunities.',
                style: TextStyle(color: AppColors.primaryDark, fontSize: 13.5),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.red : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: danger ? AppColors.red : AppColors.textSecondary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            if (!danger)
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
