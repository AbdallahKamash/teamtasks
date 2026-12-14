import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

/// Shared shimmer box respecting [MediaQuery.disableAnimationsOf].
class AppSkeletonBox extends StatefulWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = AppRadii.sm,
    this.isCircle = false,
  });

  final double? width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  @override
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller?.dispose();
      _controller = null;
    } else {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1350),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final baseColor = semantic.surfaceSubtle;
    final highlightColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.65);

    final decorationBase = BoxDecoration(
      color: baseColor,
      shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: widget.isCircle
          ? null
          : BorderRadius.circular(widget.borderRadius),
    );

    final controller = _controller;
    if (controller == null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: DecoratedBox(decoration: decorationBase),
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value * 2 - 1; // [-1, 1]
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.isCircle
                ? null
                : BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.4 + t * 1.4, -0.2),
              end: Alignment(0.4 + t * 1.4, 0.2),
              colors: [
                baseColor,
                Color.lerp(baseColor, highlightColor, 0.9)!,
                baseColor,
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Compact pill placeholder matching the AppBar workspace switcher trigger.
class WorkspaceTriggerSkeleton extends StatelessWidget {
  const WorkspaceTriggerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: semantic.borderSubtle),
      ),
      child: const Row(
        children: [
          AppSkeletonBox(width: 24, height: 24, isCircle: true),
          SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppSkeletonBox(height: 12, borderRadius: AppRadii.pill),
          ),
          SizedBox(width: AppSpacing.xs),
          AppSkeletonBox(width: 14, height: 14, isCircle: true),
        ],
      ),
    );
  }
}

/// Skeleton mirroring a single `TaskItem` card cleanly without layout jump.
class TaskCardSkeleton extends StatelessWidget {
  const TaskCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: AppSkeletonBox(height: 16)),
                SizedBox(width: AppSpacing.sm),
                AppSkeletonBox(
                  width: 60,
                  height: 22,
                  borderRadius: AppRadii.pill,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                AppSkeletonBox(width: 18, height: 18, isCircle: true),
                SizedBox(width: AppSpacing.xs),
                AppSkeletonBox(width: 130, height: 12),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            AppSkeletonBox(height: 12),
            SizedBox(height: 6),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.72,
              child: AppSkeletonBox(height: 12),
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppSkeletonBox(width: 78, height: 22),
                AppSkeletonBox(width: 86, height: 11),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Responsive skeleton list/grid used while task streams hydrate initially.
class TaskListSkeleton extends StatelessWidget {
  const TaskListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1080
            ? 3
            : (constraints.maxWidth >= 700 ? 2 : 1);
        const spacing = AppSpacing.sm;
        final usableWidth = constraints.maxWidth - AppSpacing.md * 2;
        final itemWidth = columns <= 1
            ? usableWidth
            : ((usableWidth - spacing * (columns - 1)) / columns).clamp(
                200.0,
                double.infinity,
              );

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            88,
          ),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: List.generate(
              itemCount,
              (_) =>
                  SizedBox(width: itemWidth, child: const TaskCardSkeleton()),
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton list matching notification and invitation cards.
class NotificationListSkeleton extends StatelessWidget {
  const NotificationListSkeleton({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: itemCount,
          itemBuilder: (_, _) => const Card(
            margin: EdgeInsets.only(bottom: AppSpacing.sm),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSkeletonBox(width: 44, height: 44, isCircle: true),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(width: 170, height: 14),
                        SizedBox(height: AppSpacing.xs),
                        AppSkeletonBox(height: 12),
                        SizedBox(height: 6),
                        AppSkeletonBox(width: 90, height: 10),
                      ],
                    ),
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

/// Skeleton list matching workspace member cards.
class MembersListSkeleton extends StatelessWidget {
  const MembersListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: itemCount,
      itemBuilder: (_, _) => const Card(
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppSkeletonBox(width: 44, height: 44, isCircle: true),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(width: 140, height: 14),
                        SizedBox(height: 6),
                        AppSkeletonBox(width: 190, height: 11),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              AppSkeletonBox(
                width: 90,
                height: 22,
                borderRadius: AppRadii.pill,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered detail/form skeleton for deep-link route loaders and profile screens.
class FormDetailSkeleton extends StatelessWidget {
  const FormDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppSkeletonBox(
                              width: 72,
                              height: 24,
                              borderRadius: AppRadii.pill,
                            ),
                            AppSkeletonBox(
                              width: 84,
                              height: 24,
                              borderRadius: AppRadii.pill,
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.md),
                        AppSkeletonBox(width: 220, height: 18),
                        SizedBox(height: AppSpacing.sm),
                        AppSkeletonBox(height: 13),
                        SizedBox(height: 6),
                        AppSkeletonBox(height: 13),
                        SizedBox(height: 6),
                        AppSkeletonBox(width: 180, height: 13),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                AppSkeletonBox(height: 48, borderRadius: AppRadii.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
