import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// The frame of every settings screen: a title over one reading column.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.title,
    required this.children,
    this.padded = true,
    this.action,
  });

  final String title;
  final List<Widget> children;

  /// False when the children are rows that bring their own margin.
  final bool padded;

  /// The page's main button. Stays above the keyboard on compact widths and
  /// closes the column on wider ones, and where space is short.
  final Widget? action;

  /// Below this height, at 100% text, a pinned button would leave no room for
  /// the field being typed in.
  static const double _minPinnedHeight = 240;

  @override
  Widget build(BuildContext context) {
    final visibleHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final pinned =
        context.windowClass == WindowClass.compact &&
        visibleHeight >=
            MediaQuery.textScalerOf(context).scale(_minPinnedHeight);
    return Scaffold(
      appBar: TTTopBar.small(title: title, reading: true),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: TTPage(
                  reading: true,
                  padded: padded,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpace.x2,
                      bottom: AppSpace.x10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...children,
                        if (action != null && !pinned) ...[
                          const SizedBox(height: AppSpace.x8),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: action,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (action != null && pinned)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.line)),
                ),
                child: TTPage(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.x3),
                    child: SizedBox(width: double.infinity, child: action),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Why an action failed, beside the button that started it. Announced when it
/// appears.
class InlineError extends StatelessWidget {
  const InlineError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.signalText;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.error, size: AppIconSizes.md, color: color),
          const SizedBox(width: AppSpace.x2),
          Expanded(
            child: Text(
              message,
              style: context.type.label.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
