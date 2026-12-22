import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';

/// The signed-in user's avatar as the last action of a top bar. It opens the
/// settings.
///
/// Shows nothing on expanded and large widths, where the sidebar has it.
/// `ShellScreen` adds it by itself; a screen with its own top bar uses:
///
/// ```dart
/// TTTopBar.large(
///   title: context.l10n.shellTasks,
///   actions: const [ShellAvatarAction()],
/// )
/// ```
class ShellAvatarAction extends ConsumerWidget {
  const ShellAvatarAction({super.key});

  static const double _target = 48;
  static const double _avatar = 32;

  static bool isShown(BuildContext context) => switch (context.windowClass) {
    WindowClass.compact || WindowClass.medium => true,
    WindowClass.expanded || WindowClass.large => false,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isShown(context)) return const SizedBox.shrink();
    final account = ref.watch(shellAccountProvider);
    final label = account.name.isEmpty
        ? context.l10n.settingsTitle
        : context.l10n.shellAccountSemantics(account.name);

    return Padding(
      // The bar lines up a glyph with the margin; the avatar is wider than one.
      padding: const EdgeInsetsDirectional.only(
        end: TTTopBar.iconInset - (_target - _avatar) / 2,
      ),
      child: Tooltip(
        message: context.l10n.settingsTitle,
        excludeFromSemantics: true,
        child: Semantics(
          container: true,
          button: true,
          label: label,
          child: TTTappable(
            borderRadius: AppShape.pillRadius,
            focusRadius: _target / 2,
            onTap: () => unawaited(context.push<void>(AppRoutes.settings)),
            child: ExcludeSemantics(
              child: SizedBox.square(
                dimension: _target,
                child: Center(
                  child: TTAvatar(
                    name: account.name,
                    imageUrl: account.imageUrl,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
