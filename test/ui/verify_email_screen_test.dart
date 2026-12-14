import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/screens/auth/verify_email_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/auth/view_models/verify_email_view_model.dart';

/// Fixed state, no timers or Firebase; records sign-out requests.
class _StubVerifyEmailViewModel extends VerifyEmailViewModel {
  _StubVerifyEmailViewModel(this._onSignOut);

  final void Function() _onSignOut;

  @override
  VerifyEmailUiState build() =>
      const VerifyEmailUiState(canResend: true, email: 'sam@team.com');

  @override
  Future<void> leaveAndSignOut() async => _onSignOut();
}

void main() {
  testWidgets('the leave button says it signs out, and signs out when tapped', (
    tester,
  ) async {
    var signOutCalls = 0;
    final vm = _StubVerifyEmailViewModel(() => signOutCalls++);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailViewModelProvider.overrideWith(() => vm),
          authStateProvider.overrideWith((_) => Stream.value(null)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.light,
          home: const VerifyEmailScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // It must not be labelled "Back": it ends the session.
    expect(find.widgetWithText(TextButton, 'Back'), findsNothing);
    final leave = find.text('Sign out and use another email');
    expect(leave, findsOneWidget);

    await tester.ensureVisible(leave);
    await tester.tap(leave);
    await tester.pump();
    expect(signOutCalls, 1);
  });
}
