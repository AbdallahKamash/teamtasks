import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';

void main() {
  test('reads the stored flat map and writes the same one back', () {
    final stored = {
      ...defaultPermissionMap(),
      'tasks_add': true,
      'people_edit': true,
    };
    final permissions = Permissions.fromMap(stored);
    expect(permissions.tasks.add, isTrue);
    expect(permissions.tasks.delete, isFalse);
    expect(permissions.isAdmin, isFalse);
    expect(permissions.toMap(), stored);
    expect(permissions.toMap().keys, unorderedEquals(allPermissionKeys));
  });

  test('missing, unknown or wrongly typed entries grant nothing', () {
    final permissions = Permissions.fromMap(const {
      'tasks_add': 'true',
      'tasks_edit': 1,
      'fly': true,
    });
    expect(permissions.toMap(), defaultPermissionMap());
  });

  test('admin means every permission', () {
    expect(
      Permissions.fromMap(defaultPermissionMap(allEnabled: true)).isAdmin,
      isTrue,
    );
  });
}
