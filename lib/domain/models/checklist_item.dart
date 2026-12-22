import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/json_readers.dart';

part 'checklist_item.freezed.dart';

/// One step of a task's checklist, stored inside the task document.
@freezed
abstract class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required String id,
    required String title,
    @Default(false) bool done,
  }) = _ChecklistItem;

  const ChecklistItem._();

  /// The most items a task may hold. The security rules enforce it too.
  static const int maxItems = 50;

  /// The longest item title, in characters. Only [validateChecklist] checks it:
  /// the security rules cannot look inside list items.
  static const int maxTitleLength = 200;

  /// Reads a stored checklist, skipping entries that are not a map or have no
  /// title. An entry without an id gets one from its position, so the same
  /// document always produces the same items.
  static List<ChecklistItem> listFromJson(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final (index, entry) in raw.indexed)
        if (entry is Map)
          if (entry['title'] case final String title
              when title.trim().isNotEmpty)
            ChecklistItem(
              id: switch (readString(entry['id'])) {
                '' => 'item-$index',
                final id => id,
              },
              title: title,
              done: entry['done'] == true,
            ),
    ];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title.trim(),
    'done': done,
  };
}

/// Why a checklist cannot be saved.
enum ChecklistProblem { tooManyItems, emptyTitle, titleTooLong, duplicateId }

/// The first problem that stops [items] from being saved, or null when the
/// checklist is valid. Titles are measured trimmed, as they are stored.
ChecklistProblem? validateChecklist(List<ChecklistItem> items) {
  if (items.length > ChecklistItem.maxItems) {
    return ChecklistProblem.tooManyItems;
  }
  final ids = <String>{};
  for (final item in items) {
    final title = item.title.trim();
    if (title.isEmpty) return ChecklistProblem.emptyTitle;
    if (title.length > ChecklistItem.maxTitleLength) {
      return ChecklistProblem.titleTooLong;
    }
    if (!ids.add(item.id)) return ChecklistProblem.duplicateId;
  }
  return null;
}
