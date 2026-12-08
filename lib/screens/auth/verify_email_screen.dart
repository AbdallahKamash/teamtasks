import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/features/auth/view_models/verify_email_view_model.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.mark_email_read_outlined,
                            size: 96,
                            color: scheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'تحقق من بريدك الإلكتروني',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            email.isNotEmpty
                                ? 'تم إرسال بريد التحقق إلى $email'
                                : 'تحقق من صندوق الوارد في بريدك الإلكتروني.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          AppPrimaryButton(
                            label: 'تحققت بالفعل',
                            isLoading: ui.isChecking,
                            onPressed: () => vm.checkVerified(manual: true),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppOutlinedButton(
                            label: ui.canResend
                                ? 'إعادة الإرسال'
                                : 'إعادة الإرسال خلال ${ui.timerSeconds} ثانية',
                            onPressed: ui.canResend ? vm.resendEmail : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextButton(
                            onPressed: vm.leaveAndSignOut,
                            child: const Text('العودة'),
                          ),
                        ],
                      ),
                    ),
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
