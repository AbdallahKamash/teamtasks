import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/late_write_errors.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/adaptive_scaffold.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/notifications/views/inbox_screen.dart';
import 'package:teamtasks/ui/features/settings/views/settings_screen.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/late_write_listener.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_avatar_action.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/task_form_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/tasks_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

import '../../../helpers/pump_app.dart';
import '../../../router/router_harness.dart';

const _rail = Size(700, 900);

Future<RouterHarness> _open(
  WidgetTester tester, {
  Size size = TestSizes.phone,
  String at = '/',
  Locale locale = kEnglish,
  double textScale = 1,
  bool canAddTasks = true,
  int unread = 0,
  List<Override> overrides = const [],
}) async {
  final h = RouterHarness(user: TestUser());
  await h.pump(
    tester,
    at: at,
    size: size,
    locale: locale,
    textScale: textScale,
    canAddTasks: canAddTasks,
    unread: unread,
    overrides: overrides,
  );
  await h.loadWorkspaces(tester);
  return h;
}

/// The user as a member who may add tasks; the harness has no members.
final _mayAdd = workspaceContextProvider('w1').overrideWith(
  (_) => WorkspaceContext(
    uid: 'u1',
    workspace: kWorkspace,
    members: [
      WorkspaceMemberModel(
        uid: 'u1',
        email: 'sara@example.com',
        displayName: 'Sara Ali',
        roleId: 'r1',
        joinedAt: DateTime(2026),
      ),
    ],
    permissions: Permissions.fromMap(const {'tasks_add': true}),
  ),
);

/// A destination in the bar, the rail or the sidebar.
Finder _destination(String label) => find.byWidgetPredicate(
  (w) =>
      w is Semantics &&
      w.properties.label == label &&
      w.properties.button == true,
);

/// The title field of the quick-add sheet.
final _sheetTitle = find.descendant(
  of: find.byType(BottomSheet),
  matching: find.widgetWithText(TTTextField, 'Title'),
);

/// What the rail or the sidebar takes, with its hairline.
double _navigationWidth(WidgetTester tester) =>
    tester.getTopLeft(find.byType(ShellScreen).first).dx;

