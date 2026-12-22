import 'dart:async';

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

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen>
    with AuthNotices, AuthForm {
  late final _email = AuthFormField(
    AuthRules.email,
    text: ref.read(authViewModelProvider).email,
  );
  final _password = AuthFormField(AuthRules.password);

  @override
  late final fields = {AuthField.email: _email, AuthField.password: _password};

  AuthViewModel get _viewModel => ref.read(authViewModelProvider.notifier);

  void _submit() => submit(
    () => _viewModel.submitLogin(email: _email.text, password: _password.text),
  );

  void _open(String path, {bool replace = false}) {
    _viewModel.rememberEmail(_email.text);
    final location = authLocation(context, path);
    if (replace) {
      context.pushReplacement(location);
    } else {
      unawaited(context.push(location));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = ref.watch(authViewModelProvider.select((s) => s.isLoading));
    return AuthLayout(
      title: l10n.authSignInButton,
      backTo: AppRoutes.welcome,
      notice: noticeBanner,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                controller: _password.controller,
                focusNode: _password.focus,
                errorText: _password.error(context),
                enabled: !loading,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.x1),
        AuthLink(
          label: l10n.authForgotPasswordLink,
          onPressed: loading ? null : () => _open(AppRoutes.forgotPassword),
        ),
        const SizedBox(height: AppSpace.x4),
        TTButton(
          label: l10n.authSignInButton,
          size: TTButtonSize.lg,
          expand: true,
          loading: loading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpace.x4),
        AuthLink(
          prompt: l10n.authNoAccountPrompt,
          label: l10n.authSwitchToSignUp,
          onPressed: loading
              ? null
              : () => _open(AppRoutes.signUp, replace: true),
        ),
      ],
    );
  }
}
