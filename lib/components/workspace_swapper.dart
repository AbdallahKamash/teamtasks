import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/widgets/marquee_text.dart';

class WorkspaceSwapper extends ConsumerStatefulWidget {
  const WorkspaceSwapper({super.key});

  @override
  ConsumerState<WorkspaceSwapper> createState() => _WorkspaceSwapperState();
}

class _WorkspaceSwapperState extends ConsumerState<WorkspaceSwapper>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _portal = OverlayPortalController();
  Size _targetSize = Size.zero;

  late final AnimationController _controller = AnimationController(
    duration: AppDurations.fast,
    vsync: this,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (_expanded) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    _targetSize = renderBox.size;
    _portal.show();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    setState(() => _expanded = true);
  }

  Future<void> _closeDropdown() async {
    if (!_portal.isShowing) return;
    if (mounted) setState(() => _expanded = false);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0;
    } else {
      await _controller.reverse();
    }
    if (mounted && !_expanded) _portal.hide();
  }

  Widget _buildDropdown(
    List<WorkspaceModel> workspaces,
    WorkspaceModel? selected,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final size = _targetSize;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: _closeDropdown,
            behavior: HitTestBehavior.translucent,
          ),
        ),
        Positioned(
          width: size.width,
          child: CompositedTransformFollower(
            link: _layerLink,
            offset: Offset(0, size.height),
            showWhenUnlinked: false,
            child: Material(
              color: Colors.transparent,
              child: SizeTransition(
                sizeFactor: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.easeOut,
                ),
                alignment: Alignment.topCenter,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppRadii.md),
                    ),
                    border: Border.all(color: semantic.borderSubtle),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final workspace in workspaces)
                          if (workspace.id != selected?.id)
                            _workspaceItem(workspace),
                        if (workspaces.length > 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.xxs,
                            ),
                            child: Divider(),
                          ),
                        _addWorkspaceTile(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final workspacesAsync = ref.watch(workspacesProvider);
    final selected = ref.watch(selectedWorkspaceProvider);
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    return PopScope(
      canPop: !_expanded,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _expanded) _closeDropdown();
      },
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (_) => _buildDropdown(
          workspacesAsync.value ?? const <WorkspaceModel>[],
          selected,
        ),
        child: workspacesAsync.when(
          loading: () => _loading(scheme),
          error: (_, _) => _error(semantic),
          data: (workspaces) {
            if (selected == null) {
              return Material(
                color: semantic.surfaceSubtle,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  side: BorderSide(color: semantic.borderSubtle),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  onTap: () => context.push(AppRoutes.addWorkspace),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: MarqueeText(
                            text: 'إضافة مساحة عمل جديدة',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: scheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final radius = _expanded
                ? const BorderRadius.vertical(top: Radius.circular(AppRadii.md))
                : BorderRadius.circular(AppRadii.md);

            return Semantics(
              button: true,
              label: 'تبديل مساحة العمل: ${selected.name}',
              child: CompositedTransformTarget(
                link: _layerLink,
                child: Material(
                  color: semantic.surfaceSubtle,
                  shape: RoundedRectangleBorder(
                    borderRadius: radius,
                    side: BorderSide(color: semantic.borderSubtle),
                  ),
                  child: InkWell(
                    borderRadius: radius,
                    onTap: _toggleDropdown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 22,
                            width: 22,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: ColorUtils.parseHexColor(selected.color),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: MarqueeText(
                              text: selected.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: _expanded ? -0.25 : 0,
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : AppDurations.fast,
                            child: Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: semantic.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _workspaceItem(WorkspaceModel workspace) {
    return InkWell(
      onTap: () async {
        await ref.read(selectedWorkspaceIdProvider.notifier).select(workspace.id);
        await _closeDropdown();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 10,
        ),
        child: Row(
          children: [
            Container(
              height: 22,
              width: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: ColorUtils.parseHexColor(workspace.color),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: MarqueeText(
                text: workspace.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addWorkspaceTile() {
    return InkWell(
      onTap: () async {
        await _closeDropdown();
        if (mounted) context.push(AppRoutes.addWorkspace);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 10,
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'إضافة مساحة عمل جديدة',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            Icon(
              Icons.add_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _loading(ColorScheme scheme) => Container(
    height: 44,
    decoration: BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadii.md),
    ),
    child: const Center(
      child: SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );

  Widget _error(AppSemanticColors semantic) => InkWell(
    borderRadius: BorderRadius.circular(AppRadii.md),
    onTap: () => ref.invalidate(workspacesProvider),
    child: Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: semantic.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.refresh_rounded, size: 16, color: semantic.danger),
          const SizedBox(width: 6),
          Text(
            'تعذّر التحميل',
            style: TextStyle(fontSize: 12, color: semantic.danger),
          ),
        ],
      ),
    ),
  );
}
