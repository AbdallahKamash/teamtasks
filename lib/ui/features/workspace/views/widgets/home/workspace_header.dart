import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

/// Which workspace this is: plate, name, the user's role and the description.
/// The plate and the name open the switcher where [canSwitch].
class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({
    super.key,
    required this.workspace,
    required this.role,
    this.isLoadingRole = false,
    this.canSwitch = false,
  });

  static const double _plateSize = 56;
  static const double _tagHeight = 20;
  static const double _tagWidth = 72;

  final WorkspaceModel workspace;

  /// The user's role; not shown when null.
  final String? role;
  final bool isLoadingRole;

  /// False where another switcher is in view, as in the sidebar.
  final bool canSwitch;

  @override
  Widget build(BuildContext context) {
    final description = workspace.description?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkspaceSwitcherHeading(
          workspace: workspace,
          plateSize: _plateSize,
          enabled: canSwitch,
        ),
        if (role != null || isLoadingRole) ...[
          const SizedBox(height: AppSpace.x3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: switch (role) {
              final role? => TTTag(label: role),
              null => const TTSkeletonGroup(
                child: TTSkeleton.box(width: _tagWidth, height: _tagHeight),
              ),
            },
          ),
        ],
        if (description.isNotEmpty) ...[
          const SizedBox(height: AppSpace.x4),
          _Description(description, key: ValueKey(workspace.id)),
        ],
      ],
    );
  }
}

/// Up to three lines, with a way to read the rest.
class _Description extends StatefulWidget {
  const _Description(this.text, {super.key});

  static const int _maxLines = 3;

  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  static const double _minTarget = 48;

  bool _expanded = false;

  bool _isCut(BuildContext context, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: _Description._maxLines,
    )..layout(maxWidth: width);
    final cut = painter.didExceedMaxLines;
    painter.dispose();
    return cut;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = DefaultTextStyle.of(context).style.merge(
      context.type.body.copyWith(color: context.colors.textSecondary),
    );
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NameText(
            widget.text,
            style: style,
            maxLines: _expanded ? null : _Description._maxLines,
          ),
          if (_isCut(context, style, constraints.maxWidth))
            Semantics(
              container: true,
              button: true,
              expanded: _expanded,
              child: TTTappable(
                borderRadius: AppShape.controlRadius,
                onTap: () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _minTarget,
                    minWidth: _minTarget,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      _expanded ? l10n.wspShowLess : l10n.wspShowMore,
                      style: context.type.label.copyWith(
                        color: context.colors.textPrimary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
