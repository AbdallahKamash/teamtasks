/// Typed priority levels for tasks stored in Firestore.
enum TaskPriority {
  normal('normal', 'عادية'),
  suggestion('suggestion', 'اقتراح'),
  urgent('urgent', 'عاجلة'),
  veryUrgent('very_urgent', 'عاجلة جداً');

  const TaskPriority(this.value, this.label);

  final String value;
  final String label;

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