void main() {
  group('frame', () {
    testWidgets('a bottom bar and a floating action on a phone', (
      tester,
    ) async {
      await _open(tester);
      expect(_navigationWidth(tester), 0);
      expect(
        tester.getTopLeft(_destination('Inbox')).dy,
        greaterThan(TestSizes.phone.height - 120),
      );
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byType(ShellAvatarAction), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('a rail and a floating action at 700 dp', (tester) async {
      await _open(tester, size: _rail);
      expect(_navigationWidth(tester), closeTo(AdaptiveScaffold.railWidth, 1));
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byType(ShellAvatarAction), findsOneWidget);
    });

    for (final size in [TestSizes.phone, _rail, TestSizes.desktop]) {
      testWidgets('Tab reaches all of it at ${size.width} dp, with a ring', (
        tester,
      ) async {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );
        await _open(tester, size: size);
        final wanted = {
          for (final label in ['Today', 'Tasks', 'Inbox', 'Workspace'])
            label: _destination(label),
          'new task': size == TestSizes.desktop
              ? find.widgetWithText(TTButton, 'New task')
              : find.byType(FloatingActionButton),
        };
        final reached = <String>{};
        for (var i = 0; i < 30 && reached.length < wanted.length; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump(const Duration(milliseconds: 400));
          final focus = FocusManager.instance.primaryFocus!.rect.center;
          for (final MapEntry(key: name, value: finder) in wanted.entries) {
            if (!tester.getRect(finder).contains(focus)) continue;
            reached.add(name);
            expect(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint &&
                    w.foregroundPainter is TTFocusRingPainter,
              ),
              findsOne,
              reason: name,
            );
          }
        }
        expect(reached, wanted.keys.toSet());
      });
    }

    testWidgets('a sidebar with workspace, new task and account on a desktop', (
      tester,
    ) async {
      final h = await _open(tester, size: TestSizes.desktop);
      expect(
        _navigationWidth(tester),
        closeTo(AdaptiveScaffold.sidebarWidth, 1),
      );
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(ShellAvatarAction), findsNothing);
      expect(find.text('Studio'), findsOneWidget);
      expect(find.text('New task'), findsOneWidget);

      await tester.tap(find.text('Sara Ali'));
      await h.settle(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    for (final c in kThemeMatrix.where((c) => c.name.endsWith('light'))) {
      for (final size in [TestSizes.smallPhone, _rail, TestSizes.desktop]) {
        testWidgets('fits ${size.width} dp at 200%: ${c.name}', (tester) async {
          await _open(
            tester,
            size: size,
            locale: c.locale,
            textScale: 2,
            unread: 120,
          );
          expectNoLayoutErrors(tester);
        });
      }
    }
  });

  for (final size in [TestSizes.phone, _rail, TestSizes.desktop]) {
    testWidgets('one switcher is in reach at ${size.width} dp', (tester) async {
      final h = await _open(tester, size: size);
      expect(find.byType(WorkspaceSwitcherButton), findsOneWidget);
      await tester.tap(_destination('Workspace: Studio. Switch workspace'));
      await h.settle(tester);
      expect(find.text('Workspaces'), findsOneWidget);
    });
  }

  group('every window', () {
    final windows = {
      const Size(360, 740): NavigationKind.bar,
      const Size(600, 900): NavigationKind.rail,
      const Size(840, 1180): NavigationKind.sidebar,
      const Size(1200, 900): NavigationKind.sidebar,
      const Size(1720, 1000): NavigationKind.sidebar,
      // Phones on their side.
      const Size(568, 320): NavigationKind.rail,
      const Size(740, 360): NavigationKind.rail,
      const Size(932, 430): NavigationKind.rail,
    };

    for (final MapEntry(key: size, value: kind) in windows.entries) {
      final name = '${size.width.round()}×${size.height.round()}';

      testWidgets('$name has a ${kind.name}', (tester) async {
        final h = await _open(tester, size: size);
        final navigation = switch (kind) {
          NavigationKind.bar => 0.0,
          NavigationKind.rail => AdaptiveScaffold.railWidth,
          NavigationKind.sidebar => AdaptiveScaffold.sidebarWidth,
        };
        final screen = tester.getRect(find.byType(ShellScreen).first);
        expect(screen.left, greaterThanOrEqualTo(navigation));
        expect(
          screen.width,
          moreOrLessEquals(
            math.min(AppBreakpoints.contentMaxWidth, size.width - navigation),
            epsilon: 1,
          ),
        );
        // The account, the switcher and "New task" are there exactly once.
        final sidebar = kind == NavigationKind.sidebar;
        expect(find.byType(ShellAvatarAction).evaluate().isEmpty, sidebar);
        expect(find.byType(FloatingActionButton).evaluate().isEmpty, sidebar);
        expect(find.byType(WorkspaceSwitcherButton), findsOneWidget);
        for (final label in ['Tasks', 'Inbox', 'Workspace', 'Today']) {
          await tester.ensureVisible(_destination(label));
          await tester.tap(_destination(label));
          await h.settle(tester);
          expectNoLayoutErrors(tester);
        }
      });

      for (final locale in [kEnglish, kArabic]) {
        testWidgets('$name fits at 200%: $locale', (tester) async {
          final h = await _open(
            tester,
            size: size,
            locale: locale,
            textScale: 2,
            unread: 120,
          );
          expectNoLayoutErrors(tester);
          for (final path in ['/tasks', '/inbox', '/workspace']) {
            h.router.go(path);
            await h.settle(tester);
            expectNoLayoutErrors(tester);
          }
        });
      }
    }

    for (final locale in [kEnglish, kArabic]) {
      testWidgets('a phone on its side keeps clear of the cutouts: $locale', (
        tester,
      ) async {
        tester.view
          ..padding = const FakeViewPadding(left: 47, right: 47, bottom: 21)
          ..viewPadding = const FakeViewPadding(
            left: 47,
            right: 47,
            bottom: 21,
          );
        const size = Size(844, 390);
        await _open(tester, size: size, locale: locale);
        const safe = Rect.fromLTRB(47, 0, 844 - 47, 390 - 21);
        final screen = tester.getRect(find.byType(ShellScreen).first);
        expect(screen.left, greaterThanOrEqualTo(safe.left));
        expect(screen.right, lessThanOrEqualTo(safe.right));
        expect(
          screen.width,
          closeTo(safe.width - AdaptiveScaffold.railWidth, 1),
        );
        final button = tester.getRect(find.byType(FloatingActionButton));
        expect(safe.contains(button.topLeft), isTrue);
        expect(safe.contains(button.bottomRight), isTrue);
      });
    }

    testWidgets('the keyboard changes neither the navigation nor its place', (
      tester,
    ) async {
      for (final size in [TestSizes.phone, TestSizes.tablet]) {
        await _open(tester, size: size);
        final before = _navigationWidth(tester);
        final kind = tester
            .element(find.byType(ShellScreen).first)
            .navigationKind;
        tester.view.viewInsets = const FakeViewPadding(bottom: 500);
        await tester.pump();
        expect(_navigationWidth(tester), before);
        expect(
          tester.element(find.byType(ShellScreen).first).navigationKind,
          kind,
        );
        expect(
          tester.getRect(find.byType(ShellScreen).first).bottom,
          lessThanOrEqualTo(size.height - 500),
        );
        expectNoLayoutErrors(tester);
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pump();
      }
    });
  });

  group('destinations', () {
    testWidgets('keep their state and their query', (tester) async {
      final h = await _open(tester, at: '/tasks?tab=done');
      final tasks = tester.state(find.byType(ShellScreen));

      await tester.tap(_destination('Inbox'));
      await h.settle(tester);
      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.byType(TasksScreen), findsNothing);

      await tester.tap(_destination('Tasks'));
      await h.settle(tester);
      expect(tester.state(find.byType(ShellScreen)), same(tasks));
      expect(h.location, '/tasks?tab=done');

      await tester.tap(_destination('Tasks'));
      await h.settle(tester);
      expect(h.location, '/tasks?tab=done');
    });

    testWidgets('Back returns to Today first', (tester) async {
      final h = await _open(tester, at: '/workspace');
      await tester.binding.handlePopRoute();
      await h.settle(tester);
      expect(h.location, '/today');
    });

    testWidgets('announce a second tap', (tester) async {
      final h = await _open(tester);
      final events = <ShellTab?>[];
      h.container.listen(
        shellTabReselectProvider,
        (_, event) => events.add(event?.tab),
      );
      await tester.tap(_destination('Inbox'));
      await h.settle(tester);
      expect(events, isEmpty);
      await tester.tap(_destination('Inbox'));
      await tester.tap(_destination('Inbox'));
      await h.settle(tester);
      expect(events, [ShellTab.inbox, ShellTab.inbox]);
    });

    testWidgets('Inbox carries the unread count', (tester) async {
      await _open(tester, unread: 7);
      expect(
        find.descendant(of: _destination('Inbox'), matching: find.text('7')),
        findsOneWidget,
      );
      expect(find.text('7'), findsOneWidget);
    });
  });

  group('new task', () {
    testWidgets('is offered on Today and Tasks', (tester) async {
      final h = await _open(tester, overrides: [_mayAdd]);
      for (final (label, shown) in [
        ('Tasks', true),
        ('Inbox', false),
        ('Workspace', false),
        ('Today', true),
      ]) {
        await tester.tap(_destination(label));
        await h.settle(tester);
        expect(
          find.byType(FloatingActionButton),
          shown ? findsOneWidget : findsNothing,
          reason: label,
        );
      }
      await tester.tap(find.byType(FloatingActionButton));
      await h.settle(tester);
      expect(_sheetTitle, findsOneWidget);
      expect(find.byType(TaskFormScreen), findsNothing);
    });

    testWidgets('goes on in the full form with what was typed', (tester) async {
      final h = await _open(tester, overrides: [_mayAdd]);
      await tester.tap(find.byType(FloatingActionButton));
      await h.settle(tester);
      await tester.enterText(_sheetTitle, 'Order paper');
      await tester.pump();
      await tester.tap(find.text('More options'));
      await h.settle(tester);
      expect(find.byType(TaskFormScreen), findsOneWidget);
      expect(find.text('More options'), findsNothing);
      expect(find.text('Order paper'), findsOneWidget);
    });

    testWidgets('leaves the sidebar in place elsewhere', (tester) async {
      final h = await _open(tester, size: TestSizes.desktop);
      final before = tester.getTopLeft(_destination('Today'));
      await tester.tap(_destination('Inbox'));
      await h.settle(tester);
      expect(find.text('New task').hitTestable(), findsNothing);
      expect(find.semantics.byLabel('New task'), findsNothing);
      expect(tester.getTopLeft(_destination('Today')), before);
    });

    testWidgets('needs the permission', (tester) async {
      await _open(tester, canAddTasks: false);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('names an account without a name by its email, whole', (
      tester,
    ) async {
      const email = '7.sara@example.com';
      await _open(
        tester,
        locale: kArabic,
        size: TestSizes.desktop,
        overrides: [
          shellAccountProvider.overrideWithValue((name: email, imageUrl: null)),
        ],
      );
      final text = tester.widget<Text>(find.text(email));
      expect(text.textDirection, TextDirection.ltr);
      expect(text.textAlign, TextAlign.right);
    });

    testWidgets('needs the permission in the sidebar', (tester) async {
      await _open(tester, canAddTasks: false, size: TestSizes.desktop);
      expect(find.text('New task'), findsNothing);
    });
  });

  group('the new task button', () {
    testWidgets('has the size and the corners of the identity', (tester) async {
      await _open(tester);
      final button = find.byType(FloatingActionButton);
      expect(tester.getSize(button), const Size.square(56));
      final surface = tester.widget<Material>(
        find.descendant(of: button, matching: find.byType(Material)).first,
      );
      expect(
        surface.shape,
        const RoundedRectangleBorder(borderRadius: AppShape.controlRadius),
      );
      expect(surface.elevation, 0);
      expect(surface.color, AppColors.light.textPrimary);
    });

    for (final (size, inset) in [
      (TestSizes.smallPhone, 0.0),
      (TestSizes.phone, 34.0),
      (_rail, 20.0),
    ]) {
      testWidgets('leaves the last task uncovered at ${size.width} dp', (
        tester,
      ) async {
        tester.view.padding = FakeViewPadding(bottom: inset);
        final h = await _open(
          tester,
          size: size,
          at: '/tasks',
          overrides: [
            myOpenTasksProvider('w1').overrideWith(
              (_) => Stream.value([
                for (var i = 0; i < 30; i++)
                  TaskModel(
                    id: 't$i',
                    workspaceId: 'w1',
                    title: 'Task $i',
                    description: '',
                    type: 'normal',
                    creatorId: 'u1',
                    assigneeId: 'u1',
                    workerId: 'u1',
                    status: 'assigned',
                    createdAt: DateTime(2026),
                  ),
              ]),
            ),
          ],
        );
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(ShellScreen), const Offset(0, -1000));
          await h.settle(tester);
        }
        final last = find.byType(TaskRow).last;
        expect(
          tester.getRect(last).bottom,
          lessThan(tester.getRect(find.byType(FloatingActionButton)).top),
        );
      });
    }
  });

  group('workspaces', () {
    testWidgets('loading shows a skeleton, with the way to the settings', (
      tester,
    ) async {
      final h = RouterHarness(user: TestUser());
      await h.pump(tester);
      expect(find.byType(TTSkeletonList), findsOneWidget);
      expect(find.byType(TodayScreen), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.byType(TTAvatar));
      await h.settle(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('a failure can be retried', (tester) async {
      final h = RouterHarness(user: TestUser());
      await h.pump(tester);
      h.workspaces.addError(Exception('offline'));
      await h.settle(tester);
      expect(find.byType(TTErrorState), findsOneWidget);

      final loads = h.workspaceLoads;
      await tester.tap(find.text('Try again'));
      await h.settle(tester);
      expect(h.workspaceLoads, greaterThan(loads));
      expect(find.byType(TTSkeletonList), findsOneWidget);

      await h.loadWorkspaces(tester);
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('the inbox does not wait for them', (tester) async {
      final h = RouterHarness(user: TestUser());
      await h.pump(tester, at: AppRoutes.inbox);
      expect(find.byType(InboxScreen), findsOneWidget);
    });
  });

  group('connection banner', () {
    testWidgets('appears offline and goes when the connection returns', (
      tester,
    ) async {
      final h = await _open(tester);
      expect(find.byType(TTBanner), findsNothing);
      h.container.read(networkStatusProvider.notifier).reportNetworkFailure();
      await h.settle(tester);
      expect(
        tester.widget<TTBanner>(find.byType(TTBanner)).tone,
        TTBannerTone.offline,
      );
      await tester.tap(find.text('Retry'));
      await h.settle(tester);
      expect(find.byType(TTBanner), findsNothing);
    });

    testWidgets('mentions syncing only when it takes long', (tester) async {
      final h = await _open(tester);
      final network = h.container.read(networkStatusProvider.notifier);
      network.markSyncing(true);
      await tester.pump(const Duration(seconds: 1));
      network.markSyncing(false);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(TTBanner), findsNothing);

      network.markSyncing(true);
      await tester.pump(ShellConnection.patience);
      await tester.pump();
      expect(find.text('Syncing local changes...'), findsOneWidget);
      network.markSyncing(false);
      await tester.pump();
      expect(find.byType(TTBanner), findsNothing);
    });
  });

  group('ShellScreen', () {
    Widget screen({
      Future<void> Function()? onRefresh,
      ScrollController? controller,
      int rows = 60,
    }) => ShellScreen(
      title: 'Title',
      onRefresh: onRefresh,
      controller: controller,
      slivers: [
        if (rows == 0)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: TTErrorState(message: 'Nothing', fill: true),
          )
        else
          SliverList.builder(
            itemCount: rows,
            itemBuilder: (_, i) => SizedBox(height: 48, child: Text('Row $i')),
          ),
      ],
    );

    testWidgets('leaves no gap without the workspace switcher', (tester) async {
      Future<double> firstRow({required bool switcher}) async {
        await tester.pumpApp(
          ShellScreen(
            title: 'Title',
            showWorkspaceSwitcher: switcher,
            slivers: const [SliverToBoxAdapter(child: Text('First'))],
          ),
          size: TestSizes.phone,
          overrides: [
            shellAccountProvider.overrideWithValue((name: 'S', imageUrl: null)),
            selectedWorkspaceProvider.overrideWithValue(kWorkspace),
          ],
        );
        return tester.getTopLeft(find.text('First')).dy;
      }

      await firstRow(switcher: true);
      final row = tester.getSize(find.byType(WorkspaceSwitcherButton)).height;
      final below = await firstRow(switcher: true);
      expect(row, greaterThan(0));
      expect(await firstRow(switcher: false), below - row);
      expect(find.byType(WorkspaceSwitcherButton), findsNothing);
    });

    testWidgets('refreshes on pull', (tester) async {
      var refreshes = 0;
      await tester.pumpApp(
        screen(onRefresh: () async => refreshes++, rows: 2),
        size: TestSizes.phone,
        overrides: [
          shellAccountProvider.overrideWithValue((name: 'S', imageUrl: null)),
          selectedWorkspaceProvider.overrideWithValue(null),
        ],
      );
      await tester.fling(find.text('Row 1'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(refreshes, 1);
    });

    testWidgets('does not scroll when an empty state fills it', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpApp(
        screen(controller: controller, rows: 0),
        size: TestSizes.phone,
        overrides: [
          shellAccountProvider.overrideWithValue((name: 'S', imageUrl: null)),
          selectedWorkspaceProvider.overrideWithValue(null),
        ],
      );
      expect(controller.position.maxScrollExtent, 0);
    });

    testWidgets('scrolls to the top when its destination is tapped again', (
      tester,
    ) async {
      final h = await _open(tester, size: const Size(412, 260));
      final scrollable = find
          .descendant(
            of: find.byType(ShellScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      await tester.tap(_destination('Today'));
      await h.settle(tester);
      expect(position.pixels, 0);
    });
  });

  testWidgets('LateWriteListener reports refused changes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: TTSnackbar.messengerKey,
        locale: kEnglish,
        supportedLocales: const [kEnglish, kArabic],
        localizationsDelegates: kAppLocalizationDelegates,
        builder: (_, child) => LateWriteListener(child: child!),
        home: const Scaffold(),
      ),
    );
    LateWriteErrors.report(
      LateWriteError(operation: 'task.submit', error: Exception()),
    );
    await tester.pump();
    await tester.pump(AppMotion.slow);
    expect(find.textContaining('was not saved'), findsOneWidget);
    TTSnackbar.messengerKey.currentState!.clearSnackBars();
    await tester.pumpAndSettle();

    LateWriteErrors.report(
      const LateWriteError(
        operation: 'session.unsynced',
        error: UnsyncedChangesDiscardedException(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('before you signed out'), findsOneWidget);
  });
}
