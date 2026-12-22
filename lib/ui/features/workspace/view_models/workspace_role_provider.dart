import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

part 'workspace_role_provider.g.dart';

/// The user's role in a workspace. [title] is null for a member without one.
typedef WorkspaceRole = ({String? title});

/// The user's role in [workspace], null while it is not known.
///
/// Listens to the members of [workspace], so watch it only for workspaces that
/// are on screen.
@riverpod
WorkspaceRole? workspaceRole(Ref ref, WorkspaceModel workspace) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  final me = ref.watch(
    workspaceMembersProvider(
      workspace.id,
    ).select((a) => a.value?.where((m) => m.uid == uid).firstOrNull),
  );
  return me == null ? null : (title: workspace.roles?[me.roleId]);
}
