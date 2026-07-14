import 'dart:io';

import 'package:flutter/material.dart';

import '../../../models/app_user.dart';
import '../../../models/enums.dart';
import '../../../theme/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final AppUser user;

  ImageProvider? _imageProvider() {
    if (user.photoUrl == null || user.photoUrl!.isEmpty) return null;
    if (user.photoUrl!.startsWith('http')) return NetworkImage(user.photoUrl!);
    return FileImage(File(user.photoUrl!));
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = user.campus?.trim().isNotEmpty == true
        ? user.campus!
        : user.role.label;
    final image = _imageProvider();

    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.primarySoft,
          backgroundImage: image,
          child: image == null
              ? Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 14),
        Text(
          user.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }
}
