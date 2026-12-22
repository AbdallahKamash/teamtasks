import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';

/// [text] kept in its own direction inside a sentence of either language.
String isolate(String text) => '\u2068$text\u2069';

/// An email address, always left to right.
String isolateLtr(String text) => '\u2066$text\u2069';

/// The name to show for a member who may not have set one.
String memberName(AppLocalizations l10n, String displayName) =>
    displayName.orPlaceholder(l10n.memberFallback);

/// Shows what an action reported. Failures say what happened and why.
void showActionFeedback(BuildContext context, ActionFeedback? feedback) {
  if (feedback == null || !context.mounted) return;
  if (feedback.tone == FeedbackTone.success) {
    TTSnackbar.success(context, feedback.title);
    return;
  }
  final message = feedback.message;
  TTSnackbar.error(
    context,
    message == null ? feedback.title : '${feedback.title}. $message',
  );
}
