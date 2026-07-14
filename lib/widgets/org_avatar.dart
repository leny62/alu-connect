import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';

class OrgAvatar extends StatelessWidget {
  const OrgAvatar({
    super.key,
    required this.name,
    this.logoUrl,
    this.size = 48,
  });

  final String name;
  final String? logoUrl;
  final double size;

  bool get _isNetwork => logoUrl != null && logoUrl!.startsWith('http');

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.md);
    if (logoUrl != null && logoUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: _isNetwork
            ? CachedNetworkImage(
                imageUrl: logoUrl!,
                height: size,
                width: size,
                fit: BoxFit.cover,
                placeholder: (_, _) => _fallback(),
                errorWidget: (_, _, _) => _fallback(),
              )
            : Image.file(
                File(logoUrl!),
                height: size,
                width: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _fallback(),
              ),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
