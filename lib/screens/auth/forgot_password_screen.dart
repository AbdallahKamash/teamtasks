import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/my_textfield.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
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
    final sent = await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .submit(_emailCtrl.text);
    if (!mounted) return;
    if (sent) {
      AppHaptics.medium();
      context.pop();
    } else {
      AppHaptics.light();
      _emailFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ui = ref.watch(forgotPasswordViewModelProvider);
    final vm = ref.read(forgotPasswordViewModelProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(Icons.lock_reset_rounded, color: scheme.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.forgotPasswordTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.forgotPasswordSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: semantic.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        MyTextField(
          labelText: l10n.authEmailHint,
          hintText: 'name@example.com',
          prefixIcon: Icons.email_outlined,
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
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          label: l10n.forgotPasswordSendButton,
          isLoading: ui.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: TextButton(
            onPressed: ui.isLoading ? null : () => context.pop(),
            child: Text(l10n.forgotPasswordBackToLogin),
          ),
        ),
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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                isWide ? AppSpacing.xl : AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl + bottomInset,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: isWide
                      ? (constraints.maxHeight - AppSpacing.xl * 2).clamp(
                          0.0,
                          double.infinity,
                        )
                      : 0.0,
                ),
                child: Align(
                  alignment: isWide ? Alignment.center : Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: isWide
                        ? Container(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            decoration: BoxDecoration(
                              color: semantic.surfaceElevated,
                              borderRadius: BorderRadius.circular(AppRadii.xl),
                              border: Border.all(color: semantic.borderSubtle),
                            ),
                            child: content,
                          )
                        : content,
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
