import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'workspace_form_view_model.g.dart';

/// The limits of the security rules.
const int kWorkspaceNameMaxLength = 80;
const int kWorkspaceDescriptionMaxLength = 250;

/// What the form holds.
@immutable
class WorkspaceDetails {
  const WorkspaceDetails({
    required this.name,
    required this.description,
    required this.color,
  });

  WorkspaceDetails.of(WorkspaceModel workspace)
    : name = workspace.name,
      description = workspace.description ?? '',
      color = ColorUtils.parseHexColor(workspace.color);

  final String name;
  final String description;
  final Color color;

  String get _hex => ColorUtils.colorToHex(color);
  String get _name => name.trim();
  String get _description => description.trim();

  /// Compares what would be saved.
  @override
  bool operator ==(Object other) =>
      other is WorkspaceDetails &&
      other._name == _name &&
      other._description == _description &&
      other._hex == _hex;

  @override
  int get hashCode => Object.hash(_name, _description, _hex);

  /// [latest] with the fields that differ from [seed], so that what somebody
  /// else changed meanwhile stays.
  WorkspaceModel applyTo(WorkspaceModel latest, WorkspaceDetails seed) =>
      latest.copyWith(
        name: _name == seed._name ? latest.name : _name,
        description: _description == seed._description
            ? latest.description
            : _description.isEmpty
            ? null
            : _description,
        color: _hex == seed._hex ? latest.color : _hex,
      );
}

/// Creates a workspace, or saves the one with [workspaceId]. The state is
/// whether that is going on.
@riverpod
class WorkspaceFormViewModel extends _$WorkspaceFormViewModel {
  /// How long to wait for a new workspace to show up in the user's list.
  static const _listPatience = Duration(seconds: 5);

  @override
  bool build(String? workspaceId) => false;

  /// Creates the workspace and selects it. Works offline.
  Future<ActionResult> create(WorkspaceDetails details) async {
    final user = ref.read(authStateProvider).value;
    if (state || user == null) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final profile = ref.read(currentUserDataProvider).value;
    final repository = ref.read(workspaceRepositoryProvider);
    final container = ref.container;
    final now = ref.read(clockProvider)();
    return _run(() async {
      final description = details._description;
      final id = await repository.createWorkspace(
        WorkspaceModel(
          id: '',
          name: details._name,
          color: details._hex,
          createdAt: now,
          description: description.isEmpty ? null : description,
        ),
        user.uid,
        profile?.displayName ?? user.displayName ?? l10n.defaultUserName,
        user.email ?? '',
        creatorPfp: profile?.pfp ?? user.photoURL,
      );
      await container.read(selectedWorkspaceIdProvider.notifier).select(id);
      // Going on earlier would show the previous workspace, or send someone
      // whose first one this is back to the start page.
      await _untilListed(container, id);
    }, failed: l10n.workspaceCreateErrorToast);
  }

  /// Saves what differs between [seed], which the form started from, and
  /// [details].
  Future<ActionResult> save(
    WorkspaceDetails details, {
    required WorkspaceDetails seed,
  }) async {
    final id = workspaceId;
    if (state || id == null) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final repository = ref.read(workspaceRepositoryProvider);
    final latest = ref.read(workspaceContextProvider(id)).value?.workspace;
    if (latest == null) return const ActionResult.ignored();
    if (details == seed) return const ActionResult.success();
    return _run(
      () => repository.updateWorkspace(details.applyTo(latest, seed)),
      failed: l10n.workspaceUpdateErrorToast,
    );
  }

  Future<ActionResult> _run(
    Future<void> Function() action, {
    required String failed,
  }) async {
    final l10n = ref.read(appLocalizationsProvider);
    state = true;
    try {
      await action();
      return const ActionResult.success();
    } on Object catch (e) {
      debugPrint('$failed: $e');
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          failed,
          describeAuthError(e, l10n).message,
        ),
      );
    } finally {
      if (ref.mounted) state = false;
    }
  }

  static Future<void> _untilListed(
    ProviderContainer container,
    String id,
  ) async {
    final listed = Completer<void>();
    final subscription = container.listen(workspacesProvider, (_, next) {
      final found = next.value?.any((w) => w.id == id) ?? false;
      if (found && !listed.isCompleted) listed.complete();
    }, fireImmediately: true);
    try {
      await listed.future.timeout(_listPatience, onTimeout: () {});
    } finally {
      subscription.close();
    }
  }
}
