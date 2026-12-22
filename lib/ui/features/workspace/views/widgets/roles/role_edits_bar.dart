import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// Says that something is not saved yet, and saves or discards it. Takes no
/// room while there is nothing to save. For `Scaffold.bottomNavigationBar`.
class RoleEditsBar extends ConsumerStatefulWidget {
  const RoleEditsBar({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  ConsumerState<RoleEditsBar> createState() => _RoleEditsBarState();
}

class _RoleEditsBarState extends ConsumerState<RoleEditsBar>
    with SingleTickerProviderStateMixin {
  /// Below this much room above the keyboard, the field being typed in needs
  /// all of it. The bar is back once the keyboard is gone.
  static const double _minRoom = 280;

  RolesEditorViewModelProvider get _provider =>
      rolesEditorViewModelProvider(widget.workspaceId);

  static bool _isNeeded(RolesEditorState state) =>
      state.isDirty || state.saving;

  /// Up from the start on a page that opens with unsaved changes.
  late final _slide = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: _isNeeded(ref.read(_provider)) ? 1 : 0,
  );
  late final _curve = CurvedAnimation(
    parent: _slide,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exit,
  );

  @override
  void dispose() {
    _curve.dispose();
    _slide.dispose();
    super.dispose();
  }

  Future<void> _discard() async {
    final l10n = context.l10n;
    final vm = ref.read(_provider.notifier);
    final confirmed = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.pplDiscardMessage,
      confirmLabel: l10n.pplDiscard,
      cancelLabel: l10n.pplKeepEditing,
      destructive: true,
    );
    if (confirmed && mounted) vm.discard();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final result = await ref.read(_provider.notifier).save();
    if (mounted) showActionFeedback(context, result.feedback);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider.select(_isNeeded), (_, needed) {
      _slide.duration = AppMotion.resolve(context, AppMotion.base);
      unawaited(needed ? _slide.forward() : _slide.reverse());
    });
    final (needed, saving, busy) = ref.watch(
      _provider.select((s) => (_isNeeded(s), s.saving, s.isBusy)),
    );
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final room = MediaQuery.sizeOf(context).height - keyboard;
    final text = MediaQuery.textScalerOf(context).scale(10) / 10;
    if (keyboard > 0 && room < _minRoom * text) return const SizedBox.shrink();

    final bar = _bar(context, saving: saving, busy: busy);
    return AnimatedBuilder(
      animation: _slide,
      builder: (context, _) => _slide.isDismissed
          ? const SizedBox.shrink()
          : IgnorePointer(
              ignoring: !needed,
              child: ExcludeFocus(
                excluding: !needed,
                child: ExcludeSemantics(
                  excluding: !needed,
                  child: AppMotion.reduced(context)
                      ? FadeTransition(opacity: _slide, child: bar)
                      : SizeTransition(
                          sizeFactor: _curve,
                          alignment: AlignmentDirectional.topStart,
                          child: bar,
                        ),
                ),
              ),
            ),
    );
  }

  Widget _bar(
    BuildContext context, {
    required bool saving,
    required bool busy,
  }) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      // A bottom bar is not lifted above the keyboard by itself.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppBreakpoints.margin(context),
              vertical: AppSpace.x2,
            ),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: AppSpace.x3,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.pplUnsaved, style: context.type.label),
                ),
                Wrap(
                  spacing: AppSpace.x2,
                  children: [
                    TTButton(
                      label: l10n.pplDiscard,
                      variant: TTButtonVariant.ghost,
                      onPressed: busy ? null : () => unawaited(_discard()),
                    ),
                    TTButton(
                      label: l10n.pplSave,
                      loading: saving,
                      onPressed: busy ? null : () => unawaited(_save()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What other people changed in the roles being edited. Nothing when they did
/// not get in the way.
class RoleNotices extends ConsumerWidget {
  const RoleNotices({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final message = ref.watch(
      rolesEditorViewModelProvider(workspaceId).select(
        (s) => [
          if (s.conflicts.isNotEmpty)
            l10n.pplConflict(
              joinNames(l10n, [
                for (final id in s.conflicts) roleName(l10n, s, id),
              ]),
            ),
          if (s.gone.isNotEmpty)
            l10n.pplConflictDeleted(joinNames(l10n, s.gone)),
        ].join('\n'),
      ),
    );
    if (message.isEmpty) return const SizedBox.shrink();
    return TTBanner(
      tone: TTBannerTone.caution,
      message: message,
      onDismiss: ref
          .read(rolesEditorViewModelProvider(workspaceId).notifier)
          .dismissNotices,
    );
  }
}
