import 'dart:async';

import 'package:alu_connect/models/application.dart';
import 'package:alu_connect/models/enums.dart';

class FakeApplicationRepository {
  FakeApplicationRepository({List<Application> items = const []}) {
    for (final item in items) {
      _items[item.id] = item;
    }
  }

  final Map<String, Application> _items = {};
  final Map<String, StreamController<List<Application>>> _studentControllers =
      {};
  final Map<String, StreamController<List<Application>>> _oppControllers = {};
  final Map<String, StreamController<List<Application>>> _orgControllers = {};

  int _counter = 0;

  Future<void> create(Application application) async {
    final id = 'app-${_counter++}';
    _items[id] = Application(
      id: id,
      opportunityId: application.opportunityId,
      opportunityTitle: application.opportunityTitle,
      orgId: application.orgId,
      orgName: application.orgName,
      orgLogoUrl: application.orgLogoUrl,
      studentUid: application.studentUid,
      studentName: application.studentName,
      studentPhotoUrl: application.studentPhotoUrl,
      coverNote: application.coverNote,
      status: ApplicationStatus.applied,
      createdAt: DateTime.now(),
    );
    _emitAll();
  }

  Future<bool> hasApplied(String opportunityId, String studentUid) async {
    return _items.values.any(
      (a) => a.opportunityId == opportunityId && a.studentUid == studentUid,
    );
  }

  Future<void> setStatus(String applicationId, ApplicationStatus status) async {
    final existing = _items[applicationId];
    if (existing == null) return;
    _items[applicationId] = Application(
      id: existing.id,
      opportunityId: existing.opportunityId,
      opportunityTitle: existing.opportunityTitle,
      orgId: existing.orgId,
      orgName: existing.orgName,
      orgLogoUrl: existing.orgLogoUrl,
      studentUid: existing.studentUid,
      studentName: existing.studentName,
      studentPhotoUrl: existing.studentPhotoUrl,
      coverNote: existing.coverNote,
      status: status,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );
    _emitAll();
  }

  Stream<List<Application>> watchByStudent(String studentUid) {
    _studentControllers.putIfAbsent(studentUid, () {
      final controller = StreamController<List<Application>>.broadcast();
      _emitForStudent(studentUid);
      return controller;
    });
    return _studentControllers[studentUid]!.stream;
  }

  Stream<List<Application>> watchByOpportunity(String opportunityId) {
    _oppControllers.putIfAbsent(opportunityId, () {
      final controller = StreamController<List<Application>>.broadcast();
      _emitForOpp(opportunityId);
      return controller;
    });
    return _oppControllers[opportunityId]!.stream;
  }

  Stream<List<Application>> watchByOrg(String orgId) {
    _orgControllers.putIfAbsent(orgId, () {
      final controller = StreamController<List<Application>>.broadcast();
      _emitForOrg(orgId);
      return controller;
    });
    return _orgControllers[orgId]!.stream;
  }

  void _emitAll() {
    for (final uid in _studentControllers.keys) {
      _emitForStudent(uid);
    }
    for (final oppId in _oppControllers.keys) {
      _emitForOpp(oppId);
    }
    for (final orgId in _orgControllers.keys) {
      _emitForOrg(orgId);
    }
  }

  void _emitForStudent(String uid) {
    final list = _items.values.where((a) => a.studentUid == uid).toList()
      ..sort(_newestFirst);
    _studentControllers[uid]?.add(list);
  }

  void _emitForOpp(String oppId) {
    final list = _items.values.where((a) => a.opportunityId == oppId).toList()
      ..sort(_newestFirst);
    _oppControllers[oppId]?.add(list);
  }

  void _emitForOrg(String orgId) {
    final list = _items.values.where((a) => a.orgId == orgId).toList()
      ..sort(_newestFirst);
    _orgControllers[orgId]?.add(list);
  }

  int _newestFirst(Application a, Application b) {
    if (a.createdAt == null && b.createdAt == null) return 0;
    if (a.createdAt == null) return 1;
    if (b.createdAt == null) return -1;
    return b.createdAt!.compareTo(a.createdAt!);
  }

  void dispose() {
    for (final c in _studentControllers.values) {
      c.close();
    }
    for (final c in _oppControllers.values) {
      c.close();
    }
    for (final c in _orgControllers.values) {
      c.close();
    }
  }
}
