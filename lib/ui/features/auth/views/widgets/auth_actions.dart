import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_text.dart';

/// A quiet action whose label, not its padding, starts at the column's edge.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.prompt,
  });

  static const _size = TTButtonSize.sm;

  /// The question the action answers, before it on the same line if it fits.
  final String? prompt;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final button = TTButton(
      label: label,
      onPressed: onPressed,
      variant: TTButtonVariant.ghost,
      size: _size,
    );
    if (prompt == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: FlushStart(inset: _size.horizontalPadding, child: button),
      );
    }
    return Wrap(
      spacing: AppSpace.x2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          prompt!,
          style: context.type.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        FlushStart(inset: _size.horizontalPadding, child: button),
      ],
    );
  }
}

/// "Resend", and under it how long until it can be used again. The time is
/// not in the label, which would not fit there in large text.
///
/// The line keeps its room once the wait is over, so that nothing below it
/// moves, and only the line is drawn again every second.
class AuthResend extends ConsumerWidget {
  const AuthResend({
    super.key,
    required this.label,
    required this.secondsLeft,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final ProviderListenable<int> secondsLeft;

  /// Used once [secondsLeft] is zero.
  final VoidCallback? onPressed;
  final bool loading;

  static String _clock(int seconds) => ltrIsolate(
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(secondsLeft.select((left) => left > 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTButton(
          label: label,
          onPressed: waiting ? null : onPressed,
          loading: loading,
          variant: TTButtonVariant.secondary,
          size: TTButtonSize.lg,
          expand: true,
        ),
        const SizedBox(height: AppSpace.x1),
        Visibility(
          visible: waiting,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Consumer(
            builder: (context, ref, _) => Text(
              context.l10n.onbResendIn(_clock(ref.watch(secondsLeft))),
              style: context.type.caption.tabular,
            ),
          ),
        ),
      ],
    );
  }
}

/// Moves a ghost button towards the start by its own padding, so that its
/// label lines up with the text around it, also when it wraps.
class FlushStart extends StatelessWidget {
  const FlushStart({super.key, required this.inset, required this.child});

  final double inset;
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(context.isRtl ? inset : -inset, 0),
    child: child,
  );
}
