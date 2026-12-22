import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/services/app_icon_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_radio.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/settings/app_version.dart';
import 'package:teamtasks/ui/features/settings/view_models/app_icon_view_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/settings_view_model.dart';
import 'package:teamtasks/ui/features/settings/views/widgets/settings_page.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';

/// Account, appearance, language and the ways out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    @visibleForTesting this.showDesignGallery = kDebugMode,
  });

  final bool showDesignGallery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final margin = AppBreakpoints.margin(context);

    Widget link(String title, String route) => TTListRow(
      title: Text(title),
      trailing: const _Chevron(),
      onTap: () => unawaited(context.push(route)),
    );

    return SettingsPage(
      title: l10n.settingsTitle,
      padded: false,
      children: [
        const _ProfileHeader(),
        const _GroupGap(),
        TTSectionHeader(title: l10n.stgAccount),
        link(l10n.stgProfile, AppRoutes.settingsProfile),
        link(l10n.shellChangePassword, AppRoutes.settingsPassword),
        const _GroupGap(),
        TTSectionHeader(title: l10n.settingsThemeTitle),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            margin,
            AppSpace.x4,
            margin,
            0,
          ),
          child: const _ThemeChoice(),
        ),
        const _AppIconChoice(),
        const _GroupGap(),
        TTSectionHeader(title: l10n.languageSectionTitle),
        const _LanguageChoice(),
        const _GroupGap(),
        TTSectionHeader(title: l10n.stgOffline),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            margin,
            AppSpace.x3,
            margin,
            0,
          ),
          child: Text(
            l10n.stgOfflineNote,
            style: context.type.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        const _GroupGap(),
        TTSectionHeader(title: l10n.stgAbout),
        TTListRow(
          title: Text(l10n.stgVersion),
          trailing: SelectionArea(
            child: Text(
              appVersionText,
              textDirection: TextDirection.ltr,
              style: context.type.body.tabular.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ),
        TTListRow(
          title: Text(l10n.stgLicences),
          trailing: const _Chevron(),
          onTap: () => showLicensePage(
            context: context,
            applicationName: l10n.appName,
            applicationVersion: appVersionText,
            useRootNavigator: true,
          ),
        ),
        if (showDesignGallery) link(l10n.stgGallery, AppRoutes.designGallery),
        const SizedBox(height: AppSpace.x10),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: margin),
          child: const Align(
            alignment: AlignmentDirectional.centerStart,
            child: _SignOutButton(),
          ),
        ),
        const SizedBox(height: AppSpace.x4),
        const _DeleteAccountRow(),
      ],
    );
  }
}

class _ThemeChoice extends ConsumerWidget {
  const _ThemeChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return TTSegmented<ThemeMode>(
      semanticLabel: l10n.settingsThemeTitle,
      segments: [
        TTSegment(value: ThemeMode.system, label: l10n.themeSystem),
        TTSegment(value: ThemeMode.light, label: l10n.themeLight),
        TTSegment(value: ThemeMode.dark, label: l10n.themeDark),
      ],
      selected: ref.watch(settingsViewModelProvider),
      onChanged: (mode) => unawaited(
        ref.read(settingsViewModelProvider.notifier).setThemeMode(mode),
      ),
    );
  }
}

/// The home screen icon, where the system leaves the choice to the app.
/// Takes no room elsewhere.
class _AppIconChoice extends ConsumerWidget {
  const _AppIconChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(appIconViewModelProvider).value;
    if (selected == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final margin = AppBreakpoints.margin(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupGap(),
        TTSectionHeader(title: l10n.stgAppIcon),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            margin,
            AppSpace.x4,
            margin,
            0,
          ),
          child: TTSegmented<AppIconStyle>(
            semanticLabel: l10n.stgAppIcon,
            segments: [
              TTSegment(value: AppIconStyle.light, label: l10n.themeLight),
              TTSegment(value: AppIconStyle.dark, label: l10n.themeDark),
            ],
            selected: selected,
            onChanged: (style) {
              if (style != selected) unawaited(_choose(context, ref, style));
            },
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            margin,
            AppSpace.x3,
            margin,
            0,
          ),
          child: Text(
            l10n.stgAppIconNote,
            style: context.type.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    AppIconStyle style,
  ) async {
    // Android closes an app whose home screen entry is switched off, which
    // is how the icon changes. Say so first.
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.stgAppIconConfirmTitle,
      message: l10n.stgAppIconConfirmMessage,
      confirmLabel: l10n.stgAppIconConfirm,
    );
    if (!confirmed) return;
    final changed = await ref
        .read(appIconViewModelProvider.notifier)
        .choose(style);
    if (changed || !context.mounted) return;
    TTSnackbar.error(context, context.l10n.stgAppIconFailed);
  }
}

