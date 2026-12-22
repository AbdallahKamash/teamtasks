import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/view_models/auth_view_model.dart';
import 'package:teamtasks/ui/features/auth/view_models/forgot_password_view_model.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_actions.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_form.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_layout.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_navigation.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_notices.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_text.dart';

/// Asks for the address, then confirms the request in the same words whether
/// or not the address has an account.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with AuthNotices, AuthForm {
  late final _email = AuthFormField(
    AuthRules.email,
    text: ref.read(authViewModelProvider).email,
  );

  @override
  late final fields = {AuthField.email: _email};

  ForgotPasswordViewModel get _viewModel =>
      ref.read(forgotPasswordViewModelProvider.notifier);

  void _submit() => submit(() => _viewModel.submit(_email.text));

  Future<void> _resend() async {
    showNotice(null);
    final result = await _viewModel.resend();
    if (!mounted) return;
    if (result.ok) {
      TTSnackbar.success(context, context.l10n.onbResentNotice);
    } else {
      showNotice(result.feedback);
    }
  }

  void _startOver() {
    showNotice(null);
    _viewModel.startOver();
  }

  void _leave() => leaveAuthScreen(context, fallback: AppRoutes.signIn);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (sentTo, loading) = ref.watch(
      forgotPasswordViewModelProvider.select((ui) => (ui.sentTo, ui.isLoading)),
    );
    if (sentTo != null) {
      return AuthLayout(
        key: const ValueKey('sent'),
        title: l10n.verifyEmailTitle,
        message: l10n.onbResetSentMessage(ltrIsolate(sentTo)),
        backTo: AppRoutes.signIn,
        notice: noticeBanner,
        children: [
          TTButton(
            label: l10n.forgotPasswordBackToLogin,
            size: TTButtonSize.lg,
            expand: true,
            onPressed: _leave,
          ),
          const SizedBox(height: AppSpace.x3),
          AuthResend(
            label: l10n.onbResendLink,
            secondsLeft: forgotPasswordViewModelProvider.select(
              (ui) => ui.resendSeconds,
            ),
            loading: loading,
            onPressed: _resend,
          ),
          const SizedBox(height: AppSpace.x4),
          AuthLink(
            label: l10n.onbUseOtherEmail,
            onPressed: loading ? null : _startOver,
          ),
        ],
      );
    }

    return AuthLayout(
      key: const ValueKey('form'),
      title: l10n.forgotPasswordTitle,
      message: l10n.forgotPasswordSubtitle,
      backTo: AppRoutes.signIn,
      notice: noticeBanner,
      children: [
        TTTextField(
          label: l10n.authFieldEmail,
          controller: _email.controller,
          focusNode: _email.focus,
          errorText: _email.error(context),
          enabled: !loading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpace.x6),
        TTButton(
          label: l10n.forgotPasswordSendButton,
          size: TTButtonSize.lg,
          expand: true,
          loading: loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
