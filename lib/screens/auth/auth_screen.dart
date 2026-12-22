import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/my_textfield.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/language_toggle_button.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/auth/view_models/auth_view_model.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _displayNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  final _displayNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _displayNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  FocusNode _focusFor(AuthField field) => switch (field) {
    AuthField.name => _displayNameFocus,
    AuthField.email => _emailFocus,
    AuthField.password => _passwordFocus,
    AuthField.confirmPassword => _confirmPasswordFocus,
  };

  Future<void> _submit() async {
    final vm = ref.read(authViewModelProvider.notifier);
    final isSignup = ref.read(authViewModelProvider).isSignup;
    final ActionResult<AuthField> result;
    if (isSignup) {
      result = await vm.submitSignUp(
        displayName: _displayNameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        confirmPassword: _confirmPasswordCtrl.text,
      );
    } else {
      result = await vm.submitLogin(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    }
    showFeedbackToast(result.feedback);
    if (!mounted) return;
    final focusField = result.value;
    if (focusField != null) {
      unawaited(AppHaptics.light());
      _focusFor(focusField).requestFocus();
    } else {
      unawaited(AppHaptics.medium());
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ui = ref.watch(authViewModelProvider);
    final vm = ref.read(authViewModelProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final reduce = MediaQuery.disableAnimationsOf(context);

    final nameField = ui.isSignup
        ? MyTextField(
            hintText: l10n.authFullNameHint,
            controller: _displayNameCtrl,
            hasError: ui.fieldErrors.contains(AuthField.name),
            errorTick: ui.errorTick,
            onChanged: (_) => vm.clearFieldError(AuthField.name),
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _emailFocus.requestFocus(),
            focusNode: _displayNameFocus,
            autofillHints: const [AutofillHints.name],
          )
        : const SizedBox.shrink();

    final confirmField = ui.isSignup
        ? MyTextField(
            hintText: l10n.authConfirmPasswordHint,
            fieldType: .password,
            controller: _confirmPasswordCtrl,
            hasError: ui.fieldErrors.contains(AuthField.confirmPassword),
            errorTick: ui.errorTick,
            onChanged: (_) => vm.clearFieldError(AuthField.confirmPassword),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            focusNode: _confirmPasswordFocus,
            autofillHints: const [AutofillHints.newPassword],
          )
        : const SizedBox.shrink();

    final formContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ui.isSignup ? l10n.authSignUpTitle : l10n.authSignInTitle,
          style: theme.textTheme.displaySmall?.copyWith(
            fontSize: 38,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          ui.isSignup ? l10n.authSignUpSubtitle : l10n.authSignInSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: semantic.textMuted,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),
        AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reduce)
                nameField
              else
                AnimatedSize(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: ui.isSignup ? 1 : 0,
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 400),
                      offset: ui.isSignup ? Offset.zero : const Offset(0, -0.1),
                      curve: Curves.easeOutCubic,
                      child: nameField,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              MyTextField(
                hintText: l10n.authEmailHint,
                fieldType: .email,
                controller: _emailCtrl,
                hasError: ui.fieldErrors.contains(AuthField.email),
                errorTick: ui.errorTick,
                onChanged: (_) => vm.clearFieldError(AuthField.email),
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                focusNode: _emailFocus,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 16),
              MyTextField(
                hintText: l10n.authPasswordHint,
                fieldType: .password,
                controller: _passwordCtrl,
                hasError: ui.fieldErrors.contains(AuthField.password),
                errorTick: ui.errorTick,
                onChanged: (_) => vm.clearFieldError(AuthField.password),
                textInputAction: ui.isSignup
                    ? TextInputAction.next
                    : TextInputAction.done,
                onSubmitted: (_) => ui.isSignup
                    ? _confirmPasswordFocus.requestFocus()
                    : _submit(),
                focusNode: _passwordFocus,
                // newPassword lets password managers offer to generate and
                // save one on sign-up.
                autofillHints: ui.isSignup
                    ? const [AutofillHints.newPassword]
                    : const [AutofillHints.password],
              ),
              const SizedBox(height: 16),
              if (reduce)
                confirmField
              else
                AnimatedSize(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: ui.isSignup ? 1 : 0,
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 400),
                      offset: ui.isSignup ? Offset.zero : const Offset(0, -0.1),
                      curve: Curves.easeOutCubic,
                      child: confirmField,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Spacer(),
            GestureDetector(
              onTap: ui.isLoading
                  ? null
                  : () => context.push(AppRoutes.forgotPassword),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  l10n.authForgotPasswordLink,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AppPrimaryButton(
          label: ui.isSignup ? l10n.authSignUpButton : l10n.authSignInButton,
          isLoading: ui.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(
              ui.isSignup
                  ? l10n.authHaveAccountPrompt
                  : l10n.authNoAccountPrompt,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: semantic.textMuted,
              ),
            ),
            GestureDetector(
              onTap: ui.isLoading ? null : vm.toggleMode,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  ui.isSignup
                      ? l10n.authSwitchToSignIn
                      : l10n.authSwitchToSignUp,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.launch),
        ),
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
                  child: formContent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
