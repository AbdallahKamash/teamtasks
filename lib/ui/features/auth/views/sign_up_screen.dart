import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/view_models/auth_view_model.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_actions.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_form.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_layout.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_navigation.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_notices.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen>
    with AuthNotices, AuthForm {
  final _name = AuthFormField(AuthRules.name);
  late final _email = AuthFormField(
    AuthRules.email,
    text: ref.read(authViewModelProvider).email,
  );
  final _password = AuthFormField(AuthRules.newPassword);

  @override
  late final fields = {
    AuthField.name: _name,
    AuthField.email: _email,
    AuthField.password: _password,
  };

  AuthViewModel get _viewModel => ref.read(authViewModelProvider.notifier);

  void _submit() => submit(
    () => _viewModel.submitSignUp(
      displayName: _name.text,
      email: _email.text,
      password: _password.text,
    ),
  );

  void _openSignIn() {
    _viewModel.rememberEmail(_email.text);
    context.pushReplacement(authLocation(context, AppRoutes.signIn));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = ref.watch(authViewModelProvider.select((s) => s.isLoading));
    return AuthLayout(
      title: l10n.authSignUpTitle,
      backTo: AppRoutes.welcome,
      notice: noticeBanner,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TTTextField(
                label: l10n.authFieldName,
                controller: _name.controller,
                focusNode: _name.focus,
                errorText: _name.error(context),
                enabled: !loading,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onSubmitted: (_) => _email.focus.requestFocus(),
              ),
              const SizedBox(height: AppSpace.x5),
              TTTextField(
                label: l10n.authFieldEmail,
                controller: _email.controller,
                focusNode: _email.focus,
                errorText: _email.error(context),
                enabled: !loading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _password.focus.requestFocus(),
              ),
              const SizedBox(height: AppSpace.x5),
              TTTextField(
                label: l10n.authFieldPassword,
                helper: l10n.onbPasswordRule,
                controller: _password.controller,
                focusNode: _password.focus,
                errorText: _password.error(context),
                enabled: !loading,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.x6),
        TTButton(
          label: l10n.authSignUpButton,
          size: TTButtonSize.lg,
          expand: true,
          loading: loading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpace.x4),
        AuthLink(
          prompt: l10n.authHaveAccountPrompt,
          label: l10n.authSwitchToSignIn,
          onPressed: loading ? null : _openSignIn,
        ),
      ],
    );
  }
}
