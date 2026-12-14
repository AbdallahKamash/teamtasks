import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/data/services/network_status_service.dart';

part 'repository_providers.g.dart';

/// Synchronous access to SharedPreferences, overridden in `main()`.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  );
}

@Riverpod(keepAlive: true)
LocalCacheService localCacheService(Ref ref) {
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } catch (_) {
    prefs = null;
  }
  return LocalCacheService(prefs);
}

/// SharedPreferences key constants.
abstract final class SharedPrefKeys {
  static const String selectedWorkspaceId = 'selected_workspace_id';

  static String selectedWorkspaceIdFor(String uid) =>
      'selected_workspace_id_$uid';

  static const String themeMode = 'app_theme_mode';

  static const String localeMode = 'app_locale_mode';

  static String verifyLastSentFor(String uid) => 'verify_last_sent_time_$uid';
}

@Riverpod(keepAlive: true)
FirebaseAuth fbAuth(Ref ref) => FirebaseAuth.instance;

@Riverpod(keepAlive: true)
FirebaseFirestore fbFirestore(Ref ref) => FirebaseFirestore.instance;

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    ref.watch(fbAuthProvider),
    ref.watch(fbFirestoreProvider),
  );
}

@Riverpod(keepAlive: true)
NotificationRepository notificationRepository(Ref ref) {
  return NotificationRepository(ref.watch(fbFirestoreProvider));
}

@Riverpod(keepAlive: true)
WorkspaceRepository workspaceRepository(Ref ref) {
  return WorkspaceRepository(ref.watch(fbFirestoreProvider));
}

@Riverpod(keepAlive: true)
MembershipRepository membershipRepository(Ref ref) {
  return MembershipRepository(ref.watch(fbFirestoreProvider));
}

@Riverpod(keepAlive: true)
InvitationRepository invitationRepository(Ref ref) {
  return InvitationRepository(ref.watch(fbFirestoreProvider));
}

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) {
  return TaskRepository(
    ref.watch(fbFirestoreProvider),
    ref.watch(notificationRepositoryProvider),
    onSnapshotMetadata:
        ({required bool isFromCache, required bool hasPendingWrites}) {
          ref
              .read(networkStatusProvider.notifier)
              .reportSnapshotMetadata(
                isFromCache: isFromCache,
                hasPendingWrites: hasPendingWrites,
              );
        },
  );
}
