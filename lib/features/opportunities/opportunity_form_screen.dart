import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../providers/data_providers.dart';
import '../../providers/repositories.dart';
import '../../providers/session_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radii.dart';
import '../../widgets/primary_button.dart';
import '../auth/auth_widgets.dart';

class OpportunityFormScreen extends ConsumerStatefulWidget {
  const OpportunityFormScreen({super.key, this.opportunityId});

  final String? opportunityId;

  @override
  ConsumerState<OpportunityFormScreen> createState() =>
      _OpportunityFormScreenState();
}

class _OpportunityFormScreenState extends ConsumerState<OpportunityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _commitment = TextEditingController();
  final _description = TextEditingController();
  final _skills = TextEditingController();
  OppCategory _category = OppCategory.engineering;
  LocationType _location = LocationType.onCampus;
  bool _saving = false;
  bool _loaded = false;

  bool get _isEdit => widget.opportunityId != null;

  @override
  void dispose() {
    _title.dispose();
    _commitment.dispose();
    _description.dispose();
    _skills.dispose();
    super.dispose();
  }

  void _hydrate(Opportunity opp) {
    if (_loaded) return;
    _title.text = opp.title;
    _commitment.text = opp.commitment;
    _description.text = opp.description;
    _skills.text = opp.skillsRequired.join(', ');
    _category = opp.category;
    _location = opp.locationType;
    _loaded = true;
  }

  List<String> get _parsedSkills => _skills.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Future<void> _save(Opportunity? existing) async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider).value;
    final org = ref.read(myOrganizationProvider).value;
    if (user == null || org == null) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(opportunityRepositoryProvider);
      if (existing == null) {
        await repo.create(
          Opportunity(
            id: '',
            orgId: org.id,
            orgName: org.name,
            orgLogoUrl: org.logoUrl,
            title: _title.text.trim(),
            category: _category,
            description: _description.text.trim(),
            commitment: _commitment.text.trim(),
            locationType: _location,
            status: OpportunityStatus.open,
            postedBy: user.uid,
            skillsRequired: _parsedSkills,
            tags: _parsedSkills,
          ),
        );
      } else {
        await repo.update(existing.id, {
          'title': _title.text.trim(),
          'category': _category.name,
          'description': _description.text.trim(),
          'commitment': _commitment.text.trim(),
          'locationType': _location.name,
          'skillsRequired': _parsedSkills,
          'tags': _parsedSkills,
          'searchIndex': _buildSearchIndex(org.name),
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit ? 'Opportunity updated.' : 'Opportunity posted.',
            ),
          ),
        );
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

  List<String> _buildSearchIndex(String orgName) {
    final source =
        '${_title.text} $orgName ${_category.label} ${_parsedSkills.join(' ')}';
    return source
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.length > 1)
        .toSet()
        .toList();
  }

  Future<void> _confirmDelete(Opportunity opp) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete opportunity?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(opportunityRepositoryProvider).delete(opp.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    Opportunity? existing;
    if (_isEdit) {
      existing = ref
          .watch(opportunityByIdProvider(widget.opportunityId!))
          .value;
      if (existing == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      _hydrate(existing);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit opportunity' : 'New opportunity'),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.red),
              onPressed: () => _confirmDelete(existing!),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                authFieldLabel('Role title'),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                    hintText: 'Flutter Developer',
                  ),
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Enter a title'
                      : null,
                ),
                const SizedBox(height: 16),
                authFieldLabel('Category'),
                DropdownButtonFormField<OppCategory>(
                  initialValue: _category,
                  items: [
                    for (final c in OppCategory.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
                const SizedBox(height: 16),
                authFieldLabel('Time commitment'),
                TextFormField(
                  controller: _commitment,
                  decoration: const InputDecoration(
                    hintText: 'Part-time (8-10 hrs/week)',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Add a commitment'
                      : null,
                ),
                const SizedBox(height: 16),
                authFieldLabel('Location'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final type in LocationType.values)
                      ChoiceChip(
                        label: Text(type.label),
                        selected: _location == type,
                        onSelected: (_) => setState(() => _location = type),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _location == type
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                authFieldLabel('Description'),
                TextFormField(
                  controller: _description,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'What will the student work on and learn?',
                  ),
                  validator: (v) => (v == null || v.trim().length < 20)
                      ? 'Add a longer description'
                      : null,
                ),
                const SizedBox(height: 16),
                authFieldLabel('Skills required (comma separated)'),
                TextFormField(
                  controller: _skills,
                  decoration: const InputDecoration(
                    hintText: 'Flutter, Dart, Firebase',
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: _isEdit ? 'Save changes' : 'Publish opportunity',
                  isLoading: _saving,
                  onPressed: () => _save(existing),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
