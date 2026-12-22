import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/account_view_model.dart';
import 'package:teamtasks/ui/features/settings/views/widgets/settings_page.dart';

class ChangePasswordScreen extends ConsumerWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (ref.watch(usesPasswordProvider).value ?? true) {
      return const _PasswordForm();
    }
    return SettingsPage(
      title: l10n.shellChangePassword,
      children: [
        Text(l10n.stgNoPasswordTitle, style: context.type.heading),
        const SizedBox(height: AppSpace.x2),
        Text(
          l10n.stgNoPasswordMessage,
          style: context.type.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PasswordForm extends ConsumerStatefulWidget {
  const _PasswordForm();

  @override
  ConsumerState<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<_PasswordForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _currentFocus = FocusNode();
  final _newFocus = FocusNode();

  /// Why the last attempt failed, until something is changed.
  ActionFeedback? _failure;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _currentFocus.dispose();
    _newFocus.dispose();
    super.dispose();
  }

  void _onEdited(String _) {
    if (_failure == null) return;
    setState(() => _failure = null);
    ref.read(accountViewModelProvider.notifier).clearFieldErrors();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) {
      (_current.text.isEmpty ? _currentFocus : _newFocus).requestFocus();
      return;
    }
    final result = await ref
        .read(accountViewModelProvider.notifier)
        .changePassword(currentPassword: _current.text, newPassword: _new.text);
    final feedback = result.feedback;
    if (!mounted || feedback == null) return;
    if (!result.ok) {
      setState(() => _failure = feedback);
      final marks = ref.read(accountViewModelProvider);
      if (marks.currentPasswordError) _currentFocus.requestFocus();
      if (marks.newPasswordError) _newFocus.requestFocus();
      return;
    }
    TextInput.finishAutofillContext();
    TTSnackbar.success(context, feedback.title);
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(accountViewModelProvider);
    final failure = switch (_failure) {
      final failure? => failure.message ?? failure.title,
      null => null,
    };

    return PopScope(
      canPop: !state.isBusy,
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: AutofillGroup(
          child: SettingsPage(
            title: l10n.shellChangePassword,
            children: [
              TTTextField(
                label: l10n.stgCurrentPassword,
                controller: _current,
                focusNode: _currentFocus,
                obscure: true,
                enabled: !state.isBusy,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                errorText: state.currentPasswordError ? failure : null,
                validator: (value) => (value ?? '').isEmpty
                    ? l10n.acctPasswordRequiredMessage
                    : null,
                onChanged: _onEdited,
              ),
              const SizedBox(height: AppSpace.x6),
              TTTextField(
                label: l10n.stgNewPassword,
                helper: l10n.stgPasswordRule,
                controller: _new,
                focusNode: _newFocus,
                obscure: true,
                enabled: !state.isBusy,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                errorText: state.newPasswordError ? failure : null,
                validator: (value) =>
                    (value ?? '').length < AccountViewModel.minPasswordLength
                    ? l10n.validationPasswordTooShortMessage
                    : null,
                onChanged: _onEdited,
                onSubmitted: (_) => unawaited(_submit()),
              ),
              if (failure != null &&
                  !state.currentPasswordError &&
                  !state.newPasswordError) ...[
                const SizedBox(height: AppSpace.x6),
                InlineError(failure),
              ],
              const SizedBox(height: AppSpace.x8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TTButton(
                  label: l10n.shellChangePassword,
                  size: TTButtonSize.lg,
                  loading: state.isBusy,
                  onPressed: () => unawaited(_submit()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
