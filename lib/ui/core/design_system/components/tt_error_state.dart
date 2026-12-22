import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Says what went wrong in place of the content that did not load, and offers
/// to try again.
class TTErrorState extends StatelessWidget {
  const TTErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.details,
    this.fill,
  });

  final String message;
  final VoidCallback? onRetry;

  /// Small print, such as an error code to quote to support.
  final String? details;

  /// See [TTStateLayout.fill].
  final bool? fill;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      child: TTStateLayout(
        icon: AppIcons.error,
        iconColor: context.colors.signal,
        title: message,
        details: details,
        fill: fill,
        action: onRetry == null
            ? null
            : TTButton(
                label: context.l10n.dsLayoutTryAgain,
                onPressed: onRetry,
                variant: TTButtonVariant.secondary,
                icon: AppIcons.refresh,
              ),
      ),
    );
  }
}
