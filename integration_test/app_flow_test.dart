// One task from creation to approval, on a device, against the local Firebase
// emulators with the demo data. Run it with tool/integration_test.sh, which
// also passes the accounts in; no credential belongs in this file.
//
// Nothing here depends on earlier runs: the title is unique, and the task ends
// up completed.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:teamtasks/data/services/firebase_bootstrap.dart';
import 'package:teamtasks/main.dart' as app;

import 'support/app_driver.dart';
import 'support/journey.dart';

const _lead = String.fromEnvironment('IT_EMAIL_LEAD');
const _dev = String.fromEnvironment('IT_EMAIL_DEV');
const _password = String.fromEnvironment('IT_PASSWORD');

/// The seeded workspace in which the lead reviews the developer.
const _workspace = 'Demo Team';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a task goes from the developer to the lead and is approved', (
    tester,
  ) async {
    // Before anything starts: without the emulators this would sign in to, and
    // write to, the real project.
    if (!kUseEmulators || _lead.isEmpty || _dev.isEmpty || _password.isEmpty) {
      fail('Run this with tool/integration_test.sh <device-id>.');
    }
    final journey = Journey(AppDriver(tester));
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final title = 'Device test $stamp';

    // What main() runs. Its error handlers are left out: they would keep
    // failures from the test.
    await app.startApp();

    // The developer creates a task, works on it and hands it in.
    await journey.startSignedOut();
    await journey.signIn(
      email: _dev,
      password: _password,
      workspace: _workspace,
    );
    await journey.quickAddDueTomorrow(title);
    await journey.expectInMyTasks(title, due: 'Tomorrow');
    await journey.openTask(title);
    await journey.addAndTickStep('Step $stamp');
    await journey.addComment('Comment $stamp');
    await journey.submitForReview();
    await journey.leaveTask();
    await journey.signOut();

    // The lead finds it, and approves.
    await journey.signIn(
      email: _lead,
      password: _password,
      workspace: _workspace,
    );
    await journey.expectNeedsMyReview(title);
    await journey.openTask(title);
    await journey.approve();
    await journey.leaveTask();
    await journey.expectInboxLoads();
    await journey.signOut();
  }, timeout: const Timeout(Duration(minutes: 8)));
}
