import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/my_textfield.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/language_toggle_button.dart';
import 'package:teamtasks/ui/features/auth/view_models/forgot_password_view_model.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _emailFocus = FocusNode();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final result = await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .submit(_emailCtrl.text);
    showFeedbackToast(result.feedback);
    if (!mounted) return;
    if (result.ok) {
      unawaited(AppHaptics.medium());
      context.pop();
    } else {
      unawaited(AppHaptics.light());
      _emailFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ui = ref.watch(forgotPasswordViewModelProvider);
    final vm = ref.read(forgotPasswordViewModelProvider.notifier);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.forgotPasswordTitle,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.forgotPasswordSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: semantic.textMuted,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 28),
        MyTextField(
          hintText: l10n.authEmailHint,
          fieldType: .email,
          controller: _emailCtrl,
          focusNode: _emailFocus,
          autofocus: true,
          autofillHints: const [AutofillHints.email],
          hasError: ui.emailError,
          errorTick: ui.errorTick,
          onChanged: (_) => vm.clearError(),
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        AppPrimaryButton(
          label: l10n.forgotPasswordSendButton,
          isLoading: ui.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 24),
        Center(
          child: GestureDetector(
            onTap: ui.isLoading ? null : () => context.pop(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                l10n.forgotPasswordBackToLogin,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: Center(child: LanguageToggleButton()),
          ),
        ],
      ),
      body: Container(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              reverse: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
