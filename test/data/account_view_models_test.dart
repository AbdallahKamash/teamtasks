import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/auth/view_models/auth_view_model.dart';
import 'package:teamtasks/ui/features/auth/view_models/forgot_password_view_model.dart';
import 'package:teamtasks/ui/features/auth/view_models/verify_email_view_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/account_view_model.dart';
import 'package:teamtasks/ui/features/workspace/view_models/edit_workspace_view_model.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_scheme_view_model.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';

import '../helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late FakeUser user;
  late _GatedAuth auth;
  late _FakeTransition transition;

  setUp(() {
    db = FakeFirebaseFirestore();
    user = FakeUser('u1');
    auth = _GatedAuth(user);
    transition = _FakeTransition();
  });

  Future<ProviderContainer> start() async {
    SharedPreferences.setMockInitialValues({'app_locale_mode': 'en'});
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        fbAuthProvider.overrideWithValue(auth),
        fbFirestoreProvider.overrideWithValue(db),
        authTransitionProvider.overrideWithValue(transition),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authStateProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  group('verifying the email', () {
    setUp(() {
      user
        ..emailVerified = false
        ..tokenVerified = false
        ..verifiedOnServer = false;
    });

    test('enters the app with a new token', () async {
      user.verifiedOnServer = true;
      transition.onEnter = () => user.calls.add('enter');
      final container = await start();
      container.listen(verifyEmailViewModelProvider, (_, _) {});
      await container
          .read(verifyEmailViewModelProvider.notifier)
          .checkVerified();
      expect(user.calls.where((c) => c != 'sendEmailVerification'), [
        'reload',
        'getIdToken(true)',
        'enter',
      ]);
      expect(
        container.read(verifyEmailViewModelProvider).feedback?.tone,
        FeedbackTone.success,
      );
    });

    test('says when it is not verified yet', () async {
      final container = await start();
      container.listen(verifyEmailViewModelProvider, (_, _) {});
      final vm = container.read(verifyEmailViewModelProvider.notifier);
      await vm.checkVerified();
      final ui = container.read(verifyEmailViewModelProvider);
      expect(ui.feedback?.tone, FeedbackTone.info);
      expect(ui.isChecking, isFalse);
    });

    test('leaving during a check or a first email is safe', () async {
      final container = await start();
      final sub = container.listen(verifyEmailViewModelProvider, (_, _) {});
      final vm = container.read(verifyEmailViewModelProvider.notifier);
      final check = vm.checkVerified();
      final resend = vm.resendEmail();
      sub.close();
      container.invalidate(verifyEmailViewModelProvider);
      await Future.wait([check, resend]);
      await pumpEventQueue();
      expect(transition.entered, 0);
    });
  });

  test('a sign-in that outlives its screen still reports', () async {
    final container = await start();
    transition.signInError = FirebaseAuthException(code: 'wrong-password');
    final sub = container.listen(authViewModelProvider, (_, _) {});
    final result = container
        .read(authViewModelProvider.notifier)
        .submitLogin(email: 'a@b.com', password: 'secret12');
    sub.close();
    container.invalidate(authViewModelProvider);
    expect((await result).feedback?.tone, FeedbackTone.error);
  });

  test('a reset email that outlives its screen still reports', () async {
    final container = await start();
    final sub = container.listen(forgotPasswordViewModelProvider, (_, _) {});
    final result = container
        .read(forgotPasswordViewModelProvider.notifier)
        .submit('a@b.com');
    sub.close();
    container.invalidate(forgotPasswordViewModelProvider);
    auth.resetEmail.complete();
    expect((await result).ok, isTrue);
  });

  group('account', () {
    test('a wrong current password marks that field', () async {
      final container = await start();
      container.listen(accountViewModelProvider, (_, _) {});
      final vm = container.read(accountViewModelProvider.notifier);
      final result = await vm.changePassword(
        currentPassword: 'nope',
        newPassword: 'better12',
      );
      expect(result.ok, isFalse);
      expect(result.feedback?.title, 'Wrong password');
      final ui = container.read(accountViewModelProvider);
      expect((ui.isBusy, ui.currentPasswordError), (false, true));

      expect(
        (await vm.changePassword(
          currentPassword: 'secret',
          newPassword: 'secret',
        )).ok,
        isFalse,
      );
      expect(container.read(accountViewModelProvider).newPasswordError, isTrue);
      expect(
        (await vm.changePassword(
          currentPassword: 'secret',
          newPassword: 'better12',
        )).ok,
        isTrue,
      );
    });

    test('a blocked deletion names the workspaces', () async {
      transition.deleteError = const AccountDeletionBlockedException([
        BlockingWorkspace(id: 'w1', name: 'Design', isLastAdmin: true),
      ]);
      final container = await start();
      container.listen(accountViewModelProvider, (_, _) {});
      final result = await container
          .read(accountViewModelProvider.notifier)
          .deleteAccount(currentPassword: 'secret');
      expect(result.feedback?.message, contains('Design'));
      expect(
        container.read(accountViewModelProvider).blockingWorkspaces.single.id,
        'w1',
      );
    });
  });

  group('workspace', () {
    const permissions = {
      'admin': {'workspace_delete': true, 'people_edit': true},
      'lead': {'people_edit': true, 'people_add': true, 'roles_edit': true},
      'dev': {'people_edit': false},
    };
    final workspace = WorkspaceModel(
      id: 'w1',
      name: 'Team',
      color: '#7C3AED',
      createdAt: DateTime(2026),
      roles: const {'admin': 'Admin', 'lead': 'Lead', 'dev': 'Dev'},
    );
    WorkspaceMemberModel member(String uid, String role) =>
        WorkspaceMemberModel(
          uid: uid,
          email: '$uid@test.com',
          displayName: uid,
          roleId: role,
          joinedAt: DateTime(2026),
        );
    late List<WorkspaceMemberModel> members;

    Future<ProviderContainer> startAs(String role) async {
      members = [
        member('u1', role),
        member('u2', 'dev'),
        member('u3', 'admin'),
      ];
      await db.doc('workspaces/w1').set({
        'name': 'Team',
        'color': '#7C3AED',
        'roles': workspace.roles,
        'rolePermissions': permissions,
      });
      for (final m in members) {
        await db.doc('workspaces/w1/members/${m.uid}').set({
          'uid': m.uid,
          'email': m.email,
          'displayName': m.displayName,
          'roleId': m.roleId,
        });
      }
      final container = await start();
      container
        ..listen(selectedWorkspaceIdProvider, (_, _) {})
        ..listen(assignableRolesProvider('w1'), (_, _) {})
        ..listen(workspaceUsersViewModelProvider('w1'), (_, _) {});
      await pumpEventQueue(times: 100);
      return container;
    }

    Future<String?> roleOf(String uid) async =>
        (await db.doc('workspaces/w1/members/$uid').get()).data()?['roleId']
            as String?;

    test('only roles within one\'s own are offered', () async {
      final container = await startAs('lead');
      expect(container.read(assignableRolesProvider('w1')).keys, [
        'lead',
        'dev',
      ]);
    });

    test('role changes the rules refuse are explained, not sent', () async {
      final container = await startAs('lead');
      final vm = container.read(workspaceUsersViewModelProvider('w1').notifier);
      Future<ActionResult> change(int index, String role) =>
          vm.updateMemberRole(
            member: members[index],
            newRoleId: role,
            members: members,
            rolePermissions: permissions,
          );
      final own = await change(0, 'dev');
      final exceeds = await change(1, 'admin');
      final protected = await change(2, 'dev');
      expect(
        {
          for (final r in [own, exceeds, protected]) r.feedback?.message,
        }.length,
        3,
      );
      expect([own.ok, exceeds.ok, protected.ok], everyElement(isFalse));
      expect(await roleOf('u2'), 'dev');
      expect((await change(1, 'lead')).ok, isTrue);
      expect(await roleOf('u2'), 'lead');
    });

    test('leaving deselects the workspace; an admin cannot leave', () async {
      final container = await startAs('lead');
      await container.read(selectedWorkspaceIdProvider.notifier).select('w1');
      final vm = container.read(workspaceUsersViewModelProvider('w1').notifier);
      expect((await vm.leave()).ok, isTrue);
      expect(await roleOf('u1'), isNull);
      expect(container.read(selectedWorkspaceIdProvider), isNull);
    });

    test('an admin is told to hand over or delete', () async {
      final container = await startAs('admin');
      final result = await container
          .read(workspaceUsersViewModelProvider('w1').notifier)
          .leave();
      expect(result.ok, isFalse);
      expect(await roleOf('u1'), 'admin');
    });

    test('deleting it deselects it although the screen is gone', () async {
      final container = await startAs('admin');
      await container.read(selectedWorkspaceIdProvider.notifier).select('w1');
      final provider = editWorkspaceViewModelProvider(workspace);
      final sub = container.listen(provider, (_, _) {});
      final result = container.read(provider.notifier).deleteWorkspace();
      sub.close();
      container.invalidate(provider);
      expect((await result).ok, isTrue);
      expect(container.read(selectedWorkspaceIdProvider), isNull);
    });

    test('a role save that would be refused says why', () async {
      final container = await startAs('lead');
      final provider = workspaceSchemeViewModelProvider(workspace);
      container.listen(provider, (_, _) {});
      await pumpEventQueue(times: 100);
      final vm = container.read(provider.notifier)
        ..setPermission('dev', 'tasks_add', true);
      final result = await vm.save();
      expect(result.ok, isFalse);
      final stored = await db.doc('workspaces/w1').get();
      expect(stored.data()?['rolePermissions'], permissions);

      vm
        ..setPermission('dev', 'tasks_add', false)
        ..setPermission('dev', 'people_add', true);
      expect((await vm.save()).ok, isTrue);
    });
  });
}

class _GatedAuth extends FakeAuth {
  _GatedAuth(super.user);

  final resetEmail = Completer<void>();

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) => resetEmail.future;
}

class _FakeTransition extends Fake implements AuthTransition {
  int entered = 0;
  void Function()? onEnter;
  Exception? signInError;
  Exception? deleteError;

  @override
  Future<bool> enterApp() async {
    entered++;
    onEnter?.call();
    return true;
  }

  @override
  Future<bool> signIn(Future<void> Function() credentials) async {
    await pumpEventQueue();
    if (signInError case final error?) throw error;
    return true;
  }

  @override
  Future<bool> deleteAccount({required String currentPassword}) async {
    if (deleteError case final error?) throw error;
    return true;
  }
}
