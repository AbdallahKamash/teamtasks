import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart' show debugOnRebuildDirtyWidget;
import 'package:flutter_riverpod/flutter_riverpod.dart' show Consumer;
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/auth/views/verify_email_screen.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_actions.dart';

import '../../../helpers/pump_app.dart';
import 'auth_fixture.dart';

void main() {
  late AuthHarness h;
  setUp(() {
    h = AuthHarness();
    h.repository.currentUser = unverifiedUser();
  });

  /// The view model checks every few seconds until it is disposed.
  Future<void> stop(WidgetTester tester) async {
    h.container.dispose();
    await tester.pump(const Duration(seconds: 10));
  }

  bool canResend(WidgetTester tester) =>
      tester.widget<TTButton>(h.button('Resend email')).onPressed != null;

  testWidgets('names the address, left-to-right in Arabic too', (tester) async {
    await h.pump(tester, '/verify', locale: kArabic);
    expect(find.textContaining('\u2066sara@example.com\u2069'), findsOneWidget);
    expect(h.repository.verificationsSent, 1);
    await stop(tester);
  });

  testWidgets('continues by itself once verified', (tester) async {
    await h.pump(tester, '/verify');
    await tester.pump(const Duration(seconds: 4));
    expect(h.transition.entered, 0);
    expect(find.byType(TTBanner), findsNothing, reason: 'a silent check');

    h.repository.currentUser!.verifiedOnServer = true;
    await tester.pump(const Duration(seconds: 3));
    await h.settle(tester);
    expect(h.transition.entered, 1);
    await stop(tester);
  });

  testWidgets('says so when continuing too early', (tester) async {
    await h.pump(tester, '/verify');
    await h.tap(tester, h.l10n.onbVerifyContinue);
    final banner = tester.widget<TTBanner>(find.byType(TTBanner));
    expect(banner.tone, TTBannerTone.info);
    expect(banner.message, contains('Not verified yet'));

    // It is in the language it was said in, so it goes with it.
    await h.tap(tester, 'العربية');
    expect(find.byType(TTBanner), findsNothing);
    await stop(tester);
  });

  testWidgets('answers a tap during an automatic check', (tester) async {
    final hold = h.repository.holdCheck = Completer();
    await h.pump(tester, '/verify');
    await tester.pump(const Duration(seconds: 3));
    await h.tap(tester, h.l10n.onbVerifyContinue);
    bool checking() =>
        tester.widget<TTButton>(h.button(h.l10n.onbVerifyContinue)).loading;
    expect(checking(), isTrue);
    hold.complete();
    await h.settle(tester);
    expect(checking(), isFalse);
    expect(find.byType(TTBanner), findsOneWidget);
    await stop(tester);
  });

  testWidgets('counts down to resending', (tester) async {
    final now = DateTime(2026, 3, 4, 9);
    await h.pump(
      tester,
      '/verify',
      prefs: {
        SharedPrefKeys.verifyLastSentFor('u1'): now
            .subtract(const Duration(seconds: 110))
            .millisecondsSinceEpoch,
      },
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    expect(h.repository.verificationsSent, 0);
    expect(canResend(tester), isFalse);
    expect(find.textContaining('You can resend in'), findsOneWidget);
    for (var i = 0; i < 11; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(canResend(tester), isTrue);

    await h.tap(tester, 'Resend email');
    expect(h.repository.verificationsSent, 1);
    expect(canResend(tester), isFalse);
    expect(find.text('Verification resent'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('the countdown moves nothing and draws only its own line', (
    tester,
  ) async {
    final now = DateTime(2026, 3, 4, 9);
    await h.pump(
      tester,
      '/verify',
      prefs: {
        SharedPrefKeys.verifyLastSentFor('u1'): now
            .subtract(const Duration(seconds: 55))
            .millisecondsSinceEpoch,
      },
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    final line = find.textContaining('You can resend in');
    final below = find.text('Use another account');
    final width = tester.getSize(line).width;
    final position = tester.getTopLeft(below);

    final rebuilt = <Type>{};
    debugOnRebuildDirtyWidget = (element, _) =>
        rebuilt.add(element.widget.runtimeType);
    await tester.pump(const Duration(seconds: 1));
    debugOnRebuildDirtyWidget = null;
    expect(rebuilt, contains(Consumer));
    expect(rebuilt, isNot(contains(AuthResend)));
    expect(rebuilt, isNot(contains(VerifyEmailScreen)));

    for (var i = 0; i < 70; i++) {
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getSize(line).width, moreOrLessEquals(width, epsilon: 0.1));
      expect(tester.getTopLeft(below), position);
    }
    expect(canResend(tester), isTrue);
    expect(line.hitTestable(), findsNothing);
    await stop(tester);
  });

  testWidgets('a first email that failed is reported and can be sent again', (
    tester,
  ) async {
    h.repository.error = FirebaseAuthException(code: 'network-request-failed');
    await h.pump(tester, '/verify');
    expect(
      tester.widget<TTBanner>(find.byType(TTBanner)).message,
      contains('No connection'),
    );
    expect(canResend(tester), isTrue);
    await stop(tester);
  });

  testWidgets('another account signs out', (tester) async {
    await h.pump(tester, '/verify');
    await h.tap(tester, 'Use another account');
    expect(h.transition.signedOut, 1);
    await stop(tester);
  });

  testWidgets('system back signs out', (tester) async {
    await h.pump(tester, '/verify');
    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(h.transition.signedOut, 1);
    await stop(tester);
  });
}
