import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/notification_model.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/home/notification_detail_screen.dart';
import 'package:teamtasks/screens/home/notifications_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';

void main() {
  group('Notifications & Invitation Detail screens', () {
    testWidgets(
      'NotificationsScreen keeps cached items visible while other stream loads and renders without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(375, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final notifications = [
          AppNotificationModel(
            id: 'n1',
            userId: 'u1',
            workspaceId: 'w1',
            title: 'تم إسناد مهمة جديدة',
            body: 'يرجى مراجعة التصميم قبل نهاية اليوم',
            type: 'task_assigned',
            relatedId: 'task_99',
            createdAt: DateTime(2026, 3, 2),
          ),
        ];
        final pending = [
          PendingAssignmentModel(
            id: 'p1',
            workspaceId: 'w1',
            email: 'u1@test.com',
            roleId: 'r1',
            inviterId: 'u_mgr',
            inviterName: 'سعيد المدير',
            createdAt: DateTime(2026, 3),
          ),
        ];
        final ws = WorkspaceModel(
          id: 'w1',
          name: 'شركة النخبة',
          color: '#7C3AED',
          logoUrl: 'invalid-url',
          roles: const {'r1': 'مصمم'},
          createdAt: DateTime(2026),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserDataProvider.overrideWith((_) => Stream.value(null)),
              pendingAssignmentsProvider.overrideWith(
                (_) => Stream.value(pending),
              ),
              appNotificationsProvider.overrideWith(
                (_) => Stream.value(notifications),
              ),
              workspaceByIdProvider('w1').overrideWith((_) async => ws),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const NotificationsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تحديد الكل كمقروء'), findsOneWidget);
        expect(find.text('تم إسناد مهمة جديدة'), findsOneWidget);
        expect(find.text('عرض المهمة'), findsOneWidget);
        expect(find.text('سعيد المدير'), findsOneWidget);
        expect(find.text('الدور: مصمم'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'NotificationDetailScreen shows localized Arabic error state on failure',
      (tester) async {
        final assignment = PendingAssignmentModel(
          id: 'p1',
          workspaceId: 'w_err',
          email: 'u1@test.com',
          roleId: 'r1',
          inviterId: 'u_mgr',
          inviterName: 'أحمد',
          createdAt: DateTime(2026),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserDataProvider.overrideWith((_) => Stream.value(null)),
              workspaceByIdProvider(
                'w_err',
              ).overrideWith((_) => Future.error(Exception('network'))),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: NotificationDetailScreen(assignment: assignment),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تعذّر تحميل تفاصيل الدعوة.'), findsOneWidget);
        expect(find.text('إعادة المحاولة'), findsOneWidget);
        expect(find.textContaining('Error:'), findsNothing);
      },
    );

    testWidgets(
      'NotificationsScreen shows NotificationListSkeleton on initial load and retry CTA on error',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('loading'),
            overrides: [
              currentUserDataProvider.overrideWith((_) => Stream.value(null)),
              pendingAssignmentsProvider.overrideWith(
                (_) => const Stream.empty(),
              ),
              appNotificationsProvider.overrideWith(
                (_) => const Stream.empty(),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const NotificationsScreen(),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(NotificationListSkeleton), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('error'),
            overrides: [
              currentUserDataProvider.overrideWith((_) => Stream.value(null)),
              pendingAssignmentsProvider.overrideWith(
                (_) => Stream.error(Exception('offline')),
              ),
              appNotificationsProvider.overrideWith(
                (_) => Stream.error(Exception('offline')),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const NotificationsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('تعذّر تحميل التنبيهات حالياً'), findsOneWidget);
        expect(find.text('إعادة المحاولة'), findsOneWidget);
      },
    );
    testWidgets(
      'tapping a task notification opens the task without waiting for the '
      'mark-as-read write (offline)',
      (tester) async {
        final repo = _HangingNotificationRepository();
        final router = GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const NotificationsScreen()),
            GoRoute(
              path: '/tasks/:taskId',
              builder: (_, state) =>
                  Text('task ${state.pathParameters['taskId']}'),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserDataProvider.overrideWith((_) => Stream.value(null)),
              pendingAssignmentsProvider.overrideWith(
                (_) => Stream.value(const []),
              ),
              appNotificationsProvider.overrideWith(
                (_) => Stream.value([
                  AppNotificationModel(
                    id: 'n1',
                    userId: 'u1',
                    workspaceId: 'w1',
                    title: 'تم إسناد مهمة جديدة',
                    body: 'راجع التصميم',
                    type: 'task_assigned',
                    relatedId: 'task_99',
                    createdAt: DateTime(2026, 3, 2),
                  ),
                ]),
              ),
              workspaceByIdProvider('w1').overrideWith((_) async => null),
              notificationRepositoryProvider.overrideWithValue(repo),
              routerProvider.overrideWithValue(router),
            ],
            child: MaterialApp.router(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('تم إسناد مهمة جديدة'));
        await tester.pumpAndSettle();

        expect(repo.markedRead, ['n1']);
        expect(find.text('task task_99'), findsOneWidget);
      },
    );
    testWidgets('declining an invitation asks for confirmation first', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = _RecordingInvitationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserDataProvider.overrideWith((_) => Stream.value(null)),
            appNotificationsProvider.overrideWith(
              (_) => Stream.value(const []),
            ),
            pendingAssignmentsProvider.overrideWith(
              (_) => Stream.value([
                PendingAssignmentModel(
                  id: 'p1',
                  workspaceId: 'w1',
                  email: 'u1@test.com',
                  roleId: 'r1',
                  inviterId: 'u_mgr',
                  inviterName: 'Sam',
                  createdAt: DateTime(2026, 3),
                ),
              ]),
            ),
            workspaceByIdProvider('w1').overrideWith(
              (_) async => WorkspaceModel(
                id: 'w1',
                name: 'Design Team',
                color: '#7C3AED',
                roles: const {'r1': 'Designer'},
                createdAt: DateTime(2026),
              ),
            ),
            invitationRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light,
            home: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cancel keeps the invitation.
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      expect(find.text('Decline invitation?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.rejected, isEmpty);

      // Confirming declines it.
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Decline'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.rejected, ['p1']);
    });
  });
}

class _RecordingInvitationRepository extends Fake
    implements InvitationRepository {
  final rejected = <String>[];

  @override
  Future<void> rejectAssignment(String assignmentId) async {
    rejected.add(assignmentId);
  }
}

/// markAsRead never completes, like a Firestore write while offline.
class _HangingNotificationRepository extends Fake
    implements NotificationRepository {
  final markedRead = <String>[];

  @override
  Future<void> markAsRead(String notificationId) {
    markedRead.add(notificationId);
    return Completer<void>().future;
  }
}
