import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/workspace/workspace_repo.dart';

export 'package:teamtasks/data/providers/notification_providers.dart';
export 'package:teamtasks/data/providers/repository_providers.dart'
    show
        notificationRepositoryProvider,
        taskRepositoryProvider,
        workspaceRepositoryProvider;
export 'package:teamtasks/data/providers/task_providers.dart';
export 'package:teamtasks/data/providers/workspace_providers.dart';

part 'workspace_prov.g.dart';

/// Legacy alias retained while feature screens migrate to MVVM ViewModels.
@riverpod
WorkspaceRepo workspaceRepo(Ref ref) {
  return WorkspaceRepo(ref.watch(fbFirestoreProvider));
}
