import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository {
  FakeAuthRepository({this.signedInUser});

  final User? signedInUser;
  final _controller = StreamController<User?>.broadcast();

  Stream<User?> authStateChanges() => _controller.stream;

  User? get currentUser => signedInUser;

  Future<User> signIn({required String email, required String password}) async {
    _controller.add(signedInUser);
    return signedInUser!;
  }

  Future<User> register({
    required String email,
    required String password,
  }) async {
    _controller.add(signedInUser);
    return signedInUser!;
  }

  Future<void> sendPasswordReset(String email) async {}

  Future<void> signOut() async {
    _controller.add(null);
  }

  void dispose() => _controller.close();
}

class FakeUser extends Fake implements User {
  FakeUser({required this.uid});

  @override
  final String uid;
}
