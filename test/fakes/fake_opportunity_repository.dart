import 'dart:async';

import 'package:alu_connect/models/enums.dart';
import 'package:alu_connect/models/opportunity.dart';

class FakeOpportunityRepository {
  FakeOpportunityRepository({List<Opportunity> items = const []}) {
    for (final item in items) {
      _items[item.id] = item;
    }
  }

  final Map<String, Opportunity> _items = {};
  final _openController = StreamController<List<Opportunity>>.broadcast();
  final Map<String, StreamController<Opportunity?>> _oneControllers = {};

  Future<String> create(Opportunity opportunity) async {
    final id = opportunity.id.isNotEmpty
        ? opportunity.id
        : 'opp-${_items.length}';
    _items[id] = Opportunity(
      id: id,
      orgId: opportunity.orgId,
      orgName: opportunity.orgName,
      title: opportunity.title,
      category: opportunity.category,
      description: opportunity.description,
      commitment: opportunity.commitment,
      locationType: opportunity.locationType,
      status: opportunity.status,
      postedBy: opportunity.postedBy,
      orgLogoUrl: opportunity.orgLogoUrl,
      skillsRequired: opportunity.skillsRequired,
      tags: opportunity.tags,
      applicantCount: opportunity.applicantCount,
      createdAt: DateTime.now(),
    );
    _emitOpen();
    return id;
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    final existing = _items[id];
    if (existing == null) return;
    _items[id] = existing.copyWith(
      title: data['title'] as String?,
      category: data['category'] != null
          ? enumFromName(
              OppCategory.values,
              data['category'] as String?,
              existing.category,
            )
          : null,
      description: data['description'] as String?,
      commitment: data['commitment'] as String?,
      locationType: data['locationType'] != null
          ? enumFromName(
              LocationType.values,
              data['locationType'] as String?,
              existing.locationType,
            )
          : null,
      skillsRequired: data['skillsRequired'] as List<String>?,
      tags: data['tags'] as List<String>?,
    );
    _emitOne(id);
    _emitOpen();
  }

  Future<void> setStatus(String id, OpportunityStatus status) async {
    final existing = _items[id];
    if (existing == null) return;
    _items[id] = existing.copyWith(status: status);
    _emitOne(id);
    _emitOpen();
  }

  Future<void> delete(String id) async {
    _items.remove(id);
    _emitOne(id);
    _emitOpen();
  }

  Future<void> incrementApplicants(String id, int delta) async {
    final existing = _items[id];
    if (existing == null) return;
    _items[id] = existing.copyWith(
      applicantCount: existing.applicantCount + delta,
    );
    _emitOne(id);
  }

  Stream<Opportunity?> watchOne(String id) {
    _oneControllers.putIfAbsent(id, () {
      final controller = StreamController<Opportunity?>.broadcast();
      controller.add(_items[id]);
      return controller;
    });
    return _oneControllers[id]!.stream;
  }

  Stream<List<Opportunity>> watchOpen() {
    _emitOpen();
    return _openController.stream;
  }

  Stream<List<Opportunity>> watchByCategory(OppCategory category) {
    final controller = StreamController<List<Opportunity>>.broadcast();
    final filtered =
        _items.values.where((o) => o.category == category && o.isOpen).toList()
          ..sort(_newestFirst);
    controller.add(filtered);
    return controller.stream;
  }

  Stream<List<Opportunity>> watchByOrg(String orgId) {
    final controller = StreamController<List<Opportunity>>.broadcast();
    final filtered = _items.values.where((o) => o.orgId == orgId).toList()
      ..sort(_newestFirst);
    controller.add(filtered);
    return controller.stream;
  }

  Stream<List<Opportunity>> search(String term) {
    final controller = StreamController<List<Opportunity>>.broadcast();
    final token = term.trim().toLowerCase();
    if (token.isEmpty) {
      final open = _items.values.where((o) => o.isOpen).toList()
        ..sort(_newestFirst);
      controller.add(open);
    } else {
      final filtered =
          _items.values
              .where(
                (o) =>
                    o.isOpen &&
                    (o.title.toLowerCase().contains(token) ||
                        o.orgName.toLowerCase().contains(token)),
              )
              .toList()
            ..sort(_newestFirst);
      controller.add(filtered);
    }
    return controller.stream;
  }

  void _emitOpen() {
    final open = _items.values.where((o) => o.isOpen).toList()
      ..sort(_newestFirst);
    _openController.add(open);
  }

  void _emitOne(String id) {
    _oneControllers[id]?.add(_items[id]);
  }

  int _newestFirst(Opportunity a, Opportunity b) {
    if (a.createdAt == null && b.createdAt == null) return 0;
    if (a.createdAt == null) return 1;
    if (b.createdAt == null) return -1;
    return b.createdAt!.compareTo(a.createdAt!);
  }

  void dispose() {
    _openController.close();
    for (final c in _oneControllers.values) {
      c.close();
    }
  }
}
