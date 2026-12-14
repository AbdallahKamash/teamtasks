import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

/// 4/8dp spacing rhythm tokens used across the app.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Consistent corner radius tokens.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Standard micro-interaction duration tokens.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 360);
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

  static const light = AppSemanticColors(
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEEEEF2),
    borderSubtle: Color(0xFFE0E2E7),
    // WCAG AA >= 4.5:1 against both white and #F5F5F7.
    textMuted: Color(0xFF565961),
    success: Color(0xFF15803D),
    warning: Color(0xFFC2410C),
    info: Color(0xFF1D4ED8),
    danger: Color(0xFFDC2626),
    priorityNormal: Color(0xFF565961),
    prioritySuggestion: Color(0xFF0284C7),
    priorityUrgent: Color(0xFFD97706),
    priorityVeryUrgent: Color(0xFFDC2626),
  );

  static const dark = AppSemanticColors(
    surfaceElevated: Color(0xFF1B1D24),
    surfaceSubtle: Color(0xFF252832),
    borderSubtle: Color(0xFF333745),
    // WCAG AA >= 4.5:1 against dark surfaces.
    textMuted: Color(0xFFB3B7C4),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFB923C),
    info: Color(0xFF60A5FA),
    danger: Color(0xFFF87171),
    priorityNormal: Color(0xFF9CA3AF),
    prioritySuggestion: Color(0xFF38BDF8),
    priorityUrgent: Color(0xFFFBBF24),
    priorityVeryUrgent: Color(0xFFF87171),
  );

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
  Color color(BuildContext context) {
    final c = context.semanticColors;
    return switch (this) {
      TaskPriority.veryUrgent => c.priorityVeryUrgent,
      TaskPriority.urgent => c.priorityUrgent,
      TaskPriority.suggestion => c.prioritySuggestion,
      TaskPriority.normal => c.priorityNormal,
    };
  }
}

extension TaskStatusUi on TaskStatus {
  Color color(BuildContext context) {
    final c = context.semanticColors;
    return switch (this) {
      TaskStatus.assigned => c.info,
      TaskStatus.submittedForReview => c.warning,
      TaskStatus.underReview => Theme.of(context).colorScheme.primary,
      TaskStatus.completed => c.success,
      TaskStatus.rejected => c.danger,
    };
  }
}

extension NotificationTypeUi on NotificationType {
  (IconData, Color) visual(BuildContext context) {
    final c = context.semanticColors;
    return switch (this) {
      NotificationType.taskAssigned => (Icons.assignment_rounded, c.info),
      NotificationType.taskSubmitted => (Icons.rate_review_rounded, c.warning),
      NotificationType.taskApproved => (Icons.check_circle_rounded, c.success),
      NotificationType.taskRejected => (Icons.cancel_rounded, c.danger),
      NotificationType.info => (
        Icons.notifications_rounded,
        Theme.of(context).colorScheme.primary,
      ),
    };
  }
}
