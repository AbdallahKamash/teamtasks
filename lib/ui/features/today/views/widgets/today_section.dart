import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A pinned header and the rows of its group.
///
/// Give it a [GlobalKey] to scroll to it with [offsetOf].
class TodaySection extends StatelessWidget {
  const TodaySection({
    super.key,
    required this.title,
    required this.tasks,
    required this.rowBuilder,
  });

  final String title;
  final List<TaskModel> tasks;
  final Widget Function(TaskModel task) rowBuilder;

  /// The scroll offset that puts the section under a bar of [pinnedExtent], or
  /// null when it is not laid out.
  ///
  /// Not `Scrollable.ensureVisible`: that counts the headers of all earlier
  /// sections as still pinned. It is an estimate while there are rows before
  /// the section that have not been built.
  static double? offsetOf(GlobalKey key, {required double pinnedExtent}) {
    final sliver = key.currentContext?.findRenderObject();
    if (sliver is! RenderSliver || !sliver.attached) return null;
    return sliver.constraints.precedingScrollExtent - pinnedExtent;
  }

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      TTStickySectionHeader(title: title, count: tasks.length),
      SliverList.builder(
        itemCount: tasks.length,
        itemBuilder: (_, i) => KeyedSubtree(
          key: ValueKey(tasks[i].id),
          child: rowBuilder(tasks[i]),
        ),
      ),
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
