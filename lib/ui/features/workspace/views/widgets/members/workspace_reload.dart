import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';

/// Something done to one member, given the members and what each role may do.
typedef MemberAction =
    Future<ActionResult> Function(
      WorkspaceMemberModel member,
      List<WorkspaceMemberModel> members,
      Map<String, dynamic> rolePermissions,
    );

/// Loads the workspace again, after a failure or a pull to refresh. Completes
/// when it has arrived or failed; what was loaded before stays in view.
Future<void> reloadWorkspace(WidgetRef ref, String workspaceId) async {
  ref
    ..invalidate(workspacesProvider)
    ..invalidate(workspaceMembersProvider(workspaceId))
    ..invalidate(rolePermissionsProvider(workspaceId))
    ..invalidate(sentInvitationsProvider(workspaceId))
    ..invalidate(workspaceContextProvider(workspaceId));
  try {
    await ref
        .read(workspaceContextProvider(workspaceId).future)
        .timeout(kServerTimeout);
  } on Object {
    // The screen shows the error state, or keeps what it has.
  }
}

String workspaceErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NotAWorkspaceMember() => l10n.workspaceNotFound,
      final error? =>
        '${l10n.pplLoadError}. '
            '${describeAccountError(error, l10n).message}',
      null => l10n.pplLoadError,
    };
