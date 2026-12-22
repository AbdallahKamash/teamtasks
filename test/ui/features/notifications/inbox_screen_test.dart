import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_notification_row.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/motion/live_rows.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

import '../../../helpers/haptics.dart';
import '../../../helpers/pump_app.dart';
import '../workspace/tough_looks.dart';
import 'inbox_harness.dart';

InboxHarness _twoInvitations() => InboxHarness(
  invitations: [invitation('a'), invitation('b')],
  invited: {'a': workspace('a', 'Alpha'), 'b': workspace('b', 'Beta')},
);

TTButton _button(WidgetTester tester, String semanticLabel) => tester.widget(
  find.byWidgetPredicate(
    (w) => w is TTButton && w.semanticLabel == semanticLabel,
  ),
);

Finder _action(String semanticLabel) => find.byWidgetPredicate(
  (w) => w is TTButton && w.semanticLabel == semanticLabel,
);

bool _canMarkAll(WidgetTester tester) =>
    tester
        .widget<TTIconButton>(
          find.byWidgetPredicate(
            (w) => w is TTIconButton && w.label == 'Mark all as read',
          ),
        )
        .onPressed !=
    null;

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text).first).dy;

void main() {
  group('invitations', () {
    testWidgets('come first, newest on top', (tester) async {
      final h = sampleInbox();
      await h.pump(tester);
      expect(
        find.text('\u2068Omar Nabil\u2069 invited you as \u2068Designer\u2069'),
        findsOneWidget,
      );
      expect(find.text('5 unread'), findsOneWidget);
      expect(
        _top(tester, 'North Gallery'),
        lessThan(_top(tester, 'This invitation is no longer valid')),
      );
      expect(
        _top(tester, 'This invitation is no longer valid'),
        lessThan(_top(tester, 'Today')),
      );
    });

    testWidgets('are busy one by one', (tester) async {
      final h = _twoInvitations();
      h.invitationRepo
        ..answer = Completer()
        ..removesAtOnce = false;
      await h.pump(tester);

      await h.tap(tester, _action('Join Alpha'));
      expect(_button(tester, 'Join Alpha').loading, isTrue);
      expect(
        _button(tester, 'Decline the invitation to Alpha').onPressed,
        isNull,
      );
      expect(_button(tester, 'Join Beta').loading, isFalse);
      expect(_button(tester, 'Join Beta').onPressed, isNotNull);

      h.invitationRepo.answer!.complete();
      await h.settle(tester);
      expect(find.text('Alpha'), findsNothing);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('joining reports and opens the workspace, although the row '
        'goes before the server answers', (tester) async {
      final h = _twoInvitations();
      h.invitationRepo.answer = Completer();
      await h.pump(tester);

      await h.tap(tester, _action('Join Alpha'));
      expect(find.text('Alpha'), findsNothing);
      expect(find.text('You joined Alpha'), findsNothing);

      h.invitationRepo.answer!.complete();
      await h.settle(tester);
      expect(h.invitationRepo.accepted, ['invite_a']);
      expect(find.text('You joined Alpha'), findsOneWidget);
      expect(h.selectedWorkspace, 'w1');

      await h.tap(tester, find.text('Open'));
      expect(h.selectedWorkspace, 'a');
      expect(h.location, '/today');
    });

    testWidgets('a failed answer says so and can be repeated', (tester) async {
      final h = _twoInvitations();
      h.invitationRepo.error = Exception('no');
      await h.pump(tester);
      await h.tap(tester, _action('Join Alpha'));
      expect(find.textContaining('Could not accept invitation'), findsOne);
      expect(_button(tester, 'Join Alpha').onPressed, isNotNull);
    });

    testWidgets('declining asks first', (tester) async {
      final h = _twoInvitations();
      await h.pump(tester);

      await h.tap(tester, _action('Decline the invitation to Alpha'));
      await h.tap(tester, find.text('Cancel'));
      expect(h.invitationRepo.rejected, isEmpty);

      await h.tap(tester, _action('Decline the invitation to Alpha'));
      expect(find.text('Decline invitation?'), findsOneWidget);
      await h.tap(tester, find.text('Decline').last);
      expect(h.invitationRepo.rejected, ['invite_a']);
      expect(find.text('Invitation declined'), findsOneWidget);
    });

    for (final (name, outcome) in [
      ('gone', null),
      (
        'closed',
        FirebaseException(plugin: 'firestore', code: 'permission-denied'),
      ),
    ]) {
      testWidgets('to a workspace that is $name can only be removed', (
        tester,
      ) async {
        final h = InboxHarness(
          invitations: [invitation('a'), invitation('b')],
          invited: {'a': outcome, 'b': workspace('b', 'Beta')},
        );
        await h.pump(tester);
        expect(find.text('This invitation is no longer valid'), findsOneWidget);
        expect(find.text('Join'), findsOneWidget);

        await h.tap(tester, find.text('Remove'));
        expect(h.invitationRepo.rejected, ['invite_a']);
        expect(find.text('Invitation removed'), findsOneWidget);
        expect(find.text('Beta'), findsOneWidget);
      });
    }

    testWidgets('a lost connection does not make one invalid', (tester) async {
      final h = InboxHarness(
        invitations: [invitation('a')],
        invited: {'a': TimeoutException('slow')},
      );
      await h.pump(tester);
      expect(find.text('This invitation is no longer valid'), findsNothing);
      expect(find.text('Remove'), findsNothing);

      h.invited['a'] = workspace('a', 'Alpha');
      await h.tap(tester, find.text('Retry'));
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Join'), findsOneWidget);
    });
  });

  group('notifications', () {
    testWidgets('are split at midnight, not after 24 hours', (tester) async {
      final h = InboxHarness(
        now: DateTime(2026, 12, 22, 0, 30),
        notifications: [
          notification('n1', at: DateTime(2026, 12, 22, 0, 10), title: 'After'),
          notification(
            'n2',
            at: DateTime(2026, 12, 21, 23, 50),
            title: 'Before',
          ),
        ],
      );
      await h.pump(tester);
      final order = ['Today', 'After', 'Earlier', 'Before'];
      final tops = [for (final text in order) _top(tester, text)];
      expect(tops, [...tops]..sort());
      expect(find.text('20 min'), findsOneWidget);
      expect(find.text('40 min'), findsOneWidget);
    });

    testWidgets('unread is a dot, a weight and a word', (tester) async {
      final handle = tester.ensureSemantics();
      final h = InboxHarness(
        notifications: [
          notification('n1', title: 'Fresh'),
          notification('n2', title: 'Known', read: true),
        ],
      );
      await h.pump(tester);
      expect(find.byType(InboxUnreadDot), findsOneWidget);
      expect(tester.getSize(find.byType(InboxUnreadDot)), const Size(8, 8));
      expect(
        tester.getTopLeft(find.text('Fresh')).dx,
        tester.getTopLeft(find.text('Known')).dx,
      );
      expect(
        tester.widget<Text>(find.text('Fresh')).style!.fontWeight,
        FontWeight.w600,
      );
      expect(
        tester.widget<Text>(find.text('Known')).style!.fontWeight,
        FontWeight.w400,
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Unread\. Fresh\. .*December 22, 2026.*\.$'),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp(r'^Known\. ')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('open their task without switching the workspace', (
      tester,
    ) async {
      final h = InboxHarness(
        notifications: [notification('n1', workspaceId: 'w2')],
        workspaces: [workspace('w1', 'Studio'), workspace('w2', 'Field team')],
      );
      await h.pump(tester);
      expect(find.text('Field team'), findsOneWidget);

      await h.tap(tester, find.text('New task'));
      expect(h.location, '/tasks/task1');
      expect(h.notificationRepo.marked, ['n1']);
      expect(h.selectedWorkspace, 'w1');
    });

    testWidgets('without a task are only marked read', (tester) async {
      final h = InboxHarness(
        notifications: [notification('n1', title: 'News', relatedId: null)],
      );
      await h.pump(tester);
      await h.tap(tester, find.text('News'));
      expect(h.location, '/inbox');
      expect(h.notificationRepo.marked, ['n1']);
      expect(find.byType(InboxUnreadDot), findsNothing);
      expect(find.text('All caught up'), findsOneWidget);
    });

    testWidgets('the workspace is named only when there are several', (
      tester,
    ) async {
      final h = InboxHarness(
        notifications: [notification('n1')],
        workspaces: [workspace('w1', 'Workshop')],
      );
      await h.pump(tester);
      expect(
        find.descendant(
          of: find.byType(InboxNotificationRow),
          matching: find.text('Workshop'),
        ),
        findsNothing,
      );
    });

    for (final locale in [kEnglish, kArabic]) {
      testWidgets('a long swipe forward marks read: $locale', (tester) async {
        final h = InboxHarness(
          notifications: [notification('n1', title: 'News')],
        );
        await h.pump(tester, locale: locale);
        final forward = locale == kArabic ? -1.0 : 1.0;

        await tester.drag(find.text('News'), Offset(90 * forward, 0));
        await h.settle(tester);
        await tester.drag(find.text('News'), Offset(-250 * forward, 0));
        await h.settle(tester);
        expect(h.notificationRepo.marked, isEmpty);

        await tester.drag(find.text('News'), Offset(250 * forward, 0));
        await h.settle(tester);
        expect(h.notificationRepo.marked, ['n1']);
        expect(h.location, '/inbox');
      });
    }

    testWidgets('a long press and an accessibility action mark read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final h = InboxHarness(
        notifications: [
          notification('n1', title: 'First'),
          notification('n2', title: 'Second'),
        ],
      );
      await h.pump(tester);
      await tester.longPress(find.text('First'));
      await h.settle(tester);
      await h.tap(tester, find.text('Mark as read'));
      expect(h.notificationRepo.marked, ['n1']);

      tester.semantics.customAction(
        // The row's merged node, not one of its parts.
        find.semantics.byPredicate((node) {
          final data = node.getSemanticsData();
          return data.label.startsWith('Unread. Second.') &&
              data.hasAction(SemanticsAction.customAction);
        }),
        const CustomSemanticsAction(label: 'Mark as read'),
      );
      await h.settle(tester);
      expect(h.notificationRepo.marked, ['n1', 'n2']);
      handle.dispose();
    });

    testWidgets('a failure to mark one read is told', (tester) async {
      final h = InboxHarness(notifications: [notification('n1')]);
      h.notificationRepo.error = Exception('no');
      await h.pump(tester, size: TestSizes.desktop);
      await h.tap(
        tester,
        find.descendant(
          of: find.byType(InboxNotificationRow),
          matching: find.byType(TTIconButton),
        ),
      );
      expect(
        find.textContaining('Could not update notifications'),
        findsOneWidget,
      );
      expect(find.byType(InboxUnreadDot), findsOneWidget);
    });

    testWidgets('mark all read, which invitations do not enable', (
      tester,
    ) async {
      final h = InboxHarness(
        invitations: [invitation('a')],
        invited: {'a': workspace('a', 'Alpha')},
        notifications: [notification('n1'), notification('n2')],
      );
      await h.pump(tester);
      expect(find.text('3 unread'), findsOneWidget);
      await h.tap(tester, find.byIcon(AppIcons.check));
      expect(h.notificationRepo.markedAll, 1);
      expect(h.notificationRepo.marked, isEmpty);
      expect(find.byType(InboxUnreadDot), findsNothing);
      expect(find.text('1 unread'), findsOneWidget);
      expect(_canMarkAll(tester), isFalse);
    });

    testWidgets('say when older ones are left out', (tester) async {
      const limit = NotificationRepository.defaultLimit;
      final h = InboxHarness(
        notifications: [
          for (var i = 0; i < limit; i++) notification('n$i', read: true),
        ],
      );
      await h.pump(tester);
      await tester.scrollUntilVisible(
        find.text('Showing the latest $limit'),
        900,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Showing the latest $limit'), findsOneWidget);
    });
  });

  group('motion', () {
    double height(WidgetTester tester, String title) => tester
        .getSize(
          find.ancestor(of: find.text(title), matching: find.byType(LiveRow)),
        )
        .height;

    for (final reduced in [false, true]) {
      testWidgets('one that arrives grows in on its own, reduced motion: '
          '$reduced', (tester) async {
        final known = notification('n1', title: 'Known');
        final h = InboxHarness(notifications: null);
        await h.pump(tester, reducedMotion: reduced);
        h.notificationList.set([known]);
        await tester.pump();
        await tester.pump();
        final full = height(tester, 'Known');
        expect(full, greaterThan(50), reason: 'the first load stands still');
        await h.settle(tester);

        h.notificationList.set([
          notification('n2', title: 'New', at: kNow),
          known,
        ]);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        expect(
          height(tester, 'New'),
          reduced ? full : allOf(greaterThan(0), lessThan(full)),
        );
        expect(height(tester, 'Known'), full);
        await h.settle(tester);
        expect(height(tester, 'New'), full);
      });
    }

    testWidgets('one the user answers goes at once, one taken back shrinks', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      final h = InboxHarness(
        invitations: [invitation('a'), invitation('b'), invitation('c')],
        invited: {
          'a': workspace('a', 'Alpha'),
          'b': workspace('b', 'Beta'),
          'c': workspace('c', 'Gamma'),
        },
      );
      await h.pump(tester);
      await tester.tap(find.widgetWithText(TTButton, 'Join').first);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text('Alpha'), findsNothing);
      await h.settle(tester);
      expect(haptics, ['selectionClick', 'successNotification']);

      final full = height(tester, 'Beta');
      h.invitationList.set([invitation('c')]);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(height(tester, 'Beta'), allOf(greaterThan(0), lessThan(full)));
      await h.settle(tester);
      expect(find.text('Beta'), findsNothing);
      expect(find.text('Gamma'), findsOneWidget);
    });

    testWidgets('the dot fades without moving the text', (tester) async {
      final h = InboxHarness(notifications: [notification('n1', title: 'A')]);
      await h.pump(tester);
      final place = tester.getTopLeft(find.text('A'));
      h.notificationList.set([notification('n1', title: 'A', read: true)]);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.byType(InboxUnreadDot), findsOneWidget);
      expect(tester.getTopLeft(find.text('A')), place);
      await h.settle(tester);
      expect(find.byType(InboxUnreadDot), findsNothing);
      expect(tester.getTopLeft(find.text('A')), place);
    });
  });

  testWidgets('does not name one workspace: it spans all of them', (
    tester,
  ) async {
    final h = InboxHarness(workspaces: [workspace('w1', 'Workshop')]);
    await h.pump(tester);
    expect(find.byType(WorkspaceSwitcherButton), findsNothing);
  });

  testWidgets('reads an invitation as one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    final h = InboxHarness(
      invitations: [invitation('a')],
      invited: {'a': workspace('a', 'Alpha')},
    );
    await h.pump(tester);
    expect(
      find.bySemanticsLabel(
        RegExp(
          '^Invitation to \u2068Alpha\u2069 from \u2068Omar Nabil\u2069 as '
          '\u2068Designer\u2069\\. December 22, 2026',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a wide row is one node with the same action', (tester) async {
    final handle = tester.ensureSemantics();
    final h = InboxHarness(notifications: [notification('n1', title: 'News')]);
    await h.pump(tester, size: TestSizes.desktop);
    tester.semantics.customAction(
      find.semantics.byPredicate(
        (node) =>
            node.getSemanticsData().label.startsWith('Unread. News.') &&
            node.getSemanticsData().hasAction(SemanticsAction.customAction),
      ),
      const CustomSemanticsAction(label: 'Mark as read'),
    );
    await h.settle(tester);
    expect(h.notificationRepo.marked, ['n1']);
    handle.dispose();
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final h = InboxHarness(invitations: null, notifications: null);
      await h.pump(tester);
      expect(find.byType(TTSkeletonList), findsOneWidget);
      expect(find.text('All caught up'), findsNothing);
    });

    testWidgets('half loaded is not empty', (tester) async {
      final h = InboxHarness(notifications: null);
      await h.pump(tester);
      expect(find.byType(TTSkeletonList), findsOneWidget);
      expect(find.byType(TTEmptyState), findsNothing);
      expect(find.text('All caught up'), findsNothing);
    });

    testWidgets('empty', (tester) async {
      final h = InboxHarness();
      await h.pump(tester);
      expect(find.text('Nothing new'), findsOneWidget);
      expect(find.text('All caught up'), findsOneWidget);
      expect(_canMarkAll(tester), isFalse);
    });

    testWidgets('notifications failed: the invitations stay', (tester) async {
      final h = _twoInvitations();
      h.notificationList.error = Exception('no');
      await h.pump(tester);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Notifications did not load'), findsOneWidget);
      expect(find.textContaining('unread'), findsNothing);

      h.notificationList
        ..error = null
        ..items = [notification('n1')];
      await h.tap(tester, find.text('Retry'));
      expect(find.text('New task'), findsOneWidget);
      expect(find.text('Notifications did not load'), findsNothing);
      expect(h.invitationList.loads, 1);
    });

    testWidgets('invitations failed: the notifications stay', (tester) async {
      final h = InboxHarness(notifications: [notification('n1')]);
      h.invitationList.error = Exception('no');
      await h.pump(tester);
      expect(find.text('New task'), findsOneWidget);
      expect(find.text('Invitations did not load'), findsOneWidget);
      await h.tap(tester, find.text('Retry'));
      expect(h.invitationList.loads, 2);
      expect(h.notificationList.loads, 1);
    });

    testWidgets('one failed and the other empty is not empty', (tester) async {
      final h = InboxHarness();
      h.notificationList.error = Exception('no');
      await h.pump(tester);
      expect(find.byType(TTEmptyState), findsNothing);
      expect(find.text('Notifications did not load'), findsOneWidget);
    });

    testWidgets('all failed, then retried', (tester) async {
      final h = InboxHarness();
      h.notificationList.error = Exception('no');
      h.invitationList.error = Exception('no');
      await h.pump(tester);
      expect(find.byType(TTErrorState), findsOneWidget);

      h.notificationList.error = null;
      h.invitationList.error = null;
      await h.tap(tester, find.text('Try again'));
      expect(find.text('Nothing new'), findsOneWidget);
    });

    testWidgets('pulling down loads everything again', (tester) async {
      final h = InboxHarness(notifications: [notification('n1')]);
      await h.pump(tester);
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await h.settle(tester);
      expect(h.notificationList.loads, 2);
      expect(h.invitationList.loads, 2);
      expect(find.text('New task'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final look in kToughLooks) {
      testWidgets('${look.name}, with one half failed', (tester) async {
        final h = sampleInbox(arabic: look.locale == kArabic);
        await h.pump(
          tester,
          locale: look.locale,
          size: look.size,
          textScale: look.scale,
        );
        h.invitationList.error = Exception('no');
        h.container.invalidate(pendingAssignmentsProvider);
        await h.settle(tester);
        for (var i = 0; i < 8; i++) {
          expectNoLayoutErrors(tester);
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -300),
          );
          await h.settle(tester);
        }
        expectNoLayoutErrors(tester);
      });
    }

    for (final c in kThemeMatrix) {
      testWidgets('${c.name} meets the guidelines', (tester) async {
        final h = sampleInbox(arabic: c.locale == kArabic);
        await h.pump(tester, locale: c.locale, brightness: c.brightness);
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }

    testWidgets('fits Arabic at 200% on a small phone', (tester) async {
      final h = sampleInbox(arabic: true);
      await h.pump(
        tester,
        locale: kArabic,
        size: TestSizes.smallPhone,
        textScale: 2,
      );
      for (var i = 0; i < 8; i++) {
        expectNoLayoutErrors(tester);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
        await h.settle(tester);
      }
      expectNoLayoutErrors(tester);
    });

    testWidgets('keeps a reading width at the start edge of a desktop', (
      tester,
    ) async {
      for (final locale in [kEnglish, kArabic]) {
        final h = sampleInbox();
        await h.pump(tester, locale: locale, size: TestSizes.desktop);
        expectNoLayoutErrors(tester);
        final row = tester.getRect(find.byType(InboxNotificationRow).first);
        expect(row.width, AppBreakpoints.readingMaxWidth);
        expect(
          locale == kArabic ? row.right : row.left,
          locale == kArabic ? TestSizes.desktop.width : 0,
        );
        await expectMeetsA11yGuidelines(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
