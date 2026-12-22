import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/notifications/view_models/invitation_detail_view_model.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/decline_invitation_dialog.dart';

class NotificationDetailScreen extends ConsumerWidget {
  const NotificationDetailScreen({super.key, required this.assignment});

  final PendingAssignmentModel assignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(currentUserDataProvider);
    final workspaceAsync = ref.watch(
      workspaceByIdProvider(assignment.workspaceId),
    );
    final isProcessing = ref.watch(
      invitationDetailViewModelProvider(assignment.id),
    );
    final vm = ref.read(
      invitationDetailViewModelProvider(assignment.id).notifier,
    );
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.invitationDetailTitle),
      ),
      body: SafeArea(
        child: workspaceAsync.when(
          data: (workspace) {
            if (workspace == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l10n.invitationWorkspaceMissing),
                ),
              );
            }

            final roleTitle =
                workspace.roles?[assignment.roleId] ?? assignment.roleId;
            final wsColor = ColorUtils.parseHexColor(workspace.color);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: wsColor.withValues(alpha: 0.28),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: AppAvatar(
                            name: workspace.name,
                            imageUrl: workspace.logoUrl,
                            radius: 56,
                            backgroundColor: wsColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        workspace.name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (workspace.description != null &&
                          workspace.description!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          workspace.description!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: semantic.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                      Divider(
                        height: AppSpacing.xl,
                        color: semantic.borderSubtle,
                      ),
                      _DetailRow(
                        label: l10n.invitationSenderLabel,
                        value: assignment.inviterName,
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DetailRow(
                        label: l10n.invitationRoleLabel,
                        value: roleTitle,
                        icon: Icons.badge_outlined,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: l10n.invitationAcceptJoin,
                        isLoading: isProcessing,
                        onPressed: () async {
                          final result = await vm.accept(assignment);
                          showFeedbackToast(result.feedback);
                          if (result.ok && context.mounted) {
                            ref.read(routerProvider).go(AppRoutes.home);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppDangerButton(
                        label: l10n.invitationRejectAction,
                        isLoading: isProcessing,
                        onPressed: () async {
                          final confirmed = await confirmDeclineInvitation(
                            context,
                            workspaceName: workspace.name,
                          );
                          if (!confirmed) return;
                          final result = await vm.reject(assignment.id);
                          showFeedbackToast(result.feedback);
                          if (result.ok && context.mounted) {
                            ref.read(routerProvider).pop();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const FormDetailSkeleton(),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 56,
                    color: semantic.danger,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.invitationLoadError),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(
                      workspaceByIdProvider(assignment.workspaceId),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.retryLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: semantic.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Icon(icon, color: semantic.textMuted, size: 20),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: semantic.textMuted,
                ),
              ),
              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}
