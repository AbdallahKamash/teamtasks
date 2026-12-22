import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';

import '../../../helpers/pump_app.dart';

final _now = DateTime(2026, 5, 13, 12);

TaskModel _task({
  String title = 'Order the cables',
  TaskPriority priority = TaskPriority.normal,
  TaskStatus status = TaskStatus.assigned,
  DateTime? dueAt,
  int done = 0,
  int total = 0,
}) => TaskModel(
  id: 't1',
  workspaceId: 'w1',
  title: title,
  description: '',
  type: priority.value,
  assigneeId: 'u1',
  workerId: 'u1',
  creatorId: 'u2',
  status: status.value,
  createdAt: _now,
  dueAt: dueAt,
  checklist: [
    for (var i = 0; i < total; i++)
      ChecklistItem(id: '$i', title: 'Step $i', done: i < done),
  ],
);

Color _signalOf(WidgetTester tester, Type type) =>
    tester.element(find.byType(type)).colors.signal;

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('a full row fits a 360 dp phone at 200%: ${c.name}', (
      tester,
    ) async {
      await tester.pumpApp(
        ListView(
          children: [
            TaskRow(
              task: _task(
                title: c.locale == kArabic
                    ? 'مراجعة عقد التوريد مع الشركة وإرسال الملاحظات قبل الاجتماع'
                    : 'Review the supply contract and send notes before we meet',
                priority: TaskPriority.veryUrgent,
                dueAt: _now.subtract(const Duration(days: 12)),
                done: 12,
                total: 50,
              ),
              now: _now,
              assigneeName: 'Sara Ali',
              onTap: () {},
            ),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
      expect(find.text('12/50'), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('hides what the task does not have', (tester) async {
    await tester.pumpApp(
      TaskRow(task: _task(), now: _now, showAssignee: false, assigneeName: 'S'),
    );
    expect(find.byType(StatusGlyph), findsOneWidget);
    expect(find.byType(PriorityMark), findsNothing);
    expect(find.byType(DueChip), findsNothing);
    expect(find.byType(TTAvatar), findsNothing);
    expect(find.byIcon(AppIcons.checklist), findsNothing);
  });

  testWidgets('strikes through a completed title', (tester) async {
    await tester.pumpApp(
      TaskRow(
        task: _task(status: TaskStatus.completed),
        now: _now,
      ),
    );
    final style = tester.widget<Text>(find.text('Order the cables')).style!;
    expect(style.decoration, TextDecoration.lineThrough);
    expect(style.color, AppColors.light.textSecondary);
  });

  testWidgets('is one node that says everything', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      TaskRow(
        task: _task(
          priority: TaskPriority.urgent,
          dueAt: _now.add(const Duration(days: 1)),
          done: 2,
          total: 5,
        ),
        now: _now,
        assigneeName: 'Sara',
        onTap: () {},
      ),
    );
    final node = tester.getSemantics(find.byType(TaskRow));
    expect(
      node.label,
      'Order the cables, Assigned, Priority: Urgent, Due Tomorrow, '
      '2 of 5 steps done, Assigned to Sara',
    );
    expect(node.childrenCount, 0);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('shows at most one signal element', (tester) async {
    final ink = AppColors.light.textPrimary;
    final signal = AppColors.light.signal;
    Future<void> pump({required bool overdue, required TaskStatus status}) =>
        tester.pumpApp(
          TaskRow(
            task: _task(
              priority: TaskPriority.veryUrgent,
              status: status,
              dueAt: _now.add(Duration(days: overdue ? -3 : 3)),
            ),
            now: _now,
          ),
        );

    await pump(overdue: true, status: TaskStatus.rejected);
    expect(_signalOf(tester, DueChip), signal);
    expect(_signalOf(tester, StatusGlyph), ink);
    expect(_signalOf(tester, PriorityMark), ink);

    await pump(overdue: false, status: TaskStatus.rejected);
    expect(_signalOf(tester, StatusGlyph), signal);
    expect(_signalOf(tester, PriorityMark), ink);

    await pump(overdue: false, status: TaskStatus.assigned);
    expect(_signalOf(tester, PriorityMark), signal);
  });

  testWidgets('a completed task shows no signal, however urgent it was', (
    tester,
  ) async {
    await tester.pumpApp(
      TaskRow(
        task: _task(
          priority: TaskPriority.veryUrgent,
          status: TaskStatus.completed,
          dueAt: _now.subtract(const Duration(days: 3)),
        ),
        now: _now,
      ),
    );
    final mark = find.byType(PriorityMark);
    expect(tester.widget<PriorityMark>(mark).muted, isTrue);
    expect(
      find.byType(TaskRow),
      isNot(
        paints..something((_, args) {
          final paint = args.whereType<Paint>().firstOrNull;
          return paint?.color == AppColors.light.signal;
        }),
      ),
    );
  });

  testWidgets('tap, long press and a custom trailing work', (tester) async {
    final calls = <String>[];
    await tester.pumpApp(
      TaskRow(
        task: _task(),
        now: _now,
        assigneeName: 'Sara',
        onTap: () => calls.add('tap'),
        onLongPress: () => calls.add('long'),
        trailing: IconButton(
          onPressed: () => calls.add('menu'),
          icon: const Icon(AppIcons.more),
        ),
      ),
    );
    expect(find.byType(TTAvatar), findsNothing);
    await tester.tap(find.text('Order the cables'));
    await tester.longPress(find.text('Order the cables'));
    await tester.tap(find.byIcon(AppIcons.more));
    expect(calls, ['tap', 'long', 'menu']);
  });
}
