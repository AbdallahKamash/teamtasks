import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/brand/brand_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_layout.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_navigation.dart';

/// The first screen of a signed-out user.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const double _markSize = 96;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    return AuthLayout(
      showMark: false,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TTButton(
            label: l10n.authSignUpButton,
            size: TTButtonSize.lg,
            expand: true,
            onPressed: () =>
                context.push(authLocation(context, AppRoutes.signUp)),
          ),
          const SizedBox(height: AppSpace.x3),
          TTButton(
            label: l10n.authSignInButton,
            variant: TTButtonVariant.secondary,
            size: TTButtonSize.lg,
            expand: true,
            onPressed: () =>
                context.push(authLocation(context, AppRoutes.signIn)),
          ),
        ],
      ),
      children: [
        // The name under it says the same to a screen reader.
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: ExcludeSemantics(child: BrandMark(size: _markSize)),
        ),
        const SizedBox(height: AppSpace.x8),
        Semantics(
          header: true,
          // One word: in large text it would otherwise break in the middle.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(l10n.appName, style: type.display),
          ),
        ),
        const SizedBox(height: AppSpace.x3),
        Text(
          l10n.onbPromise,
          style: type.heading.copyWith(
            fontWeight: type.body.fontWeight,
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
