import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';

void main() {
  test('inviteId is {workspaceId}_{lowercased email}, matching the rules', () {
    expect(
      WorkspaceRepository.inviteId('w1', '  Sam@Example.Test '),
      'w1_sam@example.test',
    );
  });
}
