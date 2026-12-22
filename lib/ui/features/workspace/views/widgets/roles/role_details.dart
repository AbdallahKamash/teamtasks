import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// The name of a role and who it reports to. Every change goes straight into
/// the draft.
class RoleDetails extends ConsumerStatefulWidget {
  const RoleDetails({
    super.key,
    required this.workspaceId,
    required this.roleId,
  });

  final String workspaceId;
  final String roleId;

  @override
  ConsumerState<RoleDetails> createState() => _RoleDetailsState();
}

class _RoleDetailsState extends ConsumerState<RoleDetails> {
  late final TextEditingController _name;
  String? _managerError;

  RolesEditorViewModelProvider get _provider =>
      rolesEditorViewModelProvider(widget.workspaceId);

  /// The name with the spaces still being typed around it.
  String? _typedName(RolesEditorState state) =>
      state.edits.names[widget.roleId] ?? state.stored?.roles[widget.roleId];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: _typedName(ref.read(_provider)));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setManager(String? managerId) {
    final result = ref
        .read(_provider.notifier)
        .setManager(widget.roleId, managerId);
    setState(() => _managerError = result.feedback?.message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.roleId;
    final state = ref.watch(_provider.select(RolesOutline.new)).state;
    // Discarding, saving and other people change the name too.
    ref.listen(_provider.select(_typedName), (_, name) {
      if (name != null && name != _name.text) _name.text = name;
    });
    if (!state.setup.roles.containsKey(id)) return const SizedBox.shrink();

    final type = context.type;
    if (!state.canEdit(id)) {
      return Text(
        reportsToText(l10n, state, id),
        style: type.body.copyWith(color: context.colors.textSecondary),
      );
    }
    final issue = state.nameIssue(id);
    final manager = managerOf(state.setup, id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTTextField(
          label: l10n.pplRoleName,
          controller: _name,
          enabled: !state.saving,
          errorText: issue == null ? null : nameIssueText(l10n, issue),
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (name) => ref.read(_provider.notifier).rename(id, name),
        ),
        const SizedBox(height: AppSpace.x5),
        TTSelect<String>(
          label: l10n.pplReportsToLabel,
          value: manager,
          allowNone: true,
          noneLabel: l10n.pplReportsToNone,
          helper: manager == null ? null : l10n.pplReportsToHelp,
          errorText: _managerError,
          options: [
            for (final other in rolesTopDown(state.setup))
              if (other != id)
                TTOption(value: other, label: roleName(l10n, state, other)),
          ],
          onChanged: state.saving ? null : _setManager,
        ),
      ],
    );
  }
}
