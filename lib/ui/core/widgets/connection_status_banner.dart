import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

/// Non-intrusive top status banner surfacing offline, syncing, or degraded
/// network states with an inline manual retry action.
class ConnectionStatusBanner extends ConsumerStatefulWidget {
  const ConnectionStatusBanner({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  ConsumerState<ConnectionStatusBanner> createState() =>
      _ConnectionStatusBannerState();
}

class _ConnectionStatusBannerState
    extends ConsumerState<ConnectionStatusBanner> {
  bool _rechecking = false;

  Future<void> _handleRetry() async {
    if (_rechecking) return;
    setState(() => _rechecking = true);
    try {
      await ref.read(networkStatusProvider.notifier).recheck();
      widget.onRetry?.call();
    } finally {
      if (mounted) setState(() => _rechecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(networkStatusProvider);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final semantic = context.semanticColors;
    final l10n = context.l10n;

    final Widget content = switch (status) {
      AppConnectionStatus.online => const SizedBox.shrink(),
      AppConnectionStatus.offline => _BannerSurface(
        color: semantic.warning,
        icon: Icons.cloud_off_rounded,
        message: l10n.networkOfflineBanner,
        trailing: TextButton(
          onPressed: _rechecking ? null : _handleRetry,
          child: _rechecking
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.refreshLabel),
        ),
      ),
      AppConnectionStatus.syncing => _BannerSurface(
        color: semantic.info,
        icon: Icons.sync_rounded,
        message: l10n.networkSyncingBanner,
      ),
      AppConnectionStatus.degraded => _BannerSurface(
        color: semantic.warning,
        icon: Icons.network_check_rounded,
        message: l10n.networkDegradedBanner,
        trailing: TextButton(
          onPressed: _rechecking ? null : _handleRetry,
          child: Text(l10n.refreshShort),
        ),
      ),
    };

    if (reduce) return content;
    return AnimatedSize(
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}

class _BannerSurface extends StatelessWidget {
  const _BannerSurface({
    required this.color,
    required this.icon,
    required this.message,
    this.trailing,
  });

  final Color color;
  final IconData icon;
  final String message;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border(
          bottom: BorderSide(color: color.withValues(alpha: 0.25)),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
