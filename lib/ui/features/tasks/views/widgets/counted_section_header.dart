import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';

/// The pinned header of a group of tasks, a sliver. Screen readers hear what
/// the number counts: "Overdue, 2 tasks".
class CountedSectionHeader extends StatelessWidget {
  const CountedSectionHeader({
    super.key,
    required this.title,
    required this.count,
  });

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: true,
    delegate: TTSectionHeaderDelegate(
      extent: TTSectionHeaderDelegate.extentFor(context),
      header: Semantics(
        container: true,
        header: true,
        label: context.l10n.polBSection(title, count),
        excludeSemantics: true,
        child: TTSectionHeader(title: title, count: count, maxLines: 1),
      ),
    ),
  );
}
