import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/account_view_model.dart';
import 'package:teamtasks/ui/features/settings/views/widgets/settings_page.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';

/// Says what deleting the account does, then either what stands in the way or
/// the form that does it.
class DeleteAccountScreen extends ConsumerWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(accountViewModelProvider.select((s) => s.isBusy));
    const gap = SizedBox(height: AppSpace.x6);

    return PopScope(
      canPop: !busy,
      child: SettingsPage(
        title: l10n.shellDeleteAccount,
        children: [
          Text(l10n.stgDeleteIntro, style: context.type.body),
          gap,
          TTSectionHeader(title: l10n.stgDeleteGoneTitle, margin: 0),
          _Consequence(l10n.stgDeleteGoneProfile),
          _Consequence(l10n.stgDeleteGoneMemberships),
          _Consequence(l10n.stgDeleteGoneInbox),
          gap,
          TTSectionHeader(title: l10n.stgDeleteStaysTitle, margin: 0),
          _Consequence(l10n.stgDeleteStaysTasks),
          _Consequence(l10n.stgDeleteStaysComments),
          const SizedBox(height: AppSpace.x8),
          const _Decision(),
        ],
      ),
    );
  }
}

class _Consequence extends StatelessWidget {
  const _Consequence(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => TTListRow(
    margin: 0,
    dense: true,
    // Read in full: no line limit.
    title: Text(text, maxLines: 100),
  );
}

class _Decision extends ConsumerWidget {
  const _Decision();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(usesPasswordProvider).value ?? true)) {
      return Text(context.l10n.stgNoPasswordDelete, style: context.type.body);
    }
    final found = ref.watch(accountDeletionBlocksProvider);
    // The refusal of an attempt is newer than the check made on opening.
    final refused = ref.watch(
      accountViewModelProvider.select((s) => s.blockingWorkspaces),
    );
    final blocks = refused.isNotEmpty ? refused : found.value ?? const [];
    if (blocks.isNotEmpty) {
      return _Blocked(blocks: blocks, checking: found.isLoading);
    }
    if (found.isLoading) {
      return const TTSkeletonGroup(
        child: Column(
          children: [TTSkeleton.line(), TTSkeleton.line(), TTSkeleton.line()],
        ),
      );
    }
    return const _DeleteForm();
  }
}

class _Blocked extends ConsumerWidget {
  const _Blocked({required this.blocks, required this.checking});

  final List<BlockingWorkspace> blocks;
  final bool checking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final workspaces = {
      for (final workspace
          in ref.watch(workspacesProvider).value ?? const <WorkspaceModel>[])
        workspace.id: workspace,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.stgBlockedTitle, style: context.type.heading),
        ),
        const SizedBox(height: AppSpace.x2),
        Text(
          l10n.stgBlockedMessage,
          style: context.type.body.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpace.x3),
        for (final block in blocks)
          TTListRow(
            margin: 0,
            leading: WorkspacePlate(
              name: block.name,
              color: ColorUtils.parseHexColor(
                workspaces[block.id]?.color,
                fallback: colors.textPrimary,
              ),
              logoUrl: workspaces[block.id]?.logoUrl,
            ),
            title: NameText(block.name),
            subtitle: Text(
              block.isLastAdmin
                  ? l10n.stgBlockedOnlyAdmin
                  : l10n.stgBlockedAdmin,
            ),
            trailing: Icon(
              AppIcons.chevronEnd,
              size: AppIconSizes.md,
              color: colors.textTertiary,
            ),
            onTap: () {
              unawaited(
                ref.read(selectedWorkspaceIdProvider.notifier).select(block.id),
              );
              context.go(AppRoutes.workspace);
            },
          ),
        const SizedBox(height: AppSpace.x8),
        _WhyOff(l10n.polCDeleteBlocked),
        Wrap(
          spacing: AppSpace.x3,
          runSpacing: AppSpace.x2,
          children: [
            TTButton(
              label: l10n.shellDeleteAccount,
              semanticLabel:
                  '${l10n.shellDeleteAccount}. ${l10n.polCDeleteBlocked}',
              variant: TTButtonVariant.destructive,
              size: TTButtonSize.lg,
              onPressed: null,
            ),
            TTButton(
              label: l10n.stgCheckAgain,
              variant: TTButtonVariant.secondary,
              size: TTButtonSize.lg,
              loading: checking,
              onPressed: () =>
                  ref.read(accountViewModelProvider.notifier).recheckDeletion(),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeleteForm extends ConsumerStatefulWidget {
  const _DeleteForm();

  @override
  ConsumerState<_DeleteForm> createState() => _DeleteFormState();
}

class _DeleteFormState extends ConsumerState<_DeleteForm> {
  final _password = TextEditingController();
  final _word = TextEditingController();
  final _passwordFocus = FocusNode();

  /// Why the last attempt failed, until something is changed.
  ActionFeedback? _failure;

  @override
  void dispose() {
    _password.dispose();
    _word.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool get _ready =>
      _password.text.isNotEmpty &&
      _word.text.trim() == context.l10n.stgDeleteWord;

  void _onEdited(String _) {
    setState(() => _failure = null);
    ref.read(accountViewModelProvider.notifier).clearFieldErrors();
  }

  Future<void> _delete() async {
    final result = await ref
        .read(accountViewModelProvider.notifier)
        .deleteAccount(currentPassword: _password.text);
    final feedback = result.feedback;
    if (feedback == null) return;
    final reason = feedback.message ?? feedback.title;
    if (!mounted) {
      // Either the account is gone and this is the welcome screen, or removing
      // it failed half-way and the user is back inside the app.
      TTSnackbar.showGlobal(
        reason,
        tone: result.ok ? TTSnackTone.neutral : TTSnackTone.error,
      );
      return;
    }
    if (result.ok) return TTSnackbar.show(context, reason);
    setState(() => _failure = feedback);
    if (ref.read(accountViewModelProvider).currentPasswordError) {
      _passwordFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(accountViewModelProvider);
    final failure = switch (_failure) {
      final failure? => failure.message ?? failure.title,
      null => null,
    };
    final ready = _ready;
    final needs = l10n.polCDeleteNeeds(isolate(l10n.stgDeleteWord));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.stgDeleteConfirmTitle, style: context.type.heading),
        ),
        const SizedBox(height: AppSpace.x4),
        TTTextField(
          label: l10n.stgCurrentPassword,
          controller: _password,
          focusNode: _passwordFocus,
          obscure: true,
          enabled: !state.isBusy,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.password],
          errorText: state.currentPasswordError ? failure : null,
          onChanged: _onEdited,
        ),
        const SizedBox(height: AppSpace.x6),
        TTTextField(
          label: l10n.stgDeleteTypeWord(l10n.stgDeleteWord),
          controller: _word,
          enabled: !state.isBusy,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          onChanged: _onEdited,
        ),
        if (failure != null && !state.currentPasswordError) ...[
          const SizedBox(height: AppSpace.x6),
          InlineError(failure),
        ],
        const SizedBox(height: AppSpace.x8),
        if (!ready) _WhyOff(needs),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TTButton(
            label: l10n.shellDeleteAccount,
            semanticLabel: ready ? null : '${l10n.shellDeleteAccount}. $needs',
            variant: TTButtonVariant.destructive,
            size: TTButtonSize.lg,
            loading: state.isBusy,
            onPressed: ready ? () => unawaited(_delete()) : null,
          ),
        ),
      ],
    );
  }
}

/// Why the button below is off. Screen readers hear it with the button.
class _WhyOff extends StatelessWidget {
  const _WhyOff(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x3),
      child: Text(reason, style: context.type.label),
    ),
  );
}
