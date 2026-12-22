import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';

void main() {
  List<ChecklistItem> items(int count) => [
    for (var i = 0; i < count; i++) ChecklistItem(id: '$i', title: 'Step $i'),
  ];

  group('validateChecklist', () {
    test('accepts an empty list and exactly the limits', () {
      expect(validateChecklist(const []), isNull);
      expect(validateChecklist(items(50)), isNull);
      expect(
        validateChecklist([ChecklistItem(id: 'a', title: 'x' * 200)]),
        isNull,
      );
    });

    test('rejects more than 50 items', () {
      expect(validateChecklist(items(51)), ChecklistProblem.tooManyItems);
    });

    test('rejects a title over 200 characters, measured trimmed', () {
      expect(
        validateChecklist([ChecklistItem(id: 'a', title: 'x' * 201)]),
        ChecklistProblem.titleTooLong,
      );
      expect(
        validateChecklist([ChecklistItem(id: 'a', title: ' ${'x' * 200} ')]),
        isNull,
      );
    });

    test('rejects blank titles and repeated ids', () {
      expect(
        validateChecklist(const [ChecklistItem(id: 'a', title: '  ')]),
        ChecklistProblem.emptyTitle,
      );
      expect(
        validateChecklist(const [
          ChecklistItem(id: 'a', title: 'One'),
          ChecklistItem(id: 'a', title: 'Two'),
        ]),
        ChecklistProblem.duplicateId,
      );
    });
  });

  group('listFromJson', () {
    test('reads stored items', () {
      expect(
        ChecklistItem.listFromJson([
          {'id': 'a', 'title': 'One', 'done': true},
          {'id': 'b', 'title': 'Two', 'done': false},
        ]),
        const [
          ChecklistItem(id: 'a', title: 'One', done: true),
          ChecklistItem(id: 'b', title: 'Two'),
        ],
      );
    });

    test('skips unusable entries and gives a missing id a stable one', () {
      final raw = [
        'text',
        null,
        {'id': 'a'},
        {'id': 'b', 'title': 5},
        {'title': 'No id', 'done': 'yes'},
      ];
      final parsed = ChecklistItem.listFromJson(raw);
      expect(parsed, const [ChecklistItem(id: 'item-4', title: 'No id')]);
      expect(ChecklistItem.listFromJson(raw), parsed);
    });

    test('anything but a list is an empty checklist', () {
      expect(ChecklistItem.listFromJson(null), isEmpty);
      expect(ChecklistItem.listFromJson({'a': 1}), isEmpty);
    });
  });
}
