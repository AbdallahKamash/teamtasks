import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_flow.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/live_rows.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/written_text.dart';

/// What happened to the task and what was said about it, oldest first, as a
/// sliver.
class DetailActivity extends ConsumerWidget {
  const DetailActivity({
    super.key,
    required this.taskId,
    required this.workspace,
  });

  final String taskId;
  final WorkspaceContext workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activity = ref.watch(taskActivityProvider(taskId));
    final entries = activity.value
        // Written by a newer version of the app.
        ?.where((entry) => entry.type != TaskActivityType.unknown)
        .toList();
    final direct = selfCompletions(entries ?? const []);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: TTPage(
            reading: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.x3),
              child: TTSectionHeader(title: l10n.tdtActivity, margin: 0),
            ),
          ),
        ),
        if (entries == null)
          SliverToBoxAdapter(
            child: TTPage(
              reading: true,
              child: activity.hasError
                  ? _LoadError(
                      onRetry: () =>
                          ref.invalidate(taskActivityProvider(taskId)),
                    )
                  : const TTSkeletonGroup(
                      child: Column(
                        children: [
                          TTSkeletonRow(margin: 0, subtitle: false),
                          TTSkeletonRow(margin: 0),
                        ],
                      ),
                    ),
            ),
          )
        else if (entries.isEmpty)
          SliverToBoxAdapter(
            child: TTPage(
              reading: true,
              child: Text(
                l10n.tdtActivityEmpty,
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          )
        else
          LiveRows<TaskActivity>(
            groups: [(key: 'activity', items: entries)],
            idOf: (entry) => entry.id,
            inputsOf: (entry) => (entry, workspace, direct.contains(entry.id)),
            rowBuilder: (entry) => TTPage(
              reading: true,
              child: entry.type == TaskActivityType.comment
                  ? _Comment(
                      entry: entry,
                      author: _author(l10n, entry),
                      imageUrl: workspace.memberById(entry.authorId)?.pfp,
                      onDelete: entry.authorId == workspace.uid
                          ? () => unawaited(
                              ref
                                  .read(
                                    taskDetailViewModelProvider(
                                      taskId,
                                    ).notifier,
                                  )
                                  .deleteComment(entry.id),
                            )
                          : null,
                    )
                  : _Event(
                      entry: entry,
                      text: _sentence(
                        l10n,
                        entry,
                        completed: direct.contains(entry.id),
                      ),
                    ),
            ),
          ),
      ],
    );
  }

  /// The name of today, or the one stored with the entry when its author has
  /// left: the history has to stay readable.
  String _author(AppLocalizations l10n, TaskActivity entry) =>
      (workspace.memberById(entry.authorId)?.displayName ?? entry.authorName)
          .orPlaceholder(l10n.tdtFormerMember);

  String _sentence(
    AppLocalizations l10n,
    TaskActivity entry, {
    required bool completed,
  }) {
    final name = isolated(_author(l10n, entry));
    return switch (entry.type) {
      TaskActivityType.created => l10n.tdtEventCreated(name),
      TaskActivityType.submitted => l10n.tdtEventSubmitted(name),
      TaskActivityType.approved when completed => l10n.tdtEventCompleted(name),
      TaskActivityType.approved => l10n.tdtEventApproved(name),
      TaskActivityType.rejected => l10n.tdtEventRejected(name),
      TaskActivityType.reassigned => l10n.tdtEventReassigned(name),
      TaskActivityType.edited => l10n.tdtEventEdited(name),
      TaskActivityType.comment || TaskActivityType.unknown => name,
    };
  }
}

/// The column that glyphs and avatars share, so that all text starts on one
/// line.
const double _gutter = 24;

/// How long ago [entry] was, rebuilding only when that reads differently.
String _ago(AppLocalizations l10n, WidgetRef ref, TaskActivity entry) =>
    ref.watch(
      nowProvider.select((now) => relativeTime(l10n, entry.createdAt, now)),
    );

class _Event extends ConsumerWidget {
  const _Event({required this.entry, required this.text});

  final TaskActivity entry;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final style = context.type.label;
    final status = switch (entry.type) {
      TaskActivityType.created ||
      TaskActivityType.reassigned => TaskStatus.assigned,
      TaskActivityType.submitted => TaskStatus.submittedForReview,
      TaskActivityType.approved => TaskStatus.completed,
      TaskActivityType.rejected => TaskStatus.rejected,
      _ => null,
    };
    final lineHeight = MediaQuery.textScalerOf(
      context,
    ).scale(style.fontSize! * style.height!);
    return Tooltip(
      message: absoluteTime(l10n, entry.createdAt),
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        label: [
          text,
          absoluteTime(l10n, entry.createdAt),
        ].join(l10n.shellSemanticSeparator),
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _gutter,
                height: lineHeight,
                child: Center(
                  child: status == null
                      ? Icon(
                          AppIcons.edit,
                          size: AppIconSizes.sm,
                          color: colors.textTertiary,
                        )
                      // History needs nobody: no signal.
                      : InInk(child: StatusGlyph(status: status)),
                ),
              ),
              const SizedBox(width: AppSpace.x3),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: text,
                    children: [
                      TextSpan(
                        text: ' · ${_ago(l10n, ref, entry)}',
                        style: TextStyle(color: colors.textTertiary),
                      ),
                    ],
                  ),
                  style: style.tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Comment extends ConsumerWidget {
  const _Comment({
    required this.entry,
    required this.author,
    required this.imageUrl,
    required this.onDelete,
  });

  final TaskActivity entry;
  final String author;
  final String? imageUrl;

  /// Null for the comments of others.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final type = context.type;
    const inset = EdgeInsets.symmetric(vertical: AppSpace.x3);
    // The menu's target takes the space above the first line, so that its
    // glyph is level with the author.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: inset,
          child: ExcludeSemantics(
            child: TTAvatar(name: author, imageUrl: imageUrl, size: _gutter),
          ),
        ),
        const SizedBox(width: AppSpace.x3),
        Expanded(
          child: Padding(
            padding: inset,
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpace.x2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(author, style: type.bodyStrong),
                      Tooltip(
                        message: absoluteTime(l10n, entry.createdAt),
                        excludeFromSemantics: true,
                        child: Text(
                          _ago(l10n, ref, entry),
                          semanticsLabel: absoluteTime(l10n, entry.createdAt),
                          style: type.caption.tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x1),
                  WrittenText(entry.body, style: type.body),
                ],
              ),
            ),
          ),
        ),
        if (onDelete case final onDelete?)
          TTMenuButton<bool>(
            label: l10n.tdtCommentOptions,
            onSelected: (_) => onDelete(),
            items: [
              TTMenuItem(
                value: true,
                label: l10n.tdtDeleteComment,
                icon: AppIcons.delete,
                destructive: true,
              ),
            ],
          ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.x2,
      children: [
        Text(
          l10n.tdtActivityError,
          style: context.type.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        TTButton(
          label: l10n.dsLayoutTryAgain,
          variant: TTButtonVariant.secondary,
          size: TTButtonSize.sm,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
