// The journey of integration_test/app_flow_test.dart, with the same steps, in
// the real app over an in-memory Firestore. It cannot stand in for the device
// test, but it tells at once when a screen or a string that test relies on has
// changed.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/session_providers.dart';
import 'package:teamtasks/data/services/firestore_local_store.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/main.dart';

import '../integration_test/support/app_driver.dart';
import '../integration_test/support/journey.dart';
import 'helpers/fakes.dart';
import 'helpers/pump_app.dart';

const _password = 'only-in-this-test';
const _workspace = 'Demo Team';

/// A Wednesday morning.
final _now = DateTime(2026, 5, 6, 9, 30);

void main() {
  tearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);

  testWidgets('the steps of the device test work in the real app', (
    tester,
  ) async {
    tester.useScreen(TestSizes.phone);
    final db = FakeFirebaseFirestore();
    await _seed(db);
    // Starts in Arabic, as a device might.
    SharedPreferences.setMockInitialValues({SharedPrefKeys.localeMode: 'ar'});
    final prefs = await SharedPreferences.getInstance();
    final auth = _Accounts([
      FakeUser('dev', email: 'dev@test.com', displayName: 'Omar Dev'),
      FakeUser('lead', email: 'lead@test.com', displayName: 'Lina Lead'),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          fbAuthProvider.overrideWithValue(auth),
          fbFirestoreProvider.overrideWithValue(db),
          firestoreLocalStoreProvider.overrideWithValue(_LocalStore()),
          connectivityProbeProvider.overrideWithValue(() async => true),
          clockProvider.overrideWithValue(() => _now),
        ],
        child: const MyApp(),
      ),
    );

    final journey = Journey(
      AppDriver(
        tester,
        // Streams that are cancelled finish outside the fake clock.
        tick: () async {
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump(const Duration(milliseconds: 100));
        },
      ),
    );
    const title = 'Smoke test task';

    await journey.startSignedOut();
    await journey.signIn(
      email: 'dev@test.com',
      password: _password,
      workspace: _workspace,
    );
    await journey.quickAddDueTomorrow(title);
    await journey.expectInMyTasks(title, due: 'Tomorrow');
    await journey.openTask(title);
    await journey.addAndTickStep('Write the first draft');
    await journey.addComment('Ready for a look');
    await journey.submitForReview();
    await journey.leaveTask();
    await journey.signOut();

    await journey.signIn(
      email: 'lead@test.com',
      password: _password,
      workspace: _workspace,
    );
    await journey.expectNeedsMyReview(title);
    await journey.openTask(title);
    await journey.approve();
    await journey.leaveTask();
    await journey.expectInboxLoads();
    await journey.signOut();

    // The app's own timers end with it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}

/// The part of tool/seed/seed.mjs that the journey needs: a developer whose
/// work the lead reviews, and a second workspace that the lead starts in.
Future<void> _seed(FakeFirebaseFirestore db) async {
  const everything = {
    'tasks_add': true,
    'tasks_edit': true,
    'tasks_delete': true,
  };
  await _workspaceDoc(
    db,
    'demo',
    name: _workspace,
    members: {'lead': 'r_lead', 'dev': 'r_dev'},
    rolePermissions: {
      'r_lead': everything,
      'r_dev': {'tasks_add': true},
    },
  );
  await _workspaceDoc(
    db,
    'another',
    name: 'Another Team',
    members: {'lead': 'r_dev'},
    rolePermissions: {
      'r_dev': {'tasks_add': true},
    },
  );
  for (final (uid, name) in [('dev', 'Omar Dev'), ('lead', 'Lina Lead')]) {
    await db.doc('users/$uid').set({
      'email': '$uid@test.com',
      'displayName': name,
      'pfp': '',
      'dob': null,
    });
  }
}

Future<void> _workspaceDoc(
  FakeFirebaseFirestore db,
  String id, {
  required String name,
  required Map<String, String> members,
  required Map<String, Map<String, bool>> rolePermissions,
}) async {
  await db.doc('workspaces/$id').set({
    'id': id,
    'name': name,
    'color': '#1E5AA8',
    'createdAt': '2026-01-01T00:00:00.000',
    'roles': {'r_lead': 'Lead', 'r_dev': 'Developer'},
    'scheme': {'r_dev': 'r_lead'},
    'rolePermissions': rolePermissions,
  });
  for (final MapEntry(key: uid, value: role) in members.entries) {
    await db.doc('workspaces/$id/members/$uid').set({
      'uid': uid,
      'email': '$uid@test.com',
      'displayName': uid == 'dev' ? 'Omar Dev' : 'Lina Lead',
      'roleId': role,
      'joinedAt': '2026-01-01T00:00:00.000',
    });
  }
}

/// Signs in any of [users] with the one password of this test.
class _Accounts extends FakeAuth {
  _Accounts(this.users);

  final List<FakeUser> users;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final user = users.where((u) => u.email == email).firstOrNull;
    if (user == null || password != _password) {
      throw FirebaseAuthException(code: 'invalid-credential');
    }
    currentUser = user;
    return _Credential();
  }
}

class _Credential extends Fake implements UserCredential {}

/// Firestore's files on the device, which an in-memory one does not have.
class _LocalStore extends Fake implements FirestoreLocalStore {
  @override
  Future<bool> flush({Duration timeout = Duration.zero}) async => true;

  @override
  Future<bool> clear() async => true;
}
