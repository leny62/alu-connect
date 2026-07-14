import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/repositories.dart';
import '../providers/session_providers.dart';
import '../theme/app_colors.dart';

class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final saved = user?.savedOpportunityIds.contains(opportunityId) ?? false;

    return GestureDetector(
      onTap: user == null
          ? null
          : () => ref
                .read(userRepositoryProvider)
                .toggleBookmark(user.uid, opportunityId, !saved),
      child: Icon(
        saved ? Icons.bookmark : Icons.bookmark_border_rounded,
        color: saved ? AppColors.primary : AppColors.textMuted,
        size: 22,
      ),
    );
  }
}
