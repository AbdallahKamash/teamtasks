import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/settings/view_models/settings_view_model.dart';

const String kAppVersionLabel = '1.0.0 (1)';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _confirmClearCache() async {
    final confirm = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح الذاكرة المؤقتة'),
        content: const Text(
          'سيتم حذف البيانات المخزنة محلياً وإعادة تحميلها من الخادم عند الحاجة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await ref.read(localCacheServiceProvider).clearAll();
    AppHaptics.medium();
    Toast.success(
      'تم مسح الذاكرة المؤقتة',
      message: 'ستُحدَّث البيانات تلقائياً عند الاتصال.',
    );
  }

  Future<void> _showLogoutConfirmation() async {
    final danger = context.semanticColors.danger;
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: danger),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await ref.read(authTransitionProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserDataProvider);
    final themeMode = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('الإعدادات'),
      ),
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Text('تعذّر العثور على بيانات الحساب.'),
                ),
              );
            }

            final status = ref.watch(networkStatusProvider);
            final (statusText, statusColor) = switch (status) {
              AppConnectionStatus.online => ('متصل بالخادم', semantic.success),
              AppConnectionStatus.syncing => ('جارٍ المزامنة...', semantic.info),
              AppConnectionStatus.offline => ('غير متصل (وضع محلي)', semantic.warning),
              AppConnectionStatus.degraded => ('اتصال بطيء', semantic.warning),
            };

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: AppAvatar(
                          name: user.displayName,
                          imageUrl: user.pfp,
                          radius: 50,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        user.displayName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        user.email,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: semantic.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'مظهر التطبيق',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SegmentedButton<ThemeMode>(
                                segments: const [
                                  ButtonSegment(
                                    value: ThemeMode.light,
                                    label: Text('فاتح'),
                                    icon: Icon(Icons.light_mode_outlined),
                                  ),
                                  ButtonSegment(
                                    value: ThemeMode.system,
                                    label: Text('النظام'),
                                    icon: Icon(Icons.brightness_auto_outlined),
                                  ),
                                  ButtonSegment(
                                    value: ThemeMode.dark,
                                    label: Text('داكن'),
                                    icon: Icon(Icons.dark_mode_outlined),
                                  ),
                                ],
                                selected: {themeMode},
                                onSelectionChanged: (modes) {
                                  if (modes.isNotEmpty) {
                                    vm.setThemeMode(modes.first);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'الحالة والتطبيق',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      statusText,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    'الإصدار $kAppVersionLabel',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              AppOutlinedButton(
                                label: 'مسح الذاكرة المؤقتة',
                                icon: Icons.cleaning_services_outlined,
                                onPressed: _confirmClearCache,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppOutlinedButton(
                        label: 'تعديل بيانات الحساب',
                        icon: Icons.edit_outlined,
                        onPressed: () =>
                            ref.read(routerProvider).push(AppRoutes.editProfile),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppDangerButton(
                        label: 'تسجيل الخروج',
                        icon: Icons.logout_rounded,
                        onPressed: _showLogoutConfirmation,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const FormDetailSkeleton(),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'تعذّر تحميل بيانات الإعدادات.',
                  style: TextStyle(color: semantic.danger),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton.icon(
                  onPressed: () => ref.invalidate(currentUserDataProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
