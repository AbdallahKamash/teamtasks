import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// Who reviews whom, as chains read from the bottom to the top: finished work
/// moves along the line.
class ReportingLines extends StatelessWidget {
  const ReportingLines({super.key, required this.state});

  final RolesEditorState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTSectionHeader(title: context.l10n.pplChainTitle),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.margin(context),
            vertical: AppSpace.x3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.x3,
            children: [
              for (final line in reportingLines(state.setup))
                _Line(state: state, roles: line),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.state, required this.roles});

  final RolesEditorState state;
  final List<String> roles;

  /// Every link as a sentence: the arrows cannot be heard.
  String _sentence(BuildContext context) {
    final l10n = context.l10n;
    String name(String id) => isolate(roleName(l10n, state, id));
    return [
      for (var i = 0; i < roles.length - 1; i++)
        l10n.pplChainLink(name(roles[i]), name(roles[i + 1])),
      if (managerOf(state.setup, roles.last) == null)
        l10n.pplChainTop(name(roles.last)),
    ].join('. ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    return Semantics(
      container: true,
      label: _sentence(context),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: roles.length == 1 ? AppSpace.x3 : 0,
        runSpacing: AppSpace.x1,
        children: [
          for (final (i, id) in roles.indexed)
            // Kept with the name it leads to when the line wraps.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (i > 0) const _Link(),
                Flexible(
                  child: Text(
                    roleName(l10n, state, id),
                    style: id == state.myRoleId ? type.bodyStrong : type.body,
                  ),
                ),
              ],
            ),
          if (roles.length == 1)
            Text(l10n.pplCompletesDirectly, style: type.caption),
        ],
      ),
    );
  }
}

/// A hairline that ends in an arrowhead, along the reading direction.
class _Link extends StatelessWidget {
  const _Link();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      // The arrowhead brings some room of its own.
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.x2,
        end: AppSpace.x1,
      ),
      child: Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpace.x2),
            child: SizedBox(
              width: AppSpace.x6,
              height: 1,
              child: ColoredBox(color: colors.lineStrong),
            ),
          ),
          Icon(
            AppIcons.chevronEnd,
            size: AppIconSizes.md,
            color: colors.lineStrong,
          ),
        ],
      ),
    );
  }
}
