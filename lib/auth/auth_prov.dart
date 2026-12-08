import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';

export 'package:teamtasks/data/providers/auth_providers.dart';
export 'package:teamtasks/data/providers/repository_providers.dart'
    show fbAuthProvider, fbFirestoreProvider, authRepositoryProvider;

part 'auth_prov.g.dart';

/// Legacy alias retained while feature screens migrate to MVVM ViewModels.
@riverpod
AuthRepository authRepo(Ref ref) {
  return ref.watch(authRepositoryProvider);
}
