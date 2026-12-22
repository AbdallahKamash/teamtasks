import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// The widest a sheet gets; wider windows show it centred at the bottom.
const double kTTSheetMaxWidth = 640;

/// Shows a modal bottom sheet and returns what it was popped with, or null.
///
/// [title] adds a header row with a close button; set [showClose] to false when
/// the content has its own way out. Set [scrollable] to false when [builder]
/// returns a scroll view, and [padded] to false when its rows bring their own
/// margin. [expand] makes the sheet as tall as the screen allows.
///
/// It covers the whole app unless [useRootNavigator] is false.
Future<T?> showTTSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  bool scrollable = true,
  bool expand = false,
  bool showClose = true,
  bool padded = true,
  bool isDismissible = true,
  bool useRootNavigator = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    constraints: const BoxConstraints(maxWidth: kTTSheetMaxWidth),
    sheetAnimationStyle: AppMotion.reduced(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: AppMotion.base,
            reverseDuration: AppMotion.fast,
            curve: AppMotion.enter,
            reverseCurve: AppMotion.exit,
          ),
    builder: (context) => _SheetFrame(
      title: title,
      scrollable: scrollable,
      expand: expand,
      showClose: showClose,
      padded: padded,
      builder: builder,
    ),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.scrollable,
    required this.expand,
    required this.showClose,
    required this.padded,
    required this.builder,
  });

  final String? title;
  final bool scrollable;
  final bool expand;
  final bool showClose;
  final bool padded;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final margin = AppBreakpoints.margin(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final padding = EdgeInsets.fromLTRB(
      padded ? margin : 0,
      0,
      padded ? margin : 0,
      // The keyboard covers the home indicator's inset.
      AppSpace.x6 + math.max(0, safeBottom - keyboard),
    );

    // Consumed here, so the content does not apply either a second time.
    final content = MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: Builder(
        builder: (context) => MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: Builder(builder: builder),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      // A scope of its own keeps Tab inside the sheet.
      child: FocusScope(
        autofocus: true,
        child: Column(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              _SheetTitle(title: title!, margin: margin, showClose: showClose),
            Flexible(
              fit: expand ? FlexFit.tight : FlexFit.loose,
              child: scrollable
                  ? SingleChildScrollView(padding: padding, child: content)
                  : Padding(padding: padding, child: content),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({
    required this.title,
    required this.margin,
    required this.showClose,
  });

  /// The blank space around the close glyph, so that the glyph itself sits on
  /// the margin.
  static const double _iconInset = (48 - AppIconSizes.md) / 2;

  final String title;
  final double margin;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: margin,
        end: showClose ? margin - _iconInset : margin,
        bottom: AppSpace.x3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.type.title),
            ),
          ),
          if (showClose) ...[
            const SizedBox(width: AppSpace.x2),
            TTIconButton(
              icon: AppIcons.close,
              label: context.l10n.closeLabel,
              onPressed: () => Navigator.maybePop(context),
            ),
          ],
        ],
      ),
    );
  }
}
