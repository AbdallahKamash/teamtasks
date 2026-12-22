import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// A signed-in user whose server state ([verifiedOnServer]) and ID token
/// ([tokenVerified]) can disagree with what the app has loaded, as they do
/// right after an email is verified.
class FakeUser extends Fake implements User {
  FakeUser(
    this.uid, {
    String? email,
    this.displayName,
    this.emailVerified = true,
    bool? tokenVerified,
    bool? verifiedOnServer,
    this.password = 'secret',
  }) : email = email ?? '$uid@test.com',
       tokenVerified = tokenVerified ?? emailVerified,
       verifiedOnServer = verifiedOnServer ?? emailVerified;

  @override
  final String uid;
  @override
  final String? email;
  @override
  String? displayName;
  @override
  bool emailVerified;
  @override
  String? get photoURL => null;

  bool tokenVerified;
  bool verifiedOnServer;
  String password;
  bool deleted = false;

  /// Called by [delete], which also ends the session in the real plugin.
  void Function()? onDeleted;

  /// Method names in call order.
  final calls = <String>[];

  /// Thrown by every call that needs the network, when set.
  Exception? networkError;

  void _network(String call) {
    calls.add(call);
    if (networkError case final error?) throw error;
  }

  @override
  Future<void> reload() async {
    _network('reload');
    emailVerified = verifiedOnServer;
  }

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    if (forceRefresh) {
      _network('getIdToken(true)');
      tokenVerified = verifiedOnServer;
    }
    return 'token';
  }

  @override
  Future<IdTokenResult> getIdTokenResult([bool forceRefresh = false]) async {
    if (forceRefresh) await getIdToken(true);
    return _FakeToken({'email_verified': tokenVerified});
  }

  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential credential,
  ) async {
    _network('reauthenticate');
    if ((credential as EmailAuthCredential).password != password) {
      throw FirebaseAuthException(code: 'wrong-password');
    }
    return _FakeUserCredential();
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    _network('updatePassword');
    password = newPassword;
  }

  @override
  Future<void> updateDisplayName(String? displayName) async {
    _network('updateDisplayName');
    this.displayName = displayName;
  }

  @override
  Future<void> sendEmailVerification([ActionCodeSettings? settings]) async =>
      _network('sendEmailVerification');

  @override
  Future<void> delete() async {
    _network('delete');
    deleted = true;
    onDeleted?.call();
  }
}

class _FakeToken extends Fake implements IdTokenResult {
  _FakeToken(this.claims);

  @override
  final Map<String, dynamic>? claims;
}

class _FakeUserCredential extends Fake implements UserCredential {}

/// Emits the current user to each new listener, then every change, like the
/// real plugin.
class FakeAuth extends Fake implements FirebaseAuth {
  FakeAuth([this._user]);

  final _changes = StreamController<User?>.broadcast();
  User? _user;

  /// Called by [signOut], before the user is gone.
  void Function()? onSignOut;
  Exception? signOutError;

  @override
  User? get currentUser => _user;

  set currentUser(User? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Stream<User?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<void> setLanguageCode(String? languageCode) async {}

  @override
  Future<void> signOut() async {
    onSignOut?.call();
    if (signOutError case final error?) throw error;
    currentUser = null;
  }
}
