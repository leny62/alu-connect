import 'dart:async';

import 'package:alu_connect/models/app_user.dart';

class FakeUserRepository {
  FakeUserRepository({List<AppUser> users = const []}) {
    for (final user in users) {
      _users[user.uid] = user;
    }
  }

  final Map<String, AppUser> _users = {};
  final Map<String, StreamController<AppUser?>> _controllers = {};

  Future<void> createUser(AppUser user) async {
    _users[user.uid] = user;
    _emit(user.uid, user);
  }

  Future<AppUser?> getUser(String uid) async => _users[uid];

  Stream<AppUser?> watchUser(String uid) {
    _controllers.putIfAbsent(uid, () {
      final controller = StreamController<AppUser?>.broadcast();
      controller.add(_users[uid]);
      return controller;
    });
    return _controllers[uid]!.stream;
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    final existing = _users[uid];
    if (existing == null) return;
    _users[uid] = existing.copyWith(
      name: data['name'] as String?,
      photoUrl: data['photoUrl'] as String?,
      headline: data['headline'] as String?,
      bio: data['bio'] as String?,
      campus: data['campus'] as String?,
      skills: data['skills'] as List<String>?,
    );
    _emit(uid, _users[uid]);
  }

  Future<void> toggleBookmark(
    String uid,
    String opportunityId,
    bool save,
  ) async {
    final existing = _users[uid];
    if (existing == null) return;
    final ids = existing.savedOpportunityIds.toList();
    if (save) {
      if (!ids.contains(opportunityId)) ids.add(opportunityId);
    } else {
      ids.remove(opportunityId);
    }
    _users[uid] = existing.copyWith(savedOpportunityIds: ids);
    _emit(uid, _users[uid]);
  }

  void _emit(String uid, AppUser? user) {
    _controllers[uid]?.add(user);
  }

  void dispose() {
    for (final c in _controllers.values) {
      c.close();
    }
  }
}
