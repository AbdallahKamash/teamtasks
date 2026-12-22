import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'dev';
}

void main() {
  late SharedPreferences prefs;

  ProviderContainer container() => ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      fbFirestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
      sharedPreferencesProvider.overrideWithValue(prefs),
      authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
      workspaceIdsProvider.overrideWith(
        (_) => Stream.error(StateError('offline')),
      ),
    ],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test(
    'a failed id stream still shows the workspaces cached last time',
    () async {
      await LocalCacheService(prefs).saveWorkspaces('dev', [
        WorkspaceModel(
          id: 'w1',
          name: 'Cached team',
          color: '#000000',
          createdAt: DateTime(2026),
        ),
      ]);
      final c = container();
      c.listen(workspaceSelectionProvider, (_, _) {});
      final list = await c.read(workspacesProvider.future);

      expect(list.single.name, 'Cached team');
      expect(c.read(workspaceSelectionProvider), isA<WorkspaceSelected>());
    },
  );

  test(
    'a failed id stream with nothing cached is a failure, not "none"',
    () async {
      final c = container();
      c.listen(workspaceSelectionProvider, (_, _) {});
      await expectLater(c.read(workspacesProvider.future), throwsStateError);

      expect(
        c.read(workspaceSelectionProvider),
        isA<WorkspaceSelectionFailed>(),
      );
    },
  );
}
