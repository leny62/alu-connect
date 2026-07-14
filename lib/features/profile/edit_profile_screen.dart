import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/app_user.dart';
import '../../providers/repositories.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/primary_button.dart';
import '../auth/auth_widgets.dart';

ImageProvider? _imageProvider(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('http')) return NetworkImage(url);
  return FileImage(File(url));
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _campus = TextEditingController();
  final _headline = TextEditingController();
  final _bio = TextEditingController();
  final _skills = TextEditingController();
  bool _saving = false;
  bool _loaded = false;

  @override
  void dispose() {
    _name.dispose();
    _campus.dispose();
    _headline.dispose();
    _bio.dispose();
    _skills.dispose();
    super.dispose();
  }

  void _hydrate(AppUser user) {
    if (_loaded) return;
    _name.text = user.name;
    _campus.text = user.campus ?? '';
    _headline.text = user.headline ?? '';
    _bio.text = user.bio ?? '';
    _skills.text = user.skills.join(', ');
    _loaded = true;
  }

  Future<void> _save(AppUser user) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final skills = _skills.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    try {
      await ref.read(userRepositoryProvider).updateProfile(user.uid, {
        'name': _name.text.trim(),
        'campus': _campus.text.trim(),
        'headline': _headline.text.trim(),
        'bio': _bio.text.trim(),
        'skills': skills,
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile updated.')));
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAvatar(AppUser user) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _saving = true);
    try {
      final url = await ref
          .read(storageRepositoryProvider)
          .uploadUserAvatar(user.uid, File(picked.path));
      await ref.read(userRepositoryProvider).updateProfile(user.uid, {
        'photoUrl': url,
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload failed. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _hydrate(user);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () => _pickAvatar(user),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppColors.primarySoft,
                          backgroundImage: _imageProvider(user.photoUrl),
                          child: _imageProvider(user.photoUrl) == null
                              ? const Icon(
                                  Icons.person,
                                  color: AppColors.primary,
                                  size: 36,
                                )
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                authFieldLabel('Full name'),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Enter your name'
                      : null,
                ),
                const SizedBox(height: 16),
                authFieldLabel('Campus or location'),
                TextFormField(
                  controller: _campus,
                  decoration: const InputDecoration(hintText: 'Kigali, Rwanda'),
                ),
                const SizedBox(height: 16),
                authFieldLabel('Headline'),
                TextFormField(
                  controller: _headline,
                  decoration: const InputDecoration(
                    hintText: 'Aspiring product designer',
                  ),
                ),
                const SizedBox(height: 16),
                authFieldLabel('About you'),
                TextFormField(
                  controller: _bio,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'A few lines about your interests and goals.',
                  ),
                ),
                const SizedBox(height: 16),
                authFieldLabel('Skills (comma separated)'),
                TextFormField(
                  controller: _skills,
                  decoration: const InputDecoration(
                    hintText: 'Flutter, UX Research, Figma',
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Save changes',
                  isLoading: _saving,
                  onPressed: () => _save(user),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
