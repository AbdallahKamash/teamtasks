import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';

/// Shows what a view model reported as a toast, for the screens the redesign
/// has not replaced yet.
void showFeedbackToast(ActionFeedback? feedback) {
  if (feedback == null) return;
  Toast.show(
    feedback.title,
    message: feedback.message,
    type: switch (feedback.tone) {
      FeedbackTone.success => ToastType.success,
      FeedbackTone.info => ToastType.info,
      FeedbackTone.warning => ToastType.warning,
      FeedbackTone.error => ToastType.error,
    },
  );
}
