import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// One index numeral of the workspace's home page.
@immutable
class WorkspaceNumeral {
  const WorkspaceNumeral({
    required this.count,
    required this.caption,
    required this.semanticLabel,
    this.hasMore = false,
    this.isLoading = false,
  });

  /// Null while it is loading, and when it could not be loaded.
  final int? count;
  final String caption;

  /// The count in words: "3 members".
  final String semanticLabel;

  /// Whether there are more than [count].
  final bool hasMore;
  final bool isLoading;
}

/// Large figures with their captions beneath, flush to the start edge. They
/// continue on the next line when the text is too large for one.
class WorkspaceNumerals extends StatelessWidget {
  const WorkspaceNumerals({super.key, required this.numerals});

  final List<WorkspaceNumeral> numerals;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpace.x10,
    runSpacing: AppSpace.x4,
    children: [for (final numeral in numerals) _Numeral(numeral)],
  );
}

class _Numeral extends StatelessWidget {
  const _Numeral(this.numeral);

  static const double _placeholderWidth = 40;

  final WorkspaceNumeral numeral;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final style = type.display.tabular;
    final count = numeral.count;
    final Widget figure;
    if (count == null && numeral.isLoading) {
      final line =
          MediaQuery.textScalerOf(context).scale(style.fontSize!) *
          style.height!;
      figure = Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.x1),
        child: TTSkeletonGroup(
          child: TTSkeleton.box(
            width: _placeholderWidth,
            height: line - AppSpace.x2,
          ),
        ),
      );
    } else {
      figure = Text(
        // Two digits, as on the Today screen.
        count == null
            ? '–'
            : '${'$count'.padLeft(2, '0')}${numeral.hasMore ? '+' : ''}',
        // Right-to-left text would move the plus before the number.
        textDirection: TextDirection.ltr,
        style: style,
      );
    }
    return Semantics(
      container: true,
      label: count == null ? numeral.caption : numeral.semanticLabel,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          figure,
          Text(numeral.caption, style: type.label),
        ],
      ),
    );
  }
}
