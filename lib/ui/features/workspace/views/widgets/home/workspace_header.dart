import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';

/// Which workspace this is: plate, name, the user's role and the description.
class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({
    super.key,
    required this.workspace,
    required this.role,
    this.isLoadingRole = false,
  });

  static const double _plateSize = 56;
  static const double _tagHeight = 20;
  static const double _tagWidth = 72;

  final WorkspaceModel workspace;

  /// The user's role; not shown when null.
  final String? role;
  final bool isLoadingRole;

  @override
  Widget build(BuildContext context) {
    final description = workspace.description?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The name follows right after it.
            ExcludeSemantics(
              child: WorkspacePlate(
                name: workspace.name,
                color: ColorUtils.parseHexColor(workspace.color),
                logoUrl: workspace.logoUrl,
                size: _plateSize,
              ),
            ),
            const SizedBox(width: AppSpace.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.x1,
                children: [
                  Semantics(
                    header: true,
                    child: Text(workspace.name, style: context.type.title),
                  ),
                  if (role case final role?)
                    TTTag(label: role)
                  else if (isLoadingRole)
                    const TTSkeletonGroup(
                      child: TTSkeleton.box(
                        width: _tagWidth,
                        height: _tagHeight,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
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
          Text(
            widget.text,
            style: style,
            maxLines: _expanded ? null : _Description._maxLines,
            overflow: _expanded ? null : TextOverflow.ellipsis,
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
