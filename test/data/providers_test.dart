import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';

void main() {
  group('Notification & Workspace providers', () {
    test(
      'unreadNotificationsCount combines pending invites and unread alerts',
      () {
        final container = ProviderContainer.test(
          overrides: [
            pendingAssignmentsProvider.overrideWith(
              (ref) => Stream.value([
                PendingAssignmentModel(
                  id: 'p1',
                  workspaceId: 'w1',
                  inviterName: 'أحمد',
                  inviterId: 'u0',
                  roleId: 'r1',
                  email: 'a@b.com',
                  createdAt: DateTime(2026),
                ),
              ]),
            ),
            appNotificationsProvider.overrideWith(
              (ref) => Stream.value([
                AppNotificationModel(
                  id: 'n1',
                  userId: 'u1',
                  workspaceId: 'w1',
                  title: 'مهمة',
                  body: 'تفاصيل',
                  type: 'task_assigned',
                  createdAt: DateTime(2026),
                ),
                AppNotificationModel(
                  id: 'n2',
                  userId: 'u1',
                  workspaceId: 'w1',
                  title: 'مقروءة',
                  body: 'تفاصيل',
                  type: 'task_approved',
                  createdAt: DateTime(2026),
                  isRead: true,
                ),
              ]),
            ),
          ],
        );
        addTearDown(container.dispose);

        // Prime stream listeners and pump microtasks.
        container.listen(pendingAssignmentsProvider, (_, _) {});
        container.listen(appNotificationsProvider, (_, _) {});
        return Future<void>.delayed(Duration.zero).then((_) {
          expect(container.read(unreadNotificationsCountProvider), 2);
        });
      },
    );

    test('emptyPermissions denies all capabilities', () {
      final perms = emptyPermissions();
      expect(perms.isAdmin, isFalse);
      expect(perms.workspace.edit, isFalse);
      expect(perms.tasks.add, isFalse);
      expect(perms.people.delete, isFalse);
    });
  });
}
