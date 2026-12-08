import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';

class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.lg * 2).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(height: AppSpacing.xl),
                        Column(
                          children: [
                            Icon(
                              Icons.rocket_launch_rounded,
                              size: 112,
                              color: scheme.primary,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'TeamTasks',
                              textDirection: TextDirection.ltr,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'إنجاز المهام، معاً',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: semantic.textMuted,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.xxl,
                            bottom: AppSpacing.md,
                          ),
                          child: AppPrimaryButton(
                            label: 'ابدأ الآن',
                            onPressed: () => context.push(AppRoutes.auth),
                          ),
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
    );
  }
}
