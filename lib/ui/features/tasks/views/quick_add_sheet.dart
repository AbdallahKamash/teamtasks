// STUB — replaced in Phase 16.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_routes.dart';

/// Lets the user add a task to [workspaceId], or to the selected workspace
/// when it is null. Completes when they are done.
Future<void> showQuickAddSheet(BuildContext context, {String? workspaceId}) =>
    context.push<void>(AppRoutes.taskNew);
