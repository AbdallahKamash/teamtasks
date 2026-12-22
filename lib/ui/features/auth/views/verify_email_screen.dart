import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/auth/view_models/verify_email_view_model.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_actions.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_layout.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_notices.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_text.dart';

/// Waits for the email address to be confirmed. The view model checks by
/// itself and enters the app once it is.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with AuthNotices {
  VerifyEmailViewModel get _viewModel =>
      ref.read(verifyEmailViewModelProvider.notifier);

  void _onFeedback(ActionFeedback? feedback) {
    if (feedback?.tone == FeedbackTone.success) {
      showNotice(null);
      showFeedbackSnack(feedback);
    } else {
      showNotice(feedback);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (email, checking) = ref.watch(
      verifyEmailViewModelProvider.select((ui) => (ui.email, ui.isChecking)),
    );
    ref.listen(
      verifyEmailViewModelProvider.select((ui) => ui.feedback),
      (_, feedback) => _onFeedback(feedback),
    );

    return PopScope(
      // There is nothing before this but signing in as somebody else.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_viewModel.leaveAndSignOut());
      },
      child: AuthLayout(
        title: l10n.verifyEmailTitle,
        message: email.isEmpty
            ? l10n.verifyEmailInboxFallback
            : l10n.onbVerifyMessage(ltrIsolate(email)),
        notice: noticeBanner,
        children: [
          Text(l10n.onbVerifyAuto, style: context.type.body),
          const SizedBox(height: AppSpace.x6),
          TTButton(
            label: l10n.onbVerifyContinue,
            size: TTButtonSize.lg,
            expand: true,
            loading: checking,
            onPressed: () => unawaited(_viewModel.checkVerified()),
          ),
          const SizedBox(height: AppSpace.x3),
          AuthResend(
            label: l10n.verifyEmailResend,
            secondsLeft: verifyEmailViewModelProvider.select(
              (ui) => ui.canResend ? 0 : ui.timerSeconds,
            ),
            onPressed: () => unawaited(_viewModel.resendEmail()),
          ),
          const SizedBox(height: AppSpace.x6),
          Text(l10n.onbVerifySpam, style: context.type.label),
          const SizedBox(height: AppSpace.x2),
          AuthLink(
            label: l10n.onbUseOtherAccount,
            onPressed: () => unawaited(_viewModel.leaveAndSignOut()),
          ),
        ],
      ),
    );
  }
}
