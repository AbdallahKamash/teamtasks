import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/features/tasks/view_models/approval_undo.dart';

import '../../../../helpers/pump_app.dart';
import 'detail_fixtures.dart';

class _Approval extends Fake implements TaskApproval {}

class _Repository extends Fake implements TaskRepository {
  _Repository(this.answer);

  final Future<bool> Function() answer;

  @override
  Future<bool> undoApproval(TaskApproval approval) => answer();
}

void main() {
  Future<bool> undo(WidgetTester tester, Future<bool> Function() answer) async {
    await tester.pumpApp(
      ScaffoldMessenger(
        key: TTSnackbar.messengerKey,
        child: const Scaffold(body: SizedBox.expand()),
      ),
      scaffold: false,
      overrides: [
        taskRepositoryProvider.overrideWithValue(_Repository(answer)),
      ],
    );
    final notifier = ProviderScope.containerOf(
      tester.element(find.byType(ScaffoldMessenger).last),
    ).read(approvalUndoProvider.notifier);
    notifier.remember(
      sampleTask(status: TaskStatus.submittedForReview),
      _Approval(),
    );
    final undone = await notifier.undo('t1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return undone;
  }

  testWidgets('a task that has moved on: too late', (tester) async {
    expect(await undo(tester, () async => false), isFalse);
    expect(find.text('It is too late to undo this approval.'), findsOneWidget);
  });

  testWidgets('refused by the server after its ten minutes: too late', (
    tester,
  ) async {
    final undone = await undo(
      tester,
      () => throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      ),
    );
    expect(undone, isFalse);
    expect(find.text('It is too late to undo this approval.'), findsOneWidget);
  });

  testWidgets('another failure says so and can be tried again', (tester) async {
    final undone = await undo(
      tester,
      () => throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      ),
    );
    expect(undone, isFalse);
    expect(find.text('It is too late to undo this approval.'), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
