import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Applies the page margin and the maximum width, centred on wide screens.
///
/// Rows and section headers bring their own margin: give them `margin: 0`
/// inside a page, or set [padded] to false so their fills reach the edges.
class TTPage extends StatelessWidget {
  const TTPage({
    super.key,
    required this.child,
    this.reading = false,
    this.padded = true,
  });

  final Widget child;

  /// Caps the width at 720 instead of 1200, for text and forms.
  final bool reading;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      // Keeps the page as tall as its child inside a scroll view.
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: reading
              ? AppBreakpoints.readingMaxWidth
              : AppBreakpoints.contentMaxWidth,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padded ? AppBreakpoints.margin(context) : 0,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
