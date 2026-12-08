import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';

/// Shared empty state shown when the user does not belong to any workspace yet.
class NoWorkspaceView extends StatelessWidget {
  const NoWorkspaceView({super.key, this.onCreateWorkspace});

  final VoidCallback? onCreateWorkspace;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final l10n = context.l10n;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.workspaces_outline,
                  size: 44,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.noWorkspaceTitle,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.noWorkspaceSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: semantic.textMuted),
              ),
              if (onCreateWorkspace != null) ...[
                const SizedBox(height: AppSpacing.lg),
                AppPrimaryButton(
                  label: l10n.noWorkspaceButton,
                  icon: Icons.add_rounded,
                  onPressed: onCreateWorkspace,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
