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
/// Comes from the user's own membership records, so it costs no listener per
/// workspace. Only one those do not tell about has its members read.
@riverpod
WorkspaceRole? workspaceRole(Ref ref, WorkspaceModel workspace) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return null;
  final role = watchOwnRole(ref, uid, workspace.id);
  return role.hasValue ? (title: workspace.roles?[role.value]) : null;
}
