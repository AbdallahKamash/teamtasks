import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, collectionGroup, doc, getDocs, query, setDoc, where, writeBatch,
} from 'firebase/firestore';
import { as, assertDenied, createEnv, seed } from './helpers.js';
import { seedInvite, seedWorkspace, W } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
});
afterAll(async () => { await env.cleanup(); });

describe('my workspaces (collection-group query)', () => {
  it('lets users list only their own memberships', async () => {
    const mine = query(collectionGroup(as(env, 'dev'), 'members'), where('uid', '==', 'dev'));
    await assertSucceeds(getDocs(mine));
    const theirs = query(collectionGroup(as(env, 'eve'), 'members'), where('uid', '==', 'dev'));
    await assertDenied(getDocs(theirs));
  });
});

describe('users_workspaces (legacy)', () => {
  it("allows your own document but not anyone else's", async () => {
    await assertSucceeds(setDoc(doc(as(env, 'dev'), 'users_workspaces/dev'), { workspaces: [] }));
    await assertDenied(setDoc(doc(as(env, 'admin'), 'users_workspaces/dev'), { workspaces: [] }));
  });
});

describe('deleting a workspace (client cascade)', () => {
  it('succeeds in one batch for a workspace_delete holder', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    await seed(env, async (db) => {
      await setDoc(doc(db, 'tasks/t1'), {
        id: 't1', workspaceId: W, title: 'x', description: '', type: 'normal',
        assigneeId: 'dev', workerId: 'dev', creatorId: 'admin', status: 'assigned',
        createdAt: '2026-01-03T00:00:00.000', meta: null,
      });
      await setDoc(doc(db, 'notifications/n1'), {
        id: 'n1', userId: 'dev', workspaceId: W, title: 't', body: 'b',
        type: 'task_assigned', relatedId: 't1', createdAt: new Date(), isRead: false,
      });
      await setDoc(doc(db, 'notifications/n2'), {
        id: 'n2', userId: 'admin', workspaceId: W, title: 't', body: 'b',
        type: 'task_approved', relatedId: 't1', createdAt: new Date(), isRead: false,
      });
    });

    const db = as(env, 'admin');
    // The same reads the app makes before deleting.
    const members = await getDocs(collection(db, `workspaces/${W}/members`));
    const invites = await getDocs(query(collection(db, 'pending_assignments'), where('workspaceId', '==', W)));
    const tasks = await getDocs(query(collection(db, 'tasks'), where('workspaceId', '==', W)));
    // Other people's notifications are private, so only the caller's own go.
    const notes = await getDocs(query(collection(db, 'notifications'), where('workspaceId', '==', W), where('userId', '==', 'admin')));

    const batch = writeBatch(db);
    for (const d of [...invites.docs, ...tasks.docs, ...notes.docs, ...members.docs]) {
      batch.delete(d.ref);
    }
    batch.delete(doc(db, `workspaces/${W}`));
    if (notes.size !== 1) throw new Error('expected only the own notification');
    await assertSucceeds(batch.commit());
  });

  it('stays within the document-access limit for a large batch', async () => {
    await seed(env, async (db) => {
      for (let i = 0; i < 60; i++) {
        await setDoc(doc(db, `workspaces/${W}/members/m${i}`), {
          uid: `m${i}`, email: `m${i}@example.test`, displayName: 'm',
          roleId: i % 2 ? 'r_dev' : 'r_admin', pfp: null, joinedAt: 'x',
        });
      }
    });
    const db = as(env, 'admin');
    const batch = writeBatch(db);
    const members = await getDocs(collection(db, `workspaces/${W}/members`));
    members.docs.forEach((d) => batch.delete(d.ref));
    batch.delete(doc(db, `workspaces/${W}`));
    await assertSucceeds(batch.commit());
  });

  it('is refused for members without workspace_delete', async () => {
    const db = as(env, 'dev');
    const batch = writeBatch(db);
    batch.delete(doc(db, `workspaces/${W}/members/admin`));
    batch.delete(doc(db, `workspaces/${W}`));
    await assertDenied(batch.commit());
  });
});
