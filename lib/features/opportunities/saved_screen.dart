import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/data_providers.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_radii.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/opportunity_card.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final opportunitiesAsync = ref.watch(openOpportunitiesProvider);
    final savedIds = user?.savedOpportunityIds ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Opportunities')),
      body: opportunitiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (items) {
          final saved = items
              .where((opp) => savedIds.contains(opp.id))
              .toList();
          if (saved.isEmpty) {
            return const EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved opportunities',
              message:
                  'Tap the bookmark on any opportunity to keep it here for later.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              12,
              AppSpacing.page,
              28,
            ),
            itemCount: saved.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => OpportunityCard(opportunity: saved[i]),
          );
        },
      ),
    );
  }
}