class _LanguageChoice extends ConsumerWidget {
  const _LanguageChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(effectiveLocaleProvider).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (value, label) in [
          (AppLocalePreference.english, l10n.languageEnglish),
          (AppLocalePreference.arabic, l10n.languageArabic),
        ])
          TTRadio(
            value: value.explicitLocale!.languageCode,
            groupValue: selected,
            label: label,
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppBreakpoints.margin(context),
              vertical: AppSpace.x2,
            ),
            onChanged: (_) => unawaited(
              ref.read(appLocaleModeProvider.notifier).setLocaleMode(value),
            ),
          ),
      ],
    );
  }
}

class _GroupGap extends StatelessWidget {
  const _GroupGap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: AppSpace.x6);
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Icon(
    AppIcons.chevronEnd,
    size: AppIconSizes.md,
    color: context.colors.textTertiary,
  );
}

/// Who is signed in. Without a profile document the sign-in account itself
/// still knows the name and email.
class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

  static const double _avatar = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserDataProvider);
    final user = ref.watch(authStateProvider).value;
    final data = profile.value;
    if (data == null && (profile.isLoading || user == null)) {
      return const TTSkeletonGroup(
        child: TTListRow(
          showDivider: false,
          leading: TTSkeleton.circle(size: _avatar),
          title: TTSkeleton.line(width: _avatar * 2),
          subtitle: TTSkeleton.line(width: _avatar * 3),
        ),
      );
    }

    final email = data?.email ?? user?.email ?? '';
    final given = (data?.displayName ?? user?.displayName ?? '').trim();
    final name = given.isEmpty ? email : given;
    return TTListRow(
      showDivider: false,
      semanticLabel: name == email
          ? email
          : '$name${context.l10n.shellSemanticSeparator}$email',
      leading: TTAvatar(name: name, imageUrl: data?.pfp, size: _avatar),
      title: NameText(name, style: context.type.heading),
      subtitle: name == email
          ? null
          : Text(
              email,
              textDirection: TextDirection.ltr,
              // A wrapped address keeps to the start edge of the page.
              textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
            ),
      trailing: const _Chevron(),
      onTap: () => unawaited(context.push(AppRoutes.settingsProfile)),
    );
  }
}

class _SignOutButton extends ConsumerStatefulWidget {
  const _SignOutButton();

  @override
  ConsumerState<_SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends ConsumerState<_SignOutButton> {
  bool _busy = false;

  Future<void> _signOut() async {
    final transition = ref.read(authTransitionProvider);
    setState(() => _busy = true);
    final unsynced = await ref
        .read(settingsViewModelProvider.notifier)
        .hasUnsyncedChanges();
    if (!mounted) return;
    if (unsynced) {
      setState(() => _busy = false);
      final l10n = context.l10n;
      final confirmed = await showTTConfirm(
        context,
        title: l10n.stgUnsyncedTitle,
        message: l10n.stgUnsyncedMessage,
        confirmLabel: l10n.stgSignOutAnyway,
        destructive: true,
      );
      if (!confirmed || !mounted) return;
      setState(() => _busy = true);
    }
    // Shows its own error when it fails.
    await transition.signOut();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => TTButton(
    label: context.l10n.logoutButton,
    icon: AppIcons.logout,
    variant: TTButtonVariant.secondary,
    loading: _busy,
    onPressed: () => unawaited(_signOut()),
  );
}

class _DeleteAccountRow extends StatelessWidget {
  const _DeleteAccountRow();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.signalText;
    return TTListRow(
      showDivider: false,
      leading: Icon(AppIcons.delete, size: AppIconSizes.md, color: color),
      title: Text(
        context.l10n.shellDeleteAccount,
        style: context.type.body.copyWith(color: color),
      ),
      onTap: () => unawaited(context.push(AppRoutes.settingsDeleteAccount)),
    );
  }
}
