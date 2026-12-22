import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/features/tasks/view_models/add_task_view_model.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_rules.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_seed.dart';

import 'form_fixtures.dart';

ChecklistItem _item(String id, {String? title, bool done = false}) =>
    ChecklistItem(id: id, title: title ?? id, done: done);

void main() {
  test('a task due today is not overdue until the day is over', () {
    final due = dueAtForDay(DateTime(2026, 5, 6))!;
    final task = testTask().copyWith(dueAt: due);
    expect(task.isOverdue(testNow), isFalse);
    expect(task.isOverdue(DateTime(2026, 5, 7)), isTrue);
    expect(dueAtForDay(null), isNull);
  });

  test('picking the day a task is already due on keeps its time', () {
    final current = DateTime(2026, 5, 8, 15).toUtc();
    expect(dueAtForDay(DateTime(2026, 5, 8), current: current), current);
    expect(
      dueAtForDay(DateTime(2026, 5, 9), current: current),
      DateTime(2026, 5, 9, 23, 59, 59),
    );
  });

  test('a new task goes to the user when they may take it', () {
    expect(defaultAssigneeOf(testContext()), 'u_me');
    expect(defaultAssigneeOf(testContext(members: const [])), isNull);
  });

  group('mergeChecklist', () {
    final original = [_item('a'), _item('b'), _item('c')];

    test('keeps the edited list when nobody else changed it', () {
      final edited = [_item('c'), _item('a')];
      expect(
        mergeChecklist(original: original, latest: original, edited: edited),
        edited,
      );
    });

    test('keeps what others ticked, added and deleted', () {
      expect(
        mergeChecklist(
          original: original,
          latest: [
            _item('a', done: true),
            _item('b', title: 'b2'),
            _item('d'),
          ],
          edited: [
            _item('b'),
            _item('a', title: 'a2'),
            _item('c'),
            _item('e'),
          ],
        ),
        [
          _item('b', title: 'b2'),
          _item('a', title: 'a2', done: true),
          _item('e'),
          _item('d'),
        ],
      );
    });

    test('does not bring back what the user deleted', () {
      expect(
        mergeChecklist(
          original: original,
          latest: [_item('a', done: true), _item('b'), _item('c')],
          edited: [_item('a')],
        ),
        [_item('a', done: true)],
      );
    });
  });

  test('a seed can be taken once', () {
    final box = TaskFormSeedBox()
      ..put(const TaskFormSeed(workspaceId: 'w1', title: 'Call'));
    expect(box.take()?.title, 'Call');
    expect(box.take(), isNull);
  });

  test('changes are found by comparison, so undoing one leaves none', () {
    final state = AddTaskUiState.edit(testTask());
    bool changed(AddTaskUiState state, {String? title}) => state.hasChanges(
      title: title ?? testTask().title,
      description: testTask().description,
    );
    expect(changed(state), isFalse);
    expect(changed(state, title: 'Other'), isTrue);
    expect(changed(state.copyWith(type: TaskPriority.normal)), isTrue);
    expect(changed(state.copyWith(clearDueAt: true)), isTrue);
  });

  test('a new write time alone is no change by somebody else', () {
    final state = AddTaskUiState.edit(testTask());
    final touched = testTask().copyWith(updatedAt: testNow);
    expect(state.copyWith(latest: touched).changedElsewhere, isFalse);
    expect(
      state.copyWith(latest: testTask(status: 'rejected')).changedElsewhere,
      isTrue,
    );
  });
}
