import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_text.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/invitation_row.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/motion/live_rows.dart';

import '../../../helpers/haptics.dart';
import 'auth_fixture.dart';

void main() {
  late AuthHarness h;
  setUp(() {
    h = AuthHarness();
    h.repository.currentUser = verifiedUser();
  });

  void invite() => h.invitations = () => Stream.value(kInvitations);

  Finder inRow(int row, String label) => find.descendant(
    of: find.byType(InvitationRow).at(row),
    matching: h.button(label),
  );
  TTButton button(WidgetTester tester, Finder finder) =>
      tester.widget<TTButton>(finder);

  /// Workspaces stay cached for some minutes.
  Future<void> stop(WidgetTester tester) async {
    h.container.dispose();
    await tester.pump(const Duration(minutes: 6));
  }

  testWidgets('without invitations, creating a workspace comes first', (
    tester,
  ) async {
    await h.pump(tester, '/start');
    expect(find.text('Welcome, Sara'), findsOneWidget);
    expect(find.text('Invitations'), findsNothing);
    expect(find.byType(TTBanner), findsNothing);
    final create = h.button('Create a workspace');
    expect(button(tester, create).variant, TTButtonVariant.primary);
    await h.tap(tester, 'Create a workspace');
    expect(find.text('new workspace'), findsOneWidget);
    expect(h.location, '/workspaces/new');
    await stop(tester);
  });

  testWidgets('lists the invitations, each busy on its own', (tester) async {
    invite();
    h.invitationRepository.holds['i1'] = Completer();
    await h.pump(tester, '/start');
    expect(find.text('Nile Studio'), findsOneWidget);
    expect(find.text('Invited by \u2068Omar Hassan\u2069'), findsOneWidget);
    expect(find.text('Role: \u2068Designer\u2069'), findsOneWidget);
    expect(find.text('Harbour Logistics'), findsOneWidget);
    expect(
      button(tester, h.button('Create a workspace')).variant,
      TTButtonVariant.secondary,
    );

    await tester.tap(inRow(0, 'Join'));
    await h.settle(tester);
    expect(h.invitationRepository.accepted, ['i1']);
    expect(button(tester, inRow(0, 'Join')).loading, isTrue);
    expect(button(tester, inRow(0, 'Decline')).onPressed, isNull);
    expect(button(tester, inRow(1, 'Join')).loading, isFalse);
    expect(button(tester, inRow(1, 'Decline')).onPressed, isNotNull);

    h.invitationRepository.holds['i1']!.complete();
    await h.settle(tester);
    expect(find.text('Invitation accepted'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('an invitation is read as one sentence, then its answers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    invite();
    await h.pump(tester, '/start');
    expect(
      find.bySemanticsLabel(
        'Invitation to \u2068Nile Studio\u2069 from \u2068Omar Hassan\u2069 as '
        '\u2068Designer\u2069',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Join Nile Studio'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Decline the invitation to Nile Studio'),
      findsOneWidget,
    );
    handle.dispose();
    await stop(tester);
  });

  testWidgets('a refused answer frees the row again', (tester) async {
    invite();
    final hold = h.invitationRepository.holds['i1'] = Completer();
    await h.pump(tester, '/start');
    await tester.tap(inRow(0, 'Join'));
    await h.settle(tester);
    hold.completeError(Exception('refused'));
    await h.settle(tester);
    expect(find.textContaining('Could not accept invitation'), findsOneWidget);
    expect(button(tester, inRow(0, 'Join')).loading, isFalse);
    expect(button(tester, inRow(0, 'Decline')).onPressed, isNotNull);
    await stop(tester);
  });

  testWidgets('declining asks first', (tester) async {
    invite();
    await h.pump(tester, '/start');
    await tester.tap(inRow(1, 'Decline'));
    await h.settle(tester);
    expect(find.text('Decline invitation?'), findsOneWidget);
    expect(h.invitationRepository.rejected, isEmpty);
    await tester.tap(h.button('Decline').last);
    await h.settle(tester);
    expect(h.invitationRepository.rejected, ['i2']);
    await stop(tester);
  });

  for (final reduced in [false, true]) {
    testWidgets('an answered invitation leaves its place, reduced motion: '
        '$reduced', (tester) async {
      final list = StreamController<List<PendingAssignmentModel>>();
      addTearDown(list.close);
      h.invitations = () => list.stream;
      final haptics = recordHaptics(tester);
      await h.pump(tester, '/start', reducedMotion: reduced);
      list.add(kInvitations);
      await tester.pump();
      await tester.pump();
      final full = tester.getSize(find.byType(LiveRow).first).height;
      expect(full, greaterThan(80), reason: 'the first ones do not grow in');
      await h.settle(tester);

      await tester.tap(inRow(0, 'Join'));
      await h.settle(tester);
      expect(haptics.where((h) => h != 'selectionClick'), [
        'successNotification',
      ]);
      list.add([kInvitations.last]);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final going = tester.getSize(find.byType(LiveRow).first).height;
      expect(going, reduced ? 0 : allOf(greaterThan(0), lessThan(full)));
      await h.settle(tester);
      expect(find.byType(InvitationRow), findsOneWidget);
      expect(find.text('Harbour Logistics'), findsOneWidget);
      await stop(tester);
    });
  }

  testWidgets('a deleted workspace can only be declined', (tester) async {
    invite();
    await h.pump(tester, '/start', workspaces: {'w2': kWorkspaces['w2']});
    expect(find.text('This workspace no longer exists.'), findsOneWidget);
    expect(inRow(0, 'Join'), findsNothing);
    expect(inRow(0, 'Decline'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a failure does not look like having none', (tester) async {
    h.invitations = () => Stream.error(Exception('offline'));
    await h.pump(tester, '/start');
    expect(find.text('Your invitations did not load.'), findsOneWidget);

    invite();
    await h.tap(tester, 'Try again');
    expect(find.byType(TTBanner), findsNothing);
    expect(find.byType(InvitationRow), findsNWidgets(2));
    await stop(tester);
  });

  testWidgets('shows that invitations are loading', (tester) async {
    h.invitations = () =>
        StreamController<List<PendingAssignmentModel>>().stream;
    await h.pump(tester, '/start');
    expect(find.byType(TTSkeletonList), findsOneWidget);
    await stop(tester);
  });

  testWidgets('signs out', (tester) async {
    await h.pump(tester, '/start');
    await h.tap(tester, 'Sign out');
    expect(h.transition.signedOut, 1);
    await stop(tester);
  });

  test('first names', () {
    expect(firstNameOf('Sara Ali'), 'Sara');
    expect(firstNameOf('  عبد الله حسن '), 'عبد الله');
    expect(firstNameOf('عبد'), 'عبد');
    expect(firstNameOf(' '), isNull);
    expect(firstNameOf(null), isNull);
  });
}
