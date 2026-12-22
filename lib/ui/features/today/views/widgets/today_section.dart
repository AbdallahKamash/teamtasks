import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/counted_section_header.dart';

/// A pinned header and the [rows] of its group.
///
/// Give it a [GlobalKey] to scroll to it with [scrollToSection].
class TodaySection extends StatelessWidget {
  const TodaySection({
    super.key,
    required this.title,
    required this.count,
    required this.rows,
  });

  final String title;
  final int count;

  /// A sliver.
  final Widget rows;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      CountedSectionHeader(title: title, count: count),
      rows,
      const SliverToBoxAdapter(child: SizedBox(height: AppSpace.x6)),
    ],
  );
}

/// Caps [sliver] at the page's maximum width from the start edge, in line with
/// the title of the screen.
class TodayPageWidth extends StatelessWidget {
  const TodayPageWidth({super.key, required this.sliver});

  final Widget sliver;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final spare =
          constraints.crossAxisExtent - AppBreakpoints.contentMaxWidth;
      return SliverPadding(
        padding: EdgeInsetsDirectional.only(end: spare > 0 ? spare : 0),
        sliver: sliver,
      );
    },
  );
}
