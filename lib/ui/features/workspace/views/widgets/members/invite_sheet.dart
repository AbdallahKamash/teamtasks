import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';

/// Asks whom to invite and into which role. Returns the invited address, or
/// null when nothing was sent.
Future<String?> showInviteSheet(
  BuildContext context, {
  required String workspaceId,
}) => showTTSheet<String>(
  context,
  title: context.l10n.pplInviteTitle,
  builder: (_) => InviteForm(workspaceId: workspaceId),
);

class InviteForm extends ConsumerStatefulWidget {
  const InviteForm({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  ConsumerState<InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends ConsumerState<InviteForm> {
  final _email = TextEditingController();
  final _emailFocus = FocusNode();
  final _roleFocus = FocusNode();
  String? _roleId;
  String? _emailError;
  String? _roleError;

  /// Why sending failed, when neither field is to blame.
  String? _problem;

  @override
  void dispose() {
    _email.dispose();
    _emailFocus.dispose();
    _roleFocus.dispose();
    super.dispose();
  }

  String _describe(InviteIssue issue) {
    final l10n = context.l10n;
    return switch (issue) {
      InviteIssue.emailEmpty => l10n.pplErrEmailEmpty,
      InviteIssue.emailInvalid => l10n.pplErrEmailInvalid,
      InviteIssue.roleMissing => l10n.pplErrRole,
      InviteIssue.roleNotAllowed => l10n.acctRoleExceedsYoursMessage,
      InviteIssue.self => l10n.pplErrSelf,
      InviteIssue.alreadyMember => l10n.pplErrMember,
      InviteIssue.alreadyInvited => l10n.pplErrInvited,
      InviteIssue.noAccount => l10n.pplErrNoAccount,
    };
  }

  /// Shows every problem at once, where the view model stops at the first.
  bool _validate(String? roleId) {
    final email = _email.text.trim();
    final emailIssue = email.isEmpty
        ? InviteIssue.emailEmpty
        : ValidationService.isValidEmail(email)
        ? null
        : InviteIssue.emailInvalid;
    setState(() {
      _problem = null;
      _emailError = emailIssue == null ? null : _describe(emailIssue);
      _roleError = roleId == null ? _describe(InviteIssue.roleMissing) : null;
    });
    if (emailIssue != null) {
      _emailFocus.requestFocus();
    } else if (roleId == null) {
      _roleFocus.requestFocus();
    }
    return emailIssue == null && roleId != null;
  }

  /// Once the field takes input again after sending.
  void _refocus(FocusNode field) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) field.requestFocus();
      });

  bool get _isDirty => _email.text.trim().isNotEmpty || _roleId != null;

  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final discard = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.wspDiscardMessage,
      confirmLabel: l10n.wspDiscard,
      cancelLabel: l10n.wspKeepEditing,
      destructive: true,
    );
    if (discard && mounted) Navigator.pop(context);
  }

  Future<void> _send(String? roleId) async {
    if (!_validate(roleId)) return;
    final workspace = ref
        .read(workspaceContextProvider(widget.workspaceId))
        .value;
    if (workspace == null) return;
    final email = _email.text.trim().toLowerCase();
    final vm = ref.read(
      workspaceUsersViewModelProvider(widget.workspaceId).notifier,
    )..setInviteRole(roleId);
    final result = await vm.inviteUser(
      workspace: workspace.workspace,
      rawEmail: email,
      currentMembers: workspace.members,
    );
    if (!mounted) return;
    if (result.ok) {
      Navigator.pop(context, email);
      return;
    }
    final feedback = result.feedback;
    if (feedback == null) return;
    setState(() {
      switch (result.value) {
        case final InviteIssue issue when issue.isAboutRole:
          _roleError = _describe(issue);
          _refocus(_roleFocus);
        case final InviteIssue issue:
          _emailError = _describe(issue);
          _refocus(_emailFocus);
        default:
          _problem = feedback.message ?? feedback.title;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sending = ref.watch(
      workspaceUsersViewModelProvider(
        widget.workspaceId,
      ).select((s) => s.isInviting),
    );
    final roles = ref.watch(assignableRolesProvider(widget.workspaceId));
    final allRoles = ref.watch(
      workspaceContextProvider(
        widget.workspaceId,
      ).select((w) => w.value?.workspace.roles?.length ?? 0),
    );
    // With one choice there is nothing to choose.
    final roleId = roles.containsKey(_roleId)
        ? _roleId
        : roles.length == 1
        ? roles.keys.single
        : null;

    return PopScope(
      canPop: !sending && !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !sending) unawaited(_confirmLeave());
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TTTextField(
            label: l10n.authFieldEmail,
            controller: _email,
            focusNode: _emailFocus,
            autofocus: true,
            enabled: !sending,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => setState(() => _emailError = _problem = null),
            onSubmitted: (_) => unawaited(_send(roleId)),
          ),
          const SizedBox(height: AppSpace.x5),
          TTSelect<String>(
            label: l10n.pplRole,
            placeholder: l10n.pplRoleHint,
            focusNode: _roleFocus,
            value: roleId,
            errorText: _roleError,
            helper: roles.length < allRoles ? l10n.pplRolesLimited : null,
            options: [
              for (final MapEntry(:key, :value) in roles.entries)
                TTOption(value: key, label: value),
            ],
            onChanged: sending
                ? null
                : (value) => setState(() {
                    _roleId = value;
                    _roleError = null;
                  }),
          ),
          if (_problem case final problem?) ...[
            const SizedBox(height: AppSpace.x5),
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: context.type.label.copyWith(
                  color: context.colors.signalText,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.x6),
          TTButton(
            label: l10n.inviteSendButton,
            expand: true,
            loading: sending,
            onPressed: () => unawaited(_send(roleId)),
          ),
        ],
      ),
    );
  }
}
