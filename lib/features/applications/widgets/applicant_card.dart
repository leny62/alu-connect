import 'dart:io';

import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../models/application.dart';
import '../../../models/enums.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radii.dart';
import '../../../widgets/status_badge.dart';

class ApplicantCard extends StatelessWidget {
  const ApplicantCard({
    super.key,
    required this.application,
    required this.onChangeStatus,
    this.showRole = true,
  });

  final Application application;
  final VoidCallback onChangeStatus;
  final bool showRole;

  @override
  Widget build(BuildContext context) {
    final applied = application.createdAt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primarySoft,
                backgroundImage: _avatarImage(
                  application.studentPhotoUrl,
                ),
                child: _avatarImage(application.studentPhotoUrl) == null
                    ? Text(
                        application.studentName.isEmpty
                            ? '?'
                            : application.studentName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.studentName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      showRole
                          ? application.opportunityTitle
                          : (applied == null
                                ? 'Applied recently'
                                : 'Applied ${timeago.format(applied)}'),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: application.status.label,
                color: application.status.color,
                background: application.status.softColor,
              ),
            ],
          ),
          if (application.coverNote != null &&
              application.coverNote!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              application.coverNote!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onChangeStatus,
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: const Text('Update status'),
            ),
          ),
        ],
      ),
    );
  }
}

ImageProvider? _avatarImage(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('http')) return NetworkImage(url);
  return FileImage(File(url));
}

Future<ApplicationStatus?> showStatusSheet(
  BuildContext context,
  ApplicationStatus current,
) {
  return showModalBottomSheet<ApplicationStatus>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 14),
          const Text(
            'Set application status',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final status in ApplicationStatus.values)
            ListTile(
              leading: Container(
                height: 12,
                width: 12,
                decoration: BoxDecoration(
                  color: status.color,
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(status.label),
              trailing: status == current
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.pop(context, status),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
