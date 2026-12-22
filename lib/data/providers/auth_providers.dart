import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/domain/models/user_model.dart';

part 'auth_providers.g.dart';

/// Closed while signing out: [authState] then reports nobody, so every
/// provider of user data drops its Firestore listeners while the credentials
/// are still valid.
@Riverpod(keepAlive: true)
class SessionGate extends _$SessionGate {
  @override
  bool build() => true;

  void close() => state = false;

  void open() => state = true;
}

/// The signed-in user, once their ID token agrees that their email is
/// verified: the security rules read the token, so anything loaded with an
/// old one would be refused.
@Riverpod(keepAlive: true)
Stream<User?> authState(Ref ref) {
  final repository = ref.watch(authRepositoryProvider);
  final users = StreamController<User?>();
  StreamSubscription<User?>? source;
  ref.onDispose(() {
    unawaited(source?.cancel());
    unawaited(users.close());
  });
  // Listened to, not watched: a rebuild would pass through "loading" with the
  // old user, and everything depending on it would start its queries again.
  ref.listen(sessionGateProvider, (_, open) {
    unawaited(source?.cancel());
    source = null;
    if (!open) return users.add(null);
    source = repository
        .authStateChanges()
        // switchMap: a sign-out must not wait for the previous user's token.
        .switchMap((user) async* {
          if (user != null) await repository.ensureVerifiedToken(user);
          yield user;
        })
        .listen(users.add, onError: users.addError);
  }, fireImmediately: true);
  return users.stream;
}

@Riverpod(keepAlive: true)
Stream<UserModel?> currentUserData(Ref ref) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(null);
  final cache = ref.watch(localCacheServiceProvider);
  final live = ref.watch(authRepositoryProvider).watchUserData(uid);
  return LocalCacheService.staleWhileRevalidate<UserModel?>(
    readCached: () => cache.readUser(uid),
    writeCache: (data) async {
      if (data != null) await cache.saveUser(uid, data);
    },
    live: live,
  );
}
