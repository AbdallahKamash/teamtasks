import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/models/user_model.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
Stream<User?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
}

@Riverpod(keepAlive: true)
Stream<UserModel?> currentUserData(Ref ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  final cache = ref.watch(localCacheServiceProvider);
  final live = ref.watch(authRepositoryProvider).watchUserData(user.uid);
  return LocalCacheService.staleWhileRevalidate<UserModel?>(
    readCached: () => cache.readUser(user.uid),
    writeCache: (data) async {
      if (data != null) await cache.saveUser(user.uid, data);
    },
    live: live,
  );
}
