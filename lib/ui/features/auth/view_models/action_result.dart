import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/services/error_messages.dart';

enum FeedbackTone { success, info, warning, error }

/// Something to tell the user once an action has finished. The view decides
/// how to show it.
@immutable
class ActionFeedback {
  const ActionFeedback(this.tone, this.title, [this.message]);

  factory ActionFeedback.failure(
    AuthFailure failure, {
    FeedbackTone tone = FeedbackTone.error,
  }) => ActionFeedback(tone, failure.title, failure.message);

  final FeedbackTone tone;
  final String title;
  final String? message;
}

/// How a view model action ended. [feedback] is null when there is nothing to
/// say, for example because the action was already running.
@immutable
class ActionResult<T extends Object> {
  const ActionResult.success({this.value, this.feedback}) : ok = true;

  const ActionResult.failure([this.feedback, this.value]) : ok = false;

  /// Nothing happened, and there is nothing to report.
  const ActionResult.ignored() : ok = false, feedback = null, value = null;

  final bool ok;
  final T? value;
  final ActionFeedback? feedback;
}
