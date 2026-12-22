import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';
import { as, assertDenied, createEnv, seed } from './helpers.js';
import { memberDoc, seedInvite, seedWorkspace, W } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
});
afterAll(async () => { await env.cleanup(); });

const invite = (email, overrides = {}) => ({
  id: `${W}_${email}`,
  workspaceId: W,
  inviterName: 'admin',
  inviterId: 'admin',
  roleId: 'r_dev',
  email,
  createdAt: '2026-01-02T00:00:00.000',
  inviteeId: null,
  ...overrides,
});

describe('invitations', () => {
  it('needs people_add, the fixed id and a defined role', async () => {
    const id = `${W}_sam@example.test`;
    await assertDenied(setDoc(doc(as(env, 'dev'), `pending_assignments/${id}`), invite('sam@example.test', { inviterId: 'dev' })));
    await assertDenied(setDoc(doc(as(env, 'admin'), 'pending_assignments/random-id'), invite('sam@example.test', { id: 'random-id' })));
    await assertDenied(setDoc(doc(as(env, 'admin'), `pending_assignments/${id}`), invite('sam@example.test', { roleId: 'r_ghost' })));
    await assertSucceeds(setDoc(doc(as(env, 'admin'), `pending_assignments/${id}`), invite('sam@example.test')));
  });

  it('refuses re-sending to the same address', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    const id = `${W}_sam@example.test`;
    await assertDenied(setDoc(doc(as(env, 'admin'), `pending_assignments/${id}`), invite('sam@example.test')));
  });

  it('shows invitees only their own invitations', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    const mine = query(collection(as(env, 'sam'), 'pending_assignments'), where('email', '==', 'sam@example.test'));
    await assertSucceeds(getDocs(mine));
    const theirs = query(collection(as(env, 'eve'), 'pending_assignments'), where('email', '==', 'sam@example.test'));
    await assertDenied(getDocs(theirs));
  });

  it('accepting works as one batch: join with the invited role, delete the invite', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    const db = as(env, 'sam');
    const batch = writeBatch(db);
    batch.set(doc(db, `workspaces/${W}/members/sam`), memberDoc('sam', 'r_dev'));
    batch.delete(doc(db, `pending_assignments/${W}_sam@example.test`));
    await assertSucceeds(batch.commit());
  });

  it("does not let others decline someone's invitation", async () => {
    await seedInvite(env, 'sam', 'r_dev');
    await assertDenied(deleteDoc(doc(as(env, 'eve'), `pending_assignments/${W}_sam@example.test`)));
    await assertSucceeds(deleteDoc(doc(as(env, 'sam'), `pending_assignments/${W}_sam@example.test`)));
  });
});

describe('notifications', () => {
  const note = (id, userId, overrides = {}) => ({
    id, userId, workspaceId: W, title: 'Task assigned', body: 'Fix login',
    type: 'task_assigned', relatedId: 't1', createdAt: new Date(), isRead: false,
    ...overrides,
  });

  it('lets members notify other members of the same workspace only', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'admin'), 'notifications/n1'), note('n1', 'dev')));
    await assertDenied(setDoc(doc(as(env, 'admin'), 'notifications/n2'), note('n2', 'eve')));
    await assertDenied(setDoc(doc(as(env, 'eve'), 'notifications/n3'), note('n3', 'dev')));
  });

  it('accepts display params, with or without them, but only known string values', async () => {
    const db = as(env, 'admin');
    await assertSucceeds(setDoc(doc(db, 'notifications/p1'), note('p1', 'dev', { params: { taskTitle: 'Fix login' } })));
    await assertSucceeds(setDoc(doc(db, 'notifications/p2'), note('p2', 'dev', { params: { taskTitle: 'Fix', reason: 'Spacing' } })));
    await assertSucceeds(setDoc(doc(db, 'notifications/p3'), note('p3', 'dev')));
    await assertDenied(setDoc(doc(db, 'notifications/p4'), note('p4', 'dev', { params: { link: 'https://evil.test' } })));
    await assertDenied(setDoc(doc(db, 'notifications/p5'), note('p5', 'dev', { params: { taskTitle: 42 } })));
    await assertDenied(setDoc(doc(db, 'notifications/p6'), note('p6', 'dev', { params: 'x' })));
  });

  it('accepts only the types the app knows', async () => {
    const db = as(env, 'admin');
    for (const type of ['task_assigned', 'task_submitted', 'task_approved', 'task_rejected', 'info']) {
      await assertSucceeds(setDoc(doc(db, `notifications/${type}`), note(type, 'dev', { type })));
    }
    await assertDenied(setDoc(doc(db, 'notifications/x1'), note('x1', 'dev', { type: 'system_alert' })));
    await assertDenied(setDoc(doc(db, 'notifications/x2'), note('x2', 'dev', { type: null })));
  });

  it("hides other people's notifications from workspace_delete holders too", async () => {
    await seed(env, (db) => setDoc(doc(db, 'notifications/n1'), note('n1', 'dev')));
    const db = as(env, 'admin');
    await assertDenied(getDocs(query(collection(db, 'notifications'), where('workspaceId', '==', W))));
    await assertDenied(getDoc(doc(db, 'notifications/n1')));
    await assertDenied(deleteDoc(doc(db, 'notifications/n1')));
    await assertSucceeds(deleteDoc(doc(as(env, 'dev'), 'notifications/n1')));
  });

  it('keeps notifications private and only lets the recipient mark them read', async () => {
    await seed(env, (db) => setDoc(doc(db, 'notifications/n1'), note('n1', 'dev')));
    await assertSucceeds(getDocs(query(collection(as(env, 'dev'), 'notifications'), where('userId', '==', 'dev'))));
    await assertDenied(getDocs(query(collection(as(env, 'admin'), 'notifications'), where('userId', '==', 'dev'))));
    await assertSucceeds(updateDoc(doc(as(env, 'dev'), 'notifications/n1'), { isRead: true }));
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'notifications/n1'), { title: 'Edited' }));
  });
});
