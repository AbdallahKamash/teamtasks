import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/data/services/data_errors.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeFirebaseFirestore db;

  setUp(() => db = FakeFirebaseFirestore());

  AuthRepository repoFor(FakeUser user) => AuthRepository(FakeAuth(user), db);

  group('verification', () {
    test('a verified email replaces the token before reporting it', () async {
      final user = FakeUser('u1', emailVerified: false, verifiedOnServer: true);
      expect(await repoFor(user).refreshVerification(), isTrue);
      expect(user.calls, ['reload', 'getIdToken(true)']);
      expect(user.tokenVerified, isTrue);
    });

    test('an unverified email does not touch the token', () async {
      final user = FakeUser('u1', emailVerified: false);
      expect(await repoFor(user).refreshVerification(), isFalse);
      expect(user.calls, ['reload']);
    });

    test('at start, only a token that says unverified is replaced', () async {
      final stale = FakeUser('u1', tokenVerified: false);
      await repoFor(stale).ensureVerifiedToken(stale);
      expect(stale.calls, ['getIdToken(true)']);

      final fresh = FakeUser('u2');
      await repoFor(fresh).ensureVerifiedToken(fresh);
      expect(fresh.calls, isEmpty);
    });

    test('a failed refresh at start is not fatal', () async {
      final user = FakeUser('u1', tokenVerified: false)
        ..networkError = FirebaseAuthException(code: 'network-request-failed');
      await repoFor(user).ensureVerifiedToken(user);
      expect(user.tokenVerified, isFalse);
    });
  });

  group('updateUserMetadata', () {
    Future<Map<String, dynamic>?> profile() async =>
        (await db.collection('users').doc('u1').get()).data();

    test('a profile it has to create includes the email', () async {
      final user = FakeUser('u1', email: 'Sam@Test.com');
      await repoFor(user).updateUserMetadata(displayName: 'Sam');
      expect(await profile(), {'displayName': 'Sam', 'email': 'sam@test.com'});
    });

    test('an existing email is never changed: the rules refuse that', () async {
      await db.collection('users').doc('u1').set({'displayName': 'Old'});
      await repoFor(FakeUser('u1')).updateUserMetadata(displayName: 'Sam');
      expect(await profile(), {'displayName': 'Sam'});
    });

    test('is saved although the auth server is unreachable', () async {
      final user = FakeUser('u1')
        ..networkError = FirebaseAuthException(code: 'network-request-failed');
      await repoFor(user).updateUserMetadata(displayName: 'Sam');
      expect((await profile())?['displayName'], 'Sam');
    });

    test('a birth date is stored as that day, not as a local moment', () async {
      await repoFor(
        FakeUser('u1'),
      ).updateUserMetadata(dob: DateTime(1998, 5, 12));
      expect(
        ((await profile())?['dob'] as Timestamp).toDate().toUtc(),
        DateTime.utc(1998, 5, 12),
      );
    });

    test('the name reaches the member records', () async {
      final member = db.doc('workspaces/w1/members/u1');
      await member.set({'uid': 'u1', 'displayName': 'Old'});
      await repoFor(FakeUser('u1')).updateUserMetadata(displayName: 'Sam');
      await pumpEventQueue();
      expect((await member.get()).data()?['displayName'], 'Sam');
    });
  });

  group('changePassword', () {
    test('re-authenticates first', () async {
      final user = FakeUser('u1');
      await repoFor(
        user,
      ).changePassword(currentPassword: 'secret', newPassword: 'better');
      expect(user.calls, ['reauthenticate', 'updatePassword']);
      expect(user.password, 'better');
    });

    test('changes nothing when the current password is wrong', () async {
      final user = FakeUser('u1');
      await expectLater(
        repoFor(
          user,
        ).changePassword(currentPassword: 'nope', newPassword: 'better'),
        throwsA(isA<FirebaseAuthException>()),
      );
      expect(user.password, 'secret');
    });

    test('needs a connection', () {
      final user = FakeUser('u1')
        ..networkError = FirebaseAuthException(code: 'network-request-failed');
      expect(
        repoFor(
          user,
        ).changePassword(currentPassword: 'secret', newPassword: 'better'),
        throwsA(isA<NeedsConnectionException>()),
      );
    });
  });

  group('deleteAccount', () {
    Future<void> seedWorkspace(String id, {required bool admin}) async {
      await db.doc('workspaces/$id').set({
        'name': 'Team $id',
        'roles': {'r1': 'Role'},
        'rolePermissions': {
          'r1': {'workspace_delete': admin},
        },
      });
      await db.doc('workspaces/$id/members/u1').set({
        'uid': 'u1',
        'roleId': 'r1',
      });
    }

    Future<bool> exists(String path) async => (await db.doc(path).get()).exists;

    setUp(() async {
      await db.doc('users/u1').set({'email': 'u1@test.com'});
      await db.doc('email_lookup/u1@test.com').set({'uid': 'u1'});
      await db.doc('notifications/mine').set({'userId': 'u1'});
      await db.doc('notifications/theirs').set({'userId': 'u2'});
    });

    test('removes what the user owns, then the sign-in', () async {
      await seedWorkspace('w1', admin: false);
      final user = FakeUser('u1');
      final order = <String>[];
      await repoFor(user).deleteAccount(
        currentPassword: 'secret',
        beforeRemoval: () async => order.add(
          await exists('workspaces/w1/members/u1') ? 'before' : 'after',
        ),
      );

      expect(order, ['before']);
      expect(user.deleted, isTrue);
      expect(await exists('workspaces/w1/members/u1'), isFalse);
      expect(await exists('workspaces/w1'), isTrue);
      expect(await exists('users/u1'), isFalse);
      expect(await exists('email_lookup/u1@test.com'), isFalse);
      expect(await exists('notifications/mine'), isFalse);
      expect(await exists('notifications/theirs'), isTrue);
    });

    test('lists every blocking workspace and removes nothing', () async {
      await seedWorkspace('w1', admin: false);
      await seedWorkspace('w2', admin: true);
      final user = FakeUser('u1');
      await expectLater(
        repoFor(user).deleteAccount(currentPassword: 'secret'),
        throwsA(
          isA<AccountDeletionBlockedException>().having(
            (e) => e.workspaces.map((w) => (w.id, w.name, w.isLastAdmin)),
            'workspaces',
            [('w2', 'Team w2', true)],
          ),
        ),
      );
      expect(user.deleted, isFalse);
      expect(await exists('workspaces/w1/members/u1'), isTrue);
      expect(await exists('users/u1'), isTrue);
    });

    test('a wrong password removes nothing', () async {
      final user = FakeUser('u1');
      await expectLater(
        repoFor(user).deleteAccount(currentPassword: 'nope'),
        throwsA(isA<FirebaseAuthException>()),
      );
      expect(user.deleted, isFalse);
      expect(await exists('users/u1'), isTrue);
    });
  });
}
