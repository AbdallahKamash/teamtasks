import 'package:teamtasks/domain/services/task_query.dart';
import 'package:teamtasks/domain/services/task_sort.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

extension DueWindowLabel on DueWindow {
  String label(AppLocalizations l10n) => switch (this) {
    DueWindow.overdue => l10n.dsDataOverdueToday,
    DueWindow.today => l10n.dsDataDueToday,
    DueWindow.thisWeek => l10n.tslThisWeek,
    DueWindow.later => l10n.tslLater,
    DueWindow.noDate => l10n.tslNoDate,
  };
}

extension TaskSortLabel on TaskSort {
  String label(AppLocalizations l10n) => switch (this) {
    TaskSort.dueDate => l10n.tslSortDue,
    TaskSort.priority => l10n.tslPriority,
    TaskSort.newest => l10n.tslSortNewest,
    TaskSort.title => l10n.tslSortByTitle,
  };
}
