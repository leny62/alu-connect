import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/opportunity.dart';
import '../../providers/data_providers.dart';
import '../../providers/session_providers.dart';
import '../../providers/ui_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radii.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/section_header.dart';
import 'widgets/category_row.dart';
import 'widgets/featured_card.dart';
import 'widgets/home_search_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final opportunities = ref.watch(openOpportunitiesProvider);
    final firstName = (user?.name ?? 'there').split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.refresh(openOpportunitiesProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              12,
              AppSpacing.page,
              32,
            ),
            children: [
              _Header(name: firstName, photoUrl: user?.photoUrl),
              const SizedBox(height: 20),
              HomeSearchBar(
                onTap: () => ref.read(shellIndexProvider.notifier).select(1),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Recommended',
                actionLabel: 'See all',
                onAction: () => ref.read(shellIndexProvider.notifier).select(1),
              ),
              const SizedBox(height: 14),
              opportunities.when(
                loading: () => const _FeaturedSkeleton(),
                error: (_, _) => const SizedBox.shrink(),
                data: (items) => items.isEmpty
                    ? const _NoFeatured()
                    : FeaturedCard(opportunity: items.first),
              ),
              const SizedBox(height: 26),
              const SectionHeader(title: 'Browse by category'),
              const SizedBox(height: 16),
              const CategoryRow(),
              const SizedBox(height: 26),
              const SectionHeader(title: 'Recent opportunities'),
              const SizedBox(height: 14),
              opportunities.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => _LoadError(message: '$error'),
                data: (items) => _RecentList(items: items.skip(1).toList()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  ImageProvider? _imageProvider() {
    if (photoUrl == null || photoUrl!.isEmpty) return null;
    if (photoUrl!.startsWith('http')) return NetworkImage(photoUrl!);
    return FileImage(File(photoUrl!));
  }

  @override
  Widget build(BuildContext context) {
    final image = _imageProvider();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $name  \u{1F44B}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Find meaningful ways to contribute.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
        _NotificationBell(),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => context.go('/home'),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primarySoft,
            backgroundImage: image,
            child: image == null
                ? Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationsCountProvider).value ?? 0;

    return GestureDetector(
      onTap: () {},
      child: Stack(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
              size: 22,
            ),
          ),
          if (unread > 0)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                height: 18,
                width: 18,
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  const _RecentList({required this.items});

  final List<Opportunity> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text(
          'No other opportunities yet. Check back soon.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return Column(
      children: [
        for (final opp in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OpportunityCard(opportunity: opp),
          ),
      ],
    );
  }
}

class _NoFeatured extends StatelessWidget {
  const _NoFeatured();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: const Text(
        'New opportunities will appear here as verified startups post them.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

class _FeaturedSkeleton extends StatelessWidget {
  const _FeaturedSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        'Could not load opportunities.\n$message',
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}
