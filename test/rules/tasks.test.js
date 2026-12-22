import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where,
} from 'firebase/firestore';
import { as, assertDenied, createEnv, seed } from './helpers.js';
import { seedWorkspace, W } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
});
afterAll(async () => { await env.cleanup(); });

const task = (overrides = {}) => ({
  id: 't1',
  workspaceId: W,
  title: 'Fix login',
  description: '',
  type: 'normal',
  assigneeId: 'dev',
  workerId: 'dev',
  creatorId: 'admin',
  status: 'assigned',
  createdAt: '2026-01-03T00:00:00.000',
  meta: null,
  ...overrides,
});

const seedTask = (overrides) =>
  seed(env, (db) => setDoc(doc(db, 'tasks/t1'), task(overrides)));

describe('creating tasks', () => {
  it('needs tasks_add and the creator to be you', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'dev'), 'tasks/t1'), task({ creatorId: 'dev' })));
    await assertDenied(setDoc(doc(as(env, 'dev'), 'tasks/t2'), task({ id: 't2', creatorId: 'admin' })));
    await assertDenied(setDoc(doc(as(env, 'eve'), 'tasks/t3'), task({ id: 't3', creatorId: 'eve' })));
  });

  it('rejects non-members as assignees, odd statuses and extra fields', async () => {
    const db = as(env, 'admin');
    await assertDenied(setDoc(doc(db, 'tasks/t1'), task({ assigneeId: 'eve' })));
    await assertDenied(setDoc(doc(db, 'tasks/t1'), task({ status: 'completed' })));
    await assertDenied(setDoc(doc(db, 'tasks/t1'), task({ priority: 9 })));
    await assertSucceeds(setDoc(doc(db, 'tasks/t1'), task({ assigneeId: null, workerId: null })));
  });
});

describe('reading tasks', () => {
  it('limits tasks to workspace members, including the app queries', async () => {
    await seedTask();
    await assertSucceeds(getDoc(doc(as(env, 'dev'), 'tasks/t1')));
    await assertDenied(getDoc(doc(as(env, 'eve'), 'tasks/t1')));
    await assertSucceeds(getDocs(query(
      collection(as(env, 'dev'), 'tasks'),
      where('workspaceId', '==', W), where('assigneeId', '==', 'dev'),
    )));
    await assertDenied(getDocs(query(collection(as(env, 'eve'), 'tasks'), where('workspaceId', '==', W))));
  });
});

describe('lifecycle', () => {
  it('lets the assigned worker submit for review to a member', async () => {
    await seedTask();
    await assertSucceeds(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), {
      status: 'submitted_for_review', assigneeId: 'admin', meta: { reviewerRoleId: 'r_admin' },
    }));
  });

  it('lets a worker with no reviewer complete directly', async () => {
    // r_admin is at the top of the hierarchy; r_dev has a manager.
    await seedTask({ assigneeId: 'admin', workerId: 'admin' });
    await assertSucceeds(updateDoc(doc(as(env, 'admin'), 'tasks/t1'), { status: 'completed' }));
    await seedTask();
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { status: 'completed' }));
  });

  it('lets the reviewer approve or reject, but not the worker', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin' });
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { status: 'completed' }));
    await assertSucceeds(updateDoc(doc(as(env, 'admin'), 'tasks/t1'), {
      status: 'rejected', assigneeId: 'dev', meta: { rejectionReason: 'Spacing' },
    }));
  });

  it('blocks the assignee from editing other fields or skipping steps', async () => {
    await seedTask();
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { title: 'Renamed' }));
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { status: 'rejected' }));
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { creatorId: 'dev' }));
  });

  it('lets tasks_edit edit and reassign, but never move a task between workspaces', async () => {
    await seedTask();
    const db = as(env, 'admin');
    await assertSucceeds(updateDoc(doc(db, 'tasks/t1'), { title: 'Renamed', assigneeId: 'admin', workerId: 'admin' }));
    await assertDenied(updateDoc(doc(db, 'tasks/t1'), { workspaceId: 'other' }));
    await assertDenied(updateDoc(doc(db, 'tasks/t1'), { assigneeId: 'eve' }));
  });

  it('lets tasks_add reopen a completed task by reassigning it', async () => {
    await seedTask({ status: 'completed', assigneeId: 'admin' });
    const reassign = { status: 'assigned', assigneeId: 'dev', workerId: 'dev', meta: { reassignedAt: 'now' } };
    await assertSucceeds(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), reassign));
  });

  it('limits that reassign to completed tasks and to members', async () => {
    await seedTask({ status: 'assigned', assigneeId: 'admin' });
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { status: 'assigned', assigneeId: 'dev', workerId: 'dev' }));
    await seedTask({ status: 'completed', assigneeId: 'admin' });
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { status: 'assigned', assigneeId: 'eve', workerId: 'eve' }));
    await assertDenied(updateDoc(doc(as(env, 'dev'), 'tasks/t1'), { status: 'assigned', assigneeId: 'dev', workerId: 'dev', title: 'x' }));
  });

  it('needs tasks_delete to delete', async () => {
    await seedTask();
    await assertDenied(deleteDoc(doc(as(env, 'dev'), 'tasks/t1')));
    await assertSucceeds(deleteDoc(doc(as(env, 'admin'), 'tasks/t1')));
  });
});
