import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump_app.dart';

/// Every permission, the hidden `messages_*` included.
Map<String, bool> allGranted() => {for (final k in allPermissionKeys) k: true};

/// A workspace whose base streams a test drives. Everything derived from them
/// (context, assignable roles) is the real thing.
///
/// Roles: Admin, over Lead, over Developer. Designer stands alone.
class PeopleFixture {
  PeopleFixture({
    this.me = 'sara',
    bool arabic = false,
    Map<String, dynamic>? permissions,
    Map<String, String>? roles,
    Map<String, String>? scheme,
    List<PendingAssignmentModel> invitations = const [],
  }) : _arabic = arabic {
    String t(String en, String ar) => arabic ? ar : en;
    WorkspaceMemberModel member(String uid, String name, String? role) =>
        WorkspaceMemberModel(
          uid: uid,
          email: '$uid@example.com',
          displayName: name,
          roleId: role,
          joinedAt: DateTime(2026),
        );
    workspaces = BehaviorSubject.seeded(
      WorkspaceModel(
        id: 'w1',
        name: t('Studio North', 'استوديو الشمال'),
        color: '#336699',
        createdAt: DateTime(2026),
        roles:
            roles ??
            {
              'admin': t('Admin', 'مدير'),
              'lead': t('Lead', 'قائد فريق'),
              'dev': t('Developer', 'مطور'),
              'design': t('Designer', 'مصمم'),
            },
        scheme: scheme ?? const {'lead': 'admin', 'dev': 'lead'},
      ),
    );
    members = BehaviorSubject.seeded([
      member('sara', t('Sara Ali', 'سارة علي'), 'admin'),
      member('omar', t('Omar Nabil', 'عمر نبيل'), 'lead'),
      member('ahmad', t('Ahmad Saleh', 'أحمد صالح'), 'dev'),
      member('lina', t('Lina Haddad', 'لينا حداد'), 'dev'),
      member('yusuf', t('Yusuf Karam', 'يوسف كرم'), null),
    ]);
    this.permissions = BehaviorSubject.seeded(
      permissions ??
          {
            'admin': allGranted(),
            'lead': {
              'tasks_add': true,
              'tasks_edit': true,
              'roles_edit': true,
              'people_add': true,
              'people_edit': true,
              'messages_add': true,
            },
            'dev': {'tasks_add': true, 'messages_edit': true},
            'design': <String, dynamic>{},
          },
    );
    this.invitations = BehaviorSubject.seeded(invitations);
  }

  // They live as long as the test.
  // ignore_for_file: close_sinks

  final String me;
  final bool _arabic;
  late final BehaviorSubject<WorkspaceModel> workspaces;
  late final BehaviorSubject<List<WorkspaceMemberModel>> members;
  late final BehaviorSubject<Map<String, dynamic>> permissions;
  late final BehaviorSubject<List<PendingAssignmentModel>> invitations;

  /// Set before pumping to make a source never answer.
  bool permissionsPending = false;
  Object? membersError;

  final membership = FakeMembership();
  final inviting = FakeInvitations();
  late final saving = FakeWorkspaces(this);

  /// What a retry or a refresh asked for.
  int memberLoads = 0;

  List<Override> get overrides => [
    authStateProvider.overrideWith((_) => Stream.value(FakeUser(me))),
    currentUserDataProvider.overrideWith((_) => Stream.value(null)),
    workspacesProvider.overrideWith((_) => workspaces.map((w) => [w])),
    workspaceMembersProvider('w1').overrideWith((_) {
      memberLoads++;
      final error = membersError;
      return error == null ? members.stream : Stream.error(error);
    }),
    rolePermissionsProvider('w1').overrideWith(
      (_) => permissionsPending ? const Stream.empty() : permissions.stream,
    ),
    sentInvitationsProvider('w1').overrideWith((_) => invitations.stream),
    membershipRepositoryProvider.overrideWithValue(membership),
    invitationRepositoryProvider.overrideWithValue(inviting),
    workspaceRepositoryProvider.overrideWithValue(saving),
    appLocalizationsProvider.overrideWithValue(
      lookupAppLocalizations(_arabic ? kArabic : kEnglish),
    ),
  ];
}

PendingAssignmentModel invitation(String email, {String role = 'dev'}) =>
    PendingAssignmentModel(
      id: 'w1_$email',
      workspaceId: 'w1',
      inviterName: 'Sara Ali',
      inviterId: 'sara',
      roleId: role,
      email: email,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
    );

class FakeMembership extends Fake implements MembershipRepository {
  final roleChanges = <(String, String?)>[];
  final removed = <String>[];
  Object? error;
  final Map<String, int> usage = {};
  int usageChecks = 0;

  @override
  Future<void> updateMemberRole(String _, String uid, String? role) async {
    if (error case final error?) throw error;
    roleChanges.add((uid, role));
  }

  @override
  Future<void> removeMemberFromWorkspace(String _, String uid) async {
    if (error case final error?) throw error;
    removed.add(uid);
  }

  @override
  Future<int> getActiveMembersCountForRole(String _, String role) async {
    usageChecks++;
    if (error case final error?) throw error;
    return usage[role] ?? 0;
  }
}

class FakeInvitations extends Fake implements InvitationRepository {
  final sent = <PendingAssignmentModel>[];
  final revoked = <String>[];
  final pending = <String>{};
  final accounts = <String>{'new@example.com'};
  Object? error;
  Completer<void>? gate;
  final Map<String, int> usage = {};

  @override
  Future<bool> isUserPending(String _, String email) async {
    await gate?.future;
    if (error case final error?) throw error;
    return pending.contains(email);
  }

  @override
  Future<UserModel?> getUserByEmail(String email) async =>
      accounts.contains(email)
      ? UserModel(uid: 'new', email: email, displayName: 'New')
      : null;

  @override
  Future<void> addPendingAssignment(PendingAssignmentModel invitation) async =>
      sent.add(invitation);

  @override
  Future<void> revokeInvitation(String id) async {
    if (error case final error?) throw error;
    revoked.add(id);
  }

  @override
  Future<int> getPendingAssignmentsCountForRole(String _, String role) async =>
      usage[role] ?? 0;
}

/// Like Firestore, shows a write to its listeners before the server has
/// answered, and takes it back when the server refuses.
class FakeWorkspaces extends Fake implements WorkspaceRepository {
  FakeWorkspaces(this._fixture);

  final PeopleFixture _fixture;
  final saves =
      <
        ({
          Map<String, String>? roles,
          Map<String, String>? scheme,
          Map<String, dynamic> permissions,
        })
      >[];
  Object? error;
  bool permissionsRevertFirst = false;
  Completer<void>? gate;

  @override
  Future<void> updateWorkspaceSchemeAndPermissions(
    WorkspaceModel workspace,
    Map<String, dynamic> perms,
  ) async {
    saves.add((
      roles: workspace.roles,
      scheme: workspace.scheme,
      permissions: perms,
    ));
    final before = (_fixture.workspaces.value, _fixture.permissions.value);
    _fixture.workspaces.add(workspace);
    _fixture.permissions.add(perms);
    await gate?.future;
    if (error case final error?) {
      // The refusal can arrive before the listeners hear of it.
      // Two listeners hear of it, one after the other.
      final undo = [
        () => _fixture.workspaces.add(before.$1),
        () => _fixture.permissions.add(before.$2),
      ];
      final [first, second] = permissionsRevertFirst
          ? undo.reversed.toList()
          : undo;
      Timer.run(() {
        first();
        Timer(const Duration(milliseconds: 5), second);
      });
      throw error;
    }
  }
}
