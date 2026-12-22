@Tags(['golden'])
@TestOn('mac-os')
library;

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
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
import 'package:teamtasks/router/router.dart';

import '../helpers/demo_data.dart';
import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';
import 'golden.dart';

/// A Wednesday morning.
final _now = DateTime(2026, 5, 6, 9, 30);

/// The whole app over the demo data, as the lead sees it.
const _signedIn = <(String, String)>[
  ('today', '/today'),
  ('tasks', '/tasks'),
  ('task', '/tasks/task-review-1'),
  ('task_returned', '/tasks/task-rejected'),
  ('inbox', '/inbox'),
  ('workspace', '/workspace'),
  ('members', '/workspaces/${DemoData.workspaceId}/members'),
  ('roles', '/workspaces/${DemoData.workspaceId}/roles'),
  ('settings', '/settings'),
];

const _signedOut = <(String, String)>[
  ('welcome', '/welcome'),
  ('sign_in', '/sign-in'),
  ('sign_up', '/sign-up'),
];

void main() {
  for (final v in kGoldenVariants) {
    for (final (name, path) in _signedIn) {
      testWidgets('$name: ${v.name}', (tester) async {
        await _pumpApp(tester, v, user: 'lead', size: TestSizes.phone);
        await _go(tester, path);
        await tester.expectScreenGolden('screens/${name}_${v.name}');
        await _close(tester);
      });
    }
    for (final (name, path) in _signedOut) {
      testWidgets('$name: ${v.name}', (tester) async {
        await _pumpApp(tester, v, size: TestSizes.phone);
        await _go(tester, path);
        await tester.expectScreenGolden('screens/${name}_${v.name}');
        await _close(tester);
      });
    }
    testWidgets('tasks on a wide window: ${v.name}', (tester) async {
      await _pumpApp(tester, v, user: 'lead', size: TestSizes.desktop);
      // The list with the task beside it.
      await _go(tester, '/tasks?tab=mine&task=task-review-1');
      await tester.expectScreenGolden('screens/tasks_wide_${v.name}');
      await _close(tester);
    });
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  ({Locale locale, Brightness brightness, String name}) v, {
  required Size size,
  String? user,
}) async {
  tester.useScreen(size);
  final db = FakeFirebaseFirestore();
  await DemoData.seed(db, _now);
  SharedPreferences.setMockInitialValues({
    SharedPrefKeys.localeMode: v.locale.languageCode,
    SharedPrefKeys.themeMode: v.brightness.name,
    if (user != null)
      SharedPrefKeys.selectedWorkspaceIdFor(user): DemoData.workspaceId,
  });
  final prefs = await SharedPreferences.getInstance();
  final name = DemoData.people.where((p) => p.$1 == user).firstOrNull?.$2;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        fbAuthProvider.overrideWithValue(
          FakeAuth(
            user == null
                ? null
                : FakeUser(
                    user,
                    email: '$user@example.test',
                    displayName: name,
                  ),
          ),
        ),
        fbFirestoreProvider.overrideWithValue(db),
        firestoreLocalStoreProvider.overrideWithValue(_LocalStore()),
        connectivityProbeProvider.overrideWithValue(() async => true),
        clockProvider.overrideWithValue(() => _now),
      ],
      child: const MyApp(),
    ),
  );
  await _settle(tester);
}

Future<void> _go(WidgetTester tester, String path) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MyApp)),
  );
  container.read(routerProvider).go(path);
  await _settle(tester);
}

/// Lets the in-memory database answer, then lets the page come to rest.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(seconds: 1));
}

/// The app's own timers end with it.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(minutes: 1));
}

/// Firestore's files on the device, which an in-memory one does not have.
class _LocalStore extends Fake implements FirestoreLocalStore {
  @override
  Future<bool> flush({Duration timeout = Duration.zero}) async => true;

  @override
  Future<bool> clear() async => true;
}
