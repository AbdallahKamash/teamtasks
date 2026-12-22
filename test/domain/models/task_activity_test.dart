import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_activity.dart';

void main() {
  test('every type reads back from its wire value', () {
    for (final type in TaskActivityType.values) {
      expect(TaskActivityType.fromWire(type.value), type);
    }
    expect(TaskActivityType.comment.value, 'comment');
  });

  test('a type from a newer version is unknown, never a comment', () {
    expect(TaskActivityType.fromWire('archived'), TaskActivityType.unknown);
    expect(TaskActivityType.fromWire(''), TaskActivityType.unknown);
  });
}
