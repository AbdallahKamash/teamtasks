import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/services/task_sort.dart';

import 'fixtures.dart';

void main() {
  final early = DateTime(2026, 6, 11);
  final late = DateTime(2026, 6, 20);
  final old = DateTime(2026);
  final recent = DateTime(2026, 5);

  test('dueDate: earliest first, then priority, then newest, no date last', () {
    final tasks = [
      task('none', priority: TaskPriority.veryUrgent),
      task('late', dueAt: late),
      task('early-old', dueAt: early, createdAt: old),
      task('early-new', dueAt: early, createdAt: recent),
      task('early-urgent', dueAt: early, priority: TaskPriority.urgent),
    ];
    expect(ids(sortTasks(tasks, TaskSort.dueDate)), [
      'early-urgent',
      'early-new',
      'early-old',
      'late',
      'none',
    ]);
  });

  test('priority: most urgent first, then due date', () {
    final tasks = [
      task('normal', dueAt: early),
      task('suggestion', priority: TaskPriority.suggestion),
      task('urgent-none', priority: TaskPriority.urgent),
      task('urgent-late', priority: TaskPriority.urgent, dueAt: late),
      task('urgent-early', priority: TaskPriority.urgent, dueAt: early),
      task('very', priority: TaskPriority.veryUrgent),
    ];
    expect(ids(sortTasks(tasks, TaskSort.priority)), [
      'very',
      'urgent-early',
      'urgent-late',
      'urgent-none',
      'suggestion',
      'normal',
    ]);
  });

  test('newest: latest first, unknown last', () {
    final tasks = [
      task('unknown'),
      task('old', createdAt: old),
      task('recent', createdAt: recent),
    ];
    expect(ids(sortTasks(tasks, TaskSort.newest)), [
      'recent',
      'old',
      'unknown',
    ]);
  });

  test('title: ignores case, accents and alef variants', () {
    final tasks = [
      task('4', title: 'باب'),
      task('3', title: 'أمر'),
      task('2', title: 'Écran'),
      task('1', title: 'apple'),
    ];
    expect(ids(sortTasks(tasks, TaskSort.title)), ['1', '2', '3', '4']);
  });

  for (final sort in TaskSort.values) {
    test('${sort.name}: stable, and leaves the input alone', () {
      // Enough equal items that an unstable sort would shuffle them.
      final tasks = [for (var i = 0; i < 100; i++) task('$i', title: 'same')];
      final order = ids(tasks);
      expect(ids(sortTasks(tasks, sort)), order);
      sortTasks(tasks.reversed, sort);
      expect(ids(tasks), order);
    });
  }
}
