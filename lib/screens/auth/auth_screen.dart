import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/my_textfield.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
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
    final AuthField? focusField;
    if (isSignup) {
      focusField = await vm.submitSignUp(
        displayName: _displayNameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        confirmPassword: _confirmPasswordCtrl.text,
      );
    } else {
      focusField = await vm.submitLogin(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    }
    if (focusField != null && mounted) {
      AppHaptics.light();
      _focusFor(focusField).requestFocus();
    } else if (mounted) {
      AppHaptics.medium();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(authViewModelProvider);
    final vm = ref.read(authViewModelProvider.notifier);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final sizeDur = reduce ? Duration.zero : const Duration(milliseconds: 350);
    final fadeDur = reduce ? Duration.zero : const Duration(milliseconds: 250);

    final nameField = ui.isSignup
        ? Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: MyTextField(
              hintText: 'الاسم بالكامل',
              controller: _displayNameCtrl,
              hasError: ui.fieldErrors.contains(AuthField.name),
              errorTick: ui.errorTick,
              onChanged: (_) => vm.clearFieldError(AuthField.name),
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _emailFocus.requestFocus(),
              focusNode: _displayNameFocus,
              autofillHints: const [AutofillHints.name],
            ),
          )
        : const SizedBox.shrink();

    final confirmField = ui.isSignup
        ? Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: MyTextField(
              hintText: 'تأكيد كلمة المرور',
              fieldType: .password,
              controller: _confirmPasswordCtrl,
              hasError: ui.fieldErrors.contains(AuthField.confirmPassword),
              errorTick: ui.errorTick,
              onChanged: (_) => vm.clearFieldError(AuthField.confirmPassword),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              focusNode: _confirmPasswordFocus,
              autofillHints: const [AutofillHints.password],
            ),
          )
        : const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.launch),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              reverse: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AutofillGroup(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ui.isSignup ? 'إنشاء حساب' : 'مرحبًا بعودتك',
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                ui.isSignup
                                    ? 'أنشئ حسابك لإدارة مهام فريقك'
                                    : 'سجّل الدخول للمتابعة',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: semantic.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              if (reduce)
                                nameField
                              else
                                AnimatedSize(
                                  duration: sizeDur,
                                  curve: Curves.easeOutCubic,
                                  child: AnimatedOpacity(
                                    duration: fadeDur,
                                    opacity: ui.isSignup ? 1 : 0,
                                    child: nameField,
                                  ),
                                ),
                              MyTextField(
                                hintText: 'البريد الإلكتروني',
                                fieldType: .email,
                                controller: _emailCtrl,
                                hasError:
                                    ui.fieldErrors.contains(AuthField.email),
                                errorTick: ui.errorTick,
                                onChanged: (_) =>
                                    vm.clearFieldError(AuthField.email),
                                textInputAction: TextInputAction.next,
                                onSubmitted: (_) =>
                                    _passwordFocus.requestFocus(),
                                focusNode: _emailFocus,
                                autofillHints: const [AutofillHints.email],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              MyTextField(
                                hintText: 'كلمة المرور',
                                fieldType: .password,
                                controller: _passwordCtrl,
                                hasError:
                                    ui.fieldErrors.contains(AuthField.password),
                                errorTick: ui.errorTick,
                                onChanged: (_) =>
                                    vm.clearFieldError(AuthField.password),
                                textInputAction: ui.isSignup
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                onSubmitted: (_) => ui.isSignup
                                    ? _confirmPasswordFocus.requestFocus()
                                    : _submit(),
                                focusNode: _passwordFocus,
                                autofillHints: const [AutofillHints.password],
                              ),
                              if (reduce)
                                confirmField
                              else
                                AnimatedSize(
                                  duration: sizeDur,
                                  curve: Curves.easeOutCubic,
                                  child: AnimatedOpacity(
                                    duration: fadeDur,
                                    opacity: ui.isSignup ? 1 : 0,
                                    child: confirmField,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: ui.isLoading
                                ? null
                                : () => context.push(AppRoutes.forgotPassword),
                            child: const Text('نسيت كلمة المرور؟'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AppPrimaryButton(
                          label: ui.isSignup ? 'إنشاء حساب' : 'تسجيل الدخول',
                          isLoading: ui.isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              ui.isSignup
                                  ? 'لديك حساب بالفعل؟'
                                  : 'ليس لديك حساب؟',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.textMuted,
                              ),
                            ),
                            TextButton(
                              onPressed: ui.isLoading ? null : vm.toggleMode,
                              child: Text(
                                ui.isSignup ? 'سجّل دخولك' : 'أنشئ حسابك',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
