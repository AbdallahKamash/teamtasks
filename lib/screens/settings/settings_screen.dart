import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/settings_view_model.dart';

const String kAppVersionLabel = '1.0.0 (1)';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _confirmClearCache() async {
    final l10n = context.l10n;
    final confirm = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearCacheDialogTitle),
        content: Text(l10n.clearCacheDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.clearCacheConfirmButton),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await ref.read(localCacheServiceProvider).clearAll();
    unawaited(AppHaptics.medium());
    Toast.success(
      l10n.clearCacheSuccessTitle,
      message: l10n.clearCacheSuccessMessage,
    );
  }

  Future<void> _showLogoutConfirmation() async {
    final l10n = context.l10n;
    final danger = context.semanticColors.danger;
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: danger),
            child: Text(l10n.logoutButton),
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
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserDataProvider);
    final themeMode = ref.watch(settingsViewModelProvider);
    final localePref = ref.watch(appLocaleModeProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.settingsTitle),
      ),
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l10n.accountNotFoundMessage),
                ),
              );
            }

            final status = ref.watch(networkStatusProvider);
            final (statusText, statusColor) = switch (status) {
              AppConnectionStatus.online => (
                l10n.statusConnected,
                semantic.success,
              ),
              AppConnectionStatus.syncing => (
                l10n.statusSyncing,
                semantic.info,
              ),
              AppConnectionStatus.offline => (
                l10n.statusOffline,
                semantic.warning,
              ),
              AppConnectionStatus.degraded => (
                l10n.statusSlow,
                semantic.warning,
              ),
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
                                l10n.languageSectionTitle,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SegmentedButton<AppLocalePreference>(
                                segments: [
                                  ButtonSegment(
                                    value: AppLocalePreference.system,
                                    label: Text(l10n.languageSystem),
                                    icon: const Icon(Icons.translate_rounded),
                                  ),
                                  ButtonSegment(
                                    value: AppLocalePreference.arabic,
                                    label: Text(l10n.languageArabic),
                                  ),
                                  ButtonSegment(
                                    value: AppLocalePreference.english,
                                    label: Text(l10n.languageEnglish),
                                  ),
                                ],
                                selected: {localePref},
                                onSelectionChanged: (prefs) {
                                  if (prefs.isNotEmpty) {
                                    unawaited(AppHaptics.selection());
                                    unawaited(
                                      ref
                                          .read(appLocaleModeProvider.notifier)
                                          .setLocaleMode(prefs.first),
                                    );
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
                                l10n.settingsThemeTitle,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SegmentedButton<ThemeMode>(
                                segments: [
                                  ButtonSegment(
                                    value: ThemeMode.light,
                                    label: Text(l10n.themeLight),
                                    icon: const Icon(Icons.light_mode_outlined),
                                  ),
                                  ButtonSegment(
                                    value: ThemeMode.system,
                                    label: Text(l10n.themeSystem),
                                    icon: const Icon(
                                      Icons.brightness_auto_outlined,
                                    ),
                                  ),
                                  ButtonSegment(
                                    value: ThemeMode.dark,
                                    label: Text(l10n.themeDark),
                                    icon: const Icon(Icons.dark_mode_outlined),
                                  ),
                                ],
                                selected: {themeMode},
                                onSelectionChanged: (modes) {
                                  if (modes.isNotEmpty) {
                                    unawaited(vm.setThemeMode(modes.first));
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
                                l10n.settingsStatusAppTitle,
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
                                    l10n.appVersionLabel(kAppVersionLabel),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: semantic.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              AppOutlinedButton(
                                label: l10n.clearCacheButton,
                                icon: Icons.cleaning_services_outlined,
                                onPressed: _confirmClearCache,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppOutlinedButton(
                        label: l10n.editProfileButton,
                        icon: Icons.edit_outlined,
                        onPressed: () => ref
                            .read(routerProvider)
                            .push(AppRoutes.editProfile),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppDangerButton(
                        label: l10n.logoutButton,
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
                  l10n.settingsLoadError,
                  style: TextStyle(color: semantic.danger),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton.icon(
                  onPressed: () => ref.invalidate(currentUserDataProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.retryLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
