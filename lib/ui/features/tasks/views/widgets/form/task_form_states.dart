import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Loads what the form needs of [workspaceId] again.
void retryWorkspaceContext(WidgetRef ref, String workspaceId) {
  ref
    ..invalidate(workspaceMembersProvider(workspaceId))
    ..invalidate(rolePermissionsProvider(workspaceId))
    ..invalidate(workspaceContextProvider(workspaceId));
}

/// The one message after a save. With [openTaskId] it offers to open the task.
///
/// Call it before the screen closes: the message outlives it.
void showTaskSaved(
  BuildContext context,
  WidgetRef ref, {
  required String message,
  String? openTaskId,
}) {
  final l10n = context.l10n;
  final offline =
      ref.read(networkStatusProvider) == AppConnectionStatus.offline;
  // Captured now: the button is pressed after this context is gone.
  final router = GoRouter.of(context);
  TTSnackbar.show(
    context,
    offline ? l10n.tfmSavedOffline : message,
    tone: TTSnackTone.success,
    actionLabel: openTaskId == null ? null : l10n.tfmOpen,
    onAction: openTaskId == null
        ? null
        : () => unawaited(router.push<void>(AppRoutes.taskDetail(openTaskId))),
  );
}

/// The outline of the form while it loads. Gives up after a while, so that a
/// request nobody answers does not look like progress for ever.
class TaskFormLoading extends StatefulWidget {
  const TaskFormLoading({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  State<TaskFormLoading> createState() => _TaskFormLoadingState();
}

class _TaskFormLoadingState extends State<TaskFormLoading> {
  Timer? _timer;
  bool _gaveUp = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() => _timer = Timer(
    kFirestoreReadTimeout,
    () => setState(() => _gaveUp = true),
  );

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gaveUp) {
      return TTErrorState(
        message: context.l10n.tfmLoadError,
        onRetry: () {
          setState(() => _gaveUp = false);
          _start();
          widget.onRetry();
        },
      );
    }
    return const TTSkeletonGroup(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: TTPage(
          reading: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: AppSpace.x5),
              _FieldSkeleton(labelWidth: 48),
              _FieldSkeleton(labelWidth: 88, height: 96),
              SizedBox(height: AppSpace.x6),
              _FieldSkeleton(labelWidth: 72),
              _FieldSkeleton(labelWidth: 72),
              _FieldSkeleton(labelWidth: 56),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldSkeleton extends StatelessWidget {
  const _FieldSkeleton({required this.labelWidth, this.height = 48});

  final double labelWidth;
  final double height;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.x5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TTSkeleton.line(width: labelWidth),
        const SizedBox(height: AppSpace.x2),
        TTSkeleton.box(height: height, width: double.infinity),
      ],
    ),
  );
}
