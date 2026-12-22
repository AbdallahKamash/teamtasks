import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

// Legacy token names, kept as aliases over the Mistara tokens until the screens
// that use them are rewritten. New code imports `design_system/tokens`.

abstract final class AppSpacing {
  static const double xxs = AppSpace.x1;
  static const double xs = AppSpace.x2;
  static const double sm = AppSpace.x3;
  static const double md = AppSpace.x4;
  static const double lg = AppSpace.x6;
  static const double xl = AppSpace.x8;
  static const double xxl = AppSpace.x10;
}

abstract final class AppRadii {
  static const double sm = AppShape.control;
  static const double md = AppShape.control;
  static const double lg = AppShape.container;
  static const double xl = AppShape.sheet;
  static const double pill = AppShape.pill;
}

abstract final class AppDurations {
  static const Duration fast = AppMotion.fast;
  static const Duration medium = AppMotion.base;
  static const Duration slow = AppMotion.slow;
}

/// Semantic color tokens exposed via `Theme.of(context).extension<AppSemanticColors>()`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.borderSubtle,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.info,
    required this.danger,
    required this.priorityNormal,
    required this.prioritySuggestion,
    required this.priorityUrgent,
    required this.priorityVeryUrgent,
  });

  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color borderSubtle;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color info;
  final Color danger;
  final Color priorityNormal;
  final Color prioritySuggestion;
  final Color priorityUrgent;
  final Color priorityVeryUrgent;

  factory AppSemanticColors.fromTokens(AppColors c) => AppSemanticColors(
    surfaceElevated: c.surface,
    surfaceSubtle: c.surfaceSunken,
    borderSubtle: c.line,
    textMuted: c.textSecondary,
    success: c.positive,
    warning: c.caution,
    info: c.textPrimary,
    // The text-safe signal: legacy screens use it mostly for text.
    danger: c.signalText,
    priorityNormal: c.textSecondary,
    prioritySuggestion: c.textSecondary,
    priorityUrgent: c.textPrimary,
    priorityVeryUrgent: c.signal,
  );

  static final light = AppSemanticColors.fromTokens(AppColors.light);
  static final dark = AppSemanticColors.fromTokens(AppColors.dark);

  @override
  AppSemanticColors copyWith({
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? info,
    Color? danger,
    Color? priorityNormal,
    Color? prioritySuggestion,
    Color? priorityUrgent,
    Color? priorityVeryUrgent,
  }) {
    return AppSemanticColors(
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      danger: danger ?? this.danger,
      priorityNormal: priorityNormal ?? this.priorityNormal,
      prioritySuggestion: prioritySuggestion ?? this.prioritySuggestion,
      priorityUrgent: priorityUrgent ?? this.priorityUrgent,
      priorityVeryUrgent: priorityVeryUrgent ?? this.priorityVeryUrgent,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      priorityNormal: Color.lerp(priorityNormal, other.priorityNormal, t)!,
      prioritySuggestion: Color.lerp(
        prioritySuggestion,
        other.prioritySuggestion,
        t,
      )!,
      priorityUrgent: Color.lerp(priorityUrgent, other.priorityUrgent, t)!,
      priorityVeryUrgent: Color.lerp(
        priorityVeryUrgent,
        other.priorityVeryUrgent,
        t,
      )!,
    );
  }
}

extension ThemeSemanticX on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}

extension TaskPriorityUi on TaskPriority {
  Color color(BuildContext context) => switch (this) {
    TaskPriority.veryUrgent => context.colors.signal,
    TaskPriority.urgent => context.colors.textPrimary,
    TaskPriority.suggestion ||
    TaskPriority.normal => context.colors.textSecondary,
  };
}

extension TaskStatusUi on TaskStatus {
  Color color(BuildContext context) => switch (this) {
    TaskStatus.rejected => context.colors.signal,
    TaskStatus.completed => context.colors.textPrimary,
    TaskStatus.assigned ||
    TaskStatus.submittedForReview ||
    TaskStatus.underReview => context.colors.textSecondary,
  };
}

extension NotificationTypeUi on NotificationType {
  (IconData, Color) visual(BuildContext context) {
    final ink = context.colors.textPrimary;
    return switch (this) {
      NotificationType.taskAssigned => (Icons.assignment_outlined, ink),
      NotificationType.taskSubmitted => (Icons.rate_review_outlined, ink),
      NotificationType.taskApproved => (Icons.check_circle_outlined, ink),
      NotificationType.taskRejected => (
        Icons.cancel_outlined,
        context.colors.signal,
      ),
      NotificationType.info => (AppIcons.bell, ink),
    };
  }
}
