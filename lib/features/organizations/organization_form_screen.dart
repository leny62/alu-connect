import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/enums.dart';
import '../../models/organization.dart';
import '../../providers/repositories.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_radii.dart';
import '../../widgets/org_avatar.dart';
import '../../widgets/primary_button.dart';
import '../auth/auth_widgets.dart';

class OrganizationFormScreen extends ConsumerStatefulWidget {
  const OrganizationFormScreen({super.key});

  @override
  ConsumerState<OrganizationFormScreen> createState() =>
      _OrganizationFormScreenState();
}

class _OrganizationFormScreenState
    extends ConsumerState<OrganizationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _tagline = TextEditingController();
  final _description = TextEditingController();
  final _website = TextEditingController();
  final _affiliation = TextEditingController();
  File? _pickedLogo;
  bool _saving = false;
  bool _loaded = false;

  @override
  void dispose() {
    _name.dispose();
    _tagline.dispose();
    _description.dispose();
    _website.dispose();
    _affiliation.dispose();
    super.dispose();
  }

  void _hydrate(Organization org) {
    if (_loaded) return;
    _name.text = org.name;
    _tagline.text = org.tagline;
    _description.text = org.description;
    _website.text = org.website ?? '';
    _affiliation.text = org.aluAffiliation ?? '';
    _loaded = true;
  }

  Future<void> _pickLogo() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _pickedLogo = File(picked.path));
  }

  Future<void> _save(Organization? existing) async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      final orgRepo = ref.read(organizationRepositoryProvider);
      final storage = ref.read(storageRepositoryProvider);

      if (existing == null) {
        final draft = Organization(
          id: '',
          ownerUid: user.uid,
          name: _name.text.trim(),
          tagline: _tagline.text.trim(),
          description: _description.text.trim(),
          website: _website.text.trim(),
          aluAffiliation: _affiliation.text.trim(),
          verificationStatus: VerificationStatus.pending,
        );
        final orgId = await orgRepo.createOrganization(draft);
        if (_pickedLogo != null) {
          final url = await storage.uploadOrgLogo(orgId, _pickedLogo!);
          await orgRepo.updateOrganization(orgId, {'logoUrl': url});
        }
      } else {
        final data = <String, dynamic>{
          'name': _name.text.trim(),
          'tagline': _tagline.text.trim(),
          'description': _description.text.trim(),
          'website': _website.text.trim(),
          'aluAffiliation': _affiliation.text.trim(),
        };
        if (_pickedLogo != null) {
          data['logoUrl'] = await storage.uploadOrgLogo(
            existing.id,
            _pickedLogo!,
          );
        }
        await orgRepo.updateOrganization(existing.id, data);
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Startup profile saved.')));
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

  @override
  Widget build(BuildContext context) {
    final org = ref.watch(myOrganizationProvider).value;
    if (org != null) _hydrate(org);

    return Scaffold(
      appBar: AppBar(
        title: Text(org == null ? 'Create startup' : 'Manage startup'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (org != null) _VerificationBanner(org: org),
                Center(
                  child: GestureDetector(
                    onTap: _pickLogo,
                    child: _pickedLogo != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            child: Image.file(
                              _pickedLogo!,
                              height: 72,
                              width: 72,
                              fit: BoxFit.cover,
                            ),
                          )
                        : OrgAvatar(
                            name: _name.text.isEmpty ? 'S' : _name.text,
                            logoUrl: org?.logoUrl,
                            size: 72,
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _pickLogo,
                    child: const Text('Upload logo'),
                  ),
                ),
                const SizedBox(height: 12),
                authFieldLabel('Startup name'),
                TextFormField(
                  controller: _name,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Enter a name'
                      : null,
                ),
                const SizedBox(height: 16),
                authFieldLabel('Tagline'),
                TextFormField(
                  controller: _tagline,
                  decoration: const InputDecoration(
                    hintText: 'One line about what you build',
                  ),
                ),
                const SizedBox(height: 16),
                authFieldLabel('About the startup'),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Add a short description'
                      : null,
                ),
                const SizedBox(height: 16),
                authFieldLabel('Website (optional)'),
                TextFormField(
                  controller: _website,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(hintText: 'https://'),
                ),
                const SizedBox(height: 16),
                authFieldLabel('ALU affiliation'),
                TextFormField(
                  controller: _affiliation,
                  decoration: const InputDecoration(
                    hintText:
                        'Founder cohort, program, or registration reference',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Needed so admins can verify you'
                      : null,
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: org == null
                      ? 'Submit for verification'
                      : 'Save changes',
                  isLoading: _saving,
                  onPressed: () => _save(org),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.org});

  final Organization org;

  @override
  Widget build(BuildContext context) {
    final status = org.verificationStatus;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: status.softColor,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: [
          Icon(
            status == VerificationStatus.verified
                ? Icons.verified
                : Icons.info_outline,
            color: status.color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _message(status),
              style: TextStyle(color: status.color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  String _message(VerificationStatus status) => switch (status) {
    VerificationStatus.pending =>
      'Your startup is pending admin verification. You can post once approved.',
    VerificationStatus.verified =>
      'Your startup is verified. You can post opportunities.',
    VerificationStatus.rejected =>
      'Verification was not approved. Update your details and resubmit.',
  };
}
