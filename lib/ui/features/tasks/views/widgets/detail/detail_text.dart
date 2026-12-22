import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';

/// [uid] by name. [whenNone] is said when there is nobody.
String personName(
  AppLocalizations l10n,
  WorkspaceContext workspace,
  String? uid, {
  String? whenNone,
}) {
  if (uid == null || uid.isEmpty) return whenNone ?? l10n.tdtUnassigned;
  final member = workspace.memberById(uid);
  if (member == null) return l10n.tdtFormerMember;
  return member.displayName.orPlaceholder(l10n.tdtUnknownPerson);
}

/// Keeps a name or a text in the other script from reordering the sentence
/// around it.
String isolated(String text) => '\u2068$text\u2069';

/// "2 h ago", or the date once that says more.
String relativeTime(AppLocalizations l10n, DateTime at, DateTime now) {
  final passed = now.difference(at);
  // A clock that is ahead of this one also counts as now.
  if (passed.inMinutes < 1) return l10n.timeJustNow;
  if (passed.inHours < 1) return l10n.tdtMinutesAgo(passed.inMinutes);
  if (passed.inDays < 1) return l10n.tdtHoursAgo(passed.inHours);
  if (passed.inDays < 7) return l10n.tdtDaysAgo(passed.inDays);
  final sameYear = at.toLocal().year == now.toLocal().year;
  return formatDate(
    at,
    sameYear
        ? DateFormat.MMMd(l10n.localeName)
        : DateFormat.yMMMd(l10n.localeName),
  );
}

String absoluteTime(AppLocalizations l10n, DateTime at) =>
    formatDate(at, DateFormat.yMMMEd(l10n.localeName).add_jm());

/// Digits are Western in both languages, like every number in the app.
String formatDate(DateTime at, DateFormat format) =>
    (format..useNativeDigits = false).format(at.toLocal());

/// Draws the signal colour of [child] in ink: for a line that already has its
/// one signal element, and for things that no longer need anybody.
class InInk extends StatelessWidget {
  const InInk({super.key, this.when = true, required this.child});

  final bool when;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    // Always present, so that a glyph keeps its state when [when] changes.
    return Theme(
      data: when
          ? theme.copyWith(
              extensions: [
                ...theme.extensions.values,
                colors.copyWith(
                  signal: colors.textPrimary,
                  signalText: colors.textSecondary,
                ),
              ],
            )
          : theme,
      child: child,
    );
  }
}
