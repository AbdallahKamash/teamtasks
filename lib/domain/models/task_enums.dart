import 'package:teamtasks/l10n/app_localizations.dart';

/// Typed priority levels for tasks stored in Firestore.
enum TaskPriority {
  normal('normal', 'عادية'),
  suggestion('suggestion', 'اقتراح'),
  urgent('urgent', 'عاجلة'),
  veryUrgent('very_urgent', 'عاجلة جداً');

  const TaskPriority(this.value, this.label);

  final String value;
  final String label;

  String localizedLabel(AppLocalizations l10n) => switch (this) {
    TaskPriority.normal => l10n.priorityNormal,
    TaskPriority.suggestion => l10n.prioritySuggestion,
    TaskPriority.urgent => l10n.priorityUrgent,
    TaskPriority.veryUrgent => l10n.priorityVeryUrgent,
  };

  static TaskPriority fromValue(String? raw) {
    for (final priority in values) {
      if (priority.value == raw) return priority;
    }
    return TaskPriority.normal;
  }
}

/// Typed lifecycle statuses for tasks stored in Firestore.
enum TaskStatus {
  assigned('assigned', 'مُعينة'),
  submittedForReview('submitted_for_review', 'قيد المراجعة'),
  underReview('under_review', 'قيد التدقيق'),
  completed('completed', 'مكتملة'),
  rejected('rejected', 'مرفوضة');

  const TaskStatus(this.value, this.label);

  final String value;
  final String label;

  String localizedLabel(AppLocalizations l10n) => switch (this) {
    TaskStatus.assigned => l10n.statusAssigned,
    TaskStatus.submittedForReview => l10n.statusSubmittedForReview,
    TaskStatus.underReview => l10n.statusUnderReview,
    TaskStatus.completed => l10n.statusCompleted,
    TaskStatus.rejected => l10n.statusRejected,
  };

  bool get isCompleted => this == completed;
  bool get isPendingReview =>
      this == submittedForReview || this == underReview;
  bool get canWorkerSubmit => this == assigned || this == rejected;

  static TaskStatus fromValue(String? raw) {
    for (final status in values) {
      if (status.value == raw) return status;
    }
    return TaskStatus.assigned;
  }
}

/// Typed categories for in-app notifications stored in Firestore.
enum NotificationType {
  taskAssigned('task_assigned'),
  taskSubmitted('task_submitted'),
  taskApproved('task_approved'),
  taskRejected('task_rejected'),
  info('info');

  const NotificationType(this.value);

  final String value;

  static NotificationType fromValue(String? raw) {
    for (final kind in values) {
      if (kind.value == raw) return kind;
    }
    return NotificationType.info;
  }
}
