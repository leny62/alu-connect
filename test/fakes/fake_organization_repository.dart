import 'dart:async';

import 'package:alu_connect/models/enums.dart';
import 'package:alu_connect/models/organization.dart';

class FakeOrganizationRepository {
  FakeOrganizationRepository({List<Organization> items = const []}) {
    for (final item in items) {
      _items[item.id] = item;
    }
  }

  final Map<String, Organization> _items = {};

  Future<String> createOrganization(Organization org) async {
    final id = 'org-${_items.length}';
    _items[id] = Organization(
      id: id,
      ownerUid: org.ownerUid,
      name: org.name,
      tagline: org.tagline,
      description: org.description,
      verificationStatus: VerificationStatus.pending,
      logoUrl: org.logoUrl,
      website: org.website,
      aluAffiliation: org.aluAffiliation,
      createdAt: DateTime.now(),
    );
    return id;
  }

  Stream<Organization?> watchByOwner(String ownerUid) {
    final org = _items.values.cast<Organization?>().firstWhere(
      (o) => o!.ownerUid == ownerUid,
      orElse: () => null,
    );
    return Stream.value(org);
  }

  Stream<Organization?> watchOne(String orgId) {
    return Stream.value(_items[orgId]);
  }

  Stream<List<Organization>> watchByStatus(VerificationStatus status) {
    final filtered = _items.values
        .where((o) => o.verificationStatus == status)
        .toList();
    return Stream.value(filtered);
  }

  Future<void> updateOrganization(
    String orgId,
    Map<String, dynamic> data,
  ) async {
    final existing = _items[orgId];
    if (existing == null) return;
    _items[orgId] = existing.copyWith(
      name: data['name'] as String?,
      tagline: data['tagline'] as String?,
      description: data['description'] as String?,
      logoUrl: data['logoUrl'] as String?,
      website: data['website'] as String?,
      aluAffiliation: data['aluAffiliation'] as String?,
    );
  }

  Future<void> setVerification(
    String orgId,
    VerificationStatus status, {
    String? note,
  }) async {
    final existing = _items[orgId];
    if (existing == null) return;
    _items[orgId] = existing.copyWith(
      verificationStatus: status,
      verificationNote: note,
    );
  }
}
