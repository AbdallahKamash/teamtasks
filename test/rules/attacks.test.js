// The attacks from the security review (guide step 66), each written as a
// signed-in user calling Firestore directly, bypassing the app's UI checks.
// All must be refused.
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertFails } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc,
  where, writeBatch,
} from 'firebase/firestore';
import { as, createEnv, seed } from './helpers.js';
import { memberDoc, PERMISSIONS, seedInvite, seedWorkspace, W } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
  await seed(env, async (db) => {
    await setDoc(doc(db, 'users/admin'), {
      email: 'admin@example.test', displayName: 'admin', pfp: '', dob: new Date(1990, 1, 1), createdAt: new Date(),
    });
    await setDoc(doc(db, 'tasks/t1'), {
      id: 't1', workspaceId: W, title: 'Secret plan', description: '', type: 'normal',
      assigneeId: 'admin', workerId: 'admin', creatorId: 'admin', status: 'assigned',
      createdAt: '2026-01-03T00:00:00.000', meta: null,
    });
  });
});
afterAll(async () => { await env.cleanup(); });

describe('C1: permissions enforced only in the UI', () => {
  it('a member without permissions cannot delete the workspace', async () => {
    await assertFails(deleteDoc(doc(as(env, 'dev'), `workspaces/${W}`)));
  });

  it('a member cannot grant their own role every permission', async () => {
    const all = Object.fromEntries(PERMISSIONS.map((p) => [p, true]));
    await assertFails(updateDoc(doc(as(env, 'dev'), `workspaces/${W}`), { 'rolePermissions.r_dev': all }));
  });

  it('a member cannot make themself admin', async () => {
    await assertFails(updateDoc(doc(as(env, 'dev'), `workspaces/${W}/members/dev`), { roleId: 'r_admin' }));
  });

  it("a member cannot edit or delete someone else's task", async () => {
    await assertFails(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { title: 'Mine now' }));
    await assertFails(deleteDoc(doc(as(env, 'dev'), 'tasks/t1')));
  });
});

describe('C2: reading other users\' private data', () => {
  it("cannot read another user's profile (email, birth date)", async () => {
    await assertFails(getDoc(doc(as(env, 'dev'), 'users/admin')));
  });

  it('cannot list users by email', async () => {
    await assertFails(getDocs(query(collection(as(env, 'dev'), 'users'), where('email', '==', 'admin@example.test'))));
  });

  it("an outsider cannot read a workspace's tasks", async () => {
    await assertFails(getDoc(doc(as(env, 'eve'), 'tasks/t1')));
  });
});

describe('C3: joining a workspace with a forged membership', () => {
  it('cannot join without an invitation', async () => {
    await assertFails(setDoc(doc(as(env, 'eve'), `workspaces/${W}/members/eve`), memberDoc('eve', 'r_admin')));
  });

  it('cannot upgrade the role on an invitation while joining', async () => {
    await seedInvite(env, 'eve', 'r_dev');
    await assertFails(setDoc(doc(as(env, 'eve'), `workspaces/${W}/members/eve`), memberDoc('eve', 'r_admin')));
  });

  it("cannot join using someone else's invitation", async () => {
    await seedInvite(env, 'sam', 'r_dev');
    await assertFails(setDoc(doc(as(env, 'eve'), `workspaces/${W}/members/eve`), memberDoc('eve', 'r_dev')));
  });

  it("cannot create a membership for another user", async () => {
    await seedInvite(env, 'sam', 'r_dev');
    await assertFails(setDoc(doc(as(env, 'eve'), `workspaces/${W}/members/sam`), memberDoc('sam', 'r_dev')));
  });
});

describe('C4: writing other users\' data', () => {
  it("cannot rewrite another user's workspace list", async () => {
    await assertFails(setDoc(doc(as(env, 'dev'), 'users_workspaces/admin'), { workspaces: [] }));
  });

  it('cannot send a notification to someone outside the workspace', async () => {
    await assertFails(setDoc(doc(as(env, 'dev'), 'notifications/n1'), {
      id: 'n1', userId: 'eve', workspaceId: W, title: 'Hi', body: 'Click this',
      type: 'info', relatedId: null, createdAt: new Date(), isRead: false,
    }));
  });

  it("cannot read or edit someone else's notifications", async () => {
    await seed(env, (db) => setDoc(doc(db, 'notifications/n1'), {
      id: 'n1', userId: 'admin', workspaceId: W, title: 'Hi', body: 'b',
      type: 'info', relatedId: null, createdAt: new Date(), isRead: false,
    }));
    await assertFails(getDoc(doc(as(env, 'dev'), 'notifications/n1')));
    await assertFails(updateDoc(doc(as(env, 'dev'), 'notifications/n1'), { isRead: true }));
  });
});

describe('H9: unverified email', () => {
  it('an unverified account claiming an invited address cannot join', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    const db = as(env, 'sam', { verified: false });
    const batch = writeBatch(db);
    batch.set(doc(db, `workspaces/${W}/members/sam`), memberDoc('sam', 'r_dev'));
    batch.delete(doc(db, `pending_assignments/${W}_sam@example.test`));
    await assertFails(batch.commit());
  });

  it('an unverified member is locked out of workspace data', async () => {
    await assertFails(getDoc(doc(as(env, 'dev', { verified: false }), `workspaces/${W}`)));
  });
});
