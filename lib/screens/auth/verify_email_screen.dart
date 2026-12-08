import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/language_toggle_button.dart';
import 'package:teamtasks/ui/features/auth/view_models/verify_email_view_model.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ui = ref.watch(verifyEmailViewModelProvider);
    final vm = ref.read(verifyEmailViewModelProvider.notifier);
    final email = ref.watch(authStateProvider).value?.email ?? ui.email;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) vm.leaveAndSignOut();
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: LanguageToggleButton(),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 44,
                                  color: scheme.primary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                l10n.verifyEmailTitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                email.isNotEmpty
                                    ? l10n.verifyEmailSentTo(email)
                                    : l10n.verifyEmailInboxFallback,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: semantic.textMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              AppPrimaryButton(
                                label: l10n.verifyEmailAlreadyVerified,
                                isLoading: ui.isChecking,
                                onPressed: () => vm.checkVerified(manual: true),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              AppOutlinedButton(
                                label: ui.canResend
                                    ? l10n.verifyEmailResend
                                    : l10n.verifyEmailResendCountdown(
                                        ui.timerSeconds,
                                      ),
                                onPressed: ui.canResend ? vm.resendEmail : null,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              TextButton(
                                onPressed: vm.leaveAndSignOut,
                                child: Text(l10n.backTooltip),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
