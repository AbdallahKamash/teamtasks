// tasks/{taskId}/activity: comments and status history.
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, orderBy, query, serverTimestamp,
  setDoc, Timestamp, updateDoc, writeBatch,
} from 'firebase/firestore';
import { anonymous, as, assertDenied, createEnv, seed } from './helpers.js';
import { memberDoc, seedWorkspace, W, workspaceDoc } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
afterAll(async () => { await env.cleanup(); });

const task = (overrides = {}) => ({
  id: 't1', workspaceId: W, title: 'Fix login', description: '', type: 'normal',
  assigneeId: 'dev', workerId: 'dev', creatorId: 'admin', status: 'assigned',
  createdAt: '2026-01-03T00:00:00.000', meta: null, ...overrides,
});
const entry = (id, authorId, overrides = {}) => ({
  id, taskId: 't1', workspaceId: W, authorId, authorName: authorId,
  type: 'comment', body: 'Looks good', createdAt: serverTimestamp(), ...overrides,
});
const ref = (uid, id, taskId = 't1') => doc(as(env, uid), `tasks/${taskId}/activity/${id}`);
const add = (uid, overrides, id = 'a1') => setDoc(ref(uid, id), entry(id, uid, overrides));

beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
  await seed(env, async (db) => {
    await setDoc(doc(db, 'tasks/t1'), task());
    // `eve` runs a workspace of her own.
    await setDoc(doc(db, 'workspaces/w2'), { ...workspaceDoc, id: 'w2' });
    await setDoc(doc(db, 'workspaces/w2/members/eve'), memberDoc('eve', 'r_admin'));
  });
});

const seedEntry = (authorId, type = 'comment') =>
  seed(env, (db) => setDoc(doc(db, 'tasks/t1/activity/a1'),
    entry('a1', authorId, { type, createdAt: Timestamp.now() })));

describe('reading', () => {
  it('is limited to members of the workspace, including the ordered list', async () => {
    await seedEntry('admin');
    const list = (db) => getDocs(query(collection(db, 'tasks/t1/activity'), orderBy('createdAt')));
    await assertSucceeds(getDoc(ref('dev', 'a1')));
    await assertSucceeds(list(as(env, 'dev')));
    await assertDenied(getDoc(ref('eve', 'a1')));
    await assertDenied(list(as(env, 'eve')));
    await assertDenied(list(as(env, 'dev', { verified: false })));
    await assertDenied(list(anonymous(env)));
  });
});

describe('creating', () => {
  it('lets any member add every known type under their own id', async () => {
    for (const type of ['comment', 'created', 'submitted', 'approved', 'rejected', 'reassigned', 'edited']) {
      await assertSucceeds(add('dev', { type, body: '' }, type));
    }
    await assertSucceeds(add('admin', { createdAt: Timestamp.now(), body: 'x'.repeat(2000) }));
  });

  it('refuses outsiders, other authors, and a wrong task or workspace', async () => {
    await assertDenied(add('eve', {}));
    await assertDenied(add('eve', { workspaceId: 'w2' }));
    await assertDenied(add('dev', { authorId: 'admin' }));
    await assertDenied(add('dev', { taskId: 't2' }));
    await assertDenied(add('dev', { workspaceId: 'w2' }));
    await assertDenied(add('dev', { id: 'other' }));
    await assertDenied(setDoc(ref('dev', 'a1', 'missing'), entry('a1', 'dev', { taskId: 'missing' })));
  });

  it('refuses unknown types, long or missing bodies, odd dates and extra fields', async () => {
    await assertDenied(add('dev', { type: 'deleted' }));
    await assertDenied(add('dev', { body: 'x'.repeat(2001) }));
    await assertDenied(add('dev', { body: null }));
    await assertDenied(add('dev', { createdAt: '2026-01-03' }));
    await assertDenied(add('dev', { pinned: true }));
  });

  it('works in the same batch as creating or submitting the task', async () => {
    const db = as(env, 'admin');
    const created = writeBatch(db);
    created.set(doc(db, 'tasks/t2'), task({ id: 't2' }));
    created.set(doc(db, 'tasks/t2/activity/a1'), entry('a1', 'admin', { taskId: 't2', type: 'created', body: '' }));
    await assertSucceeds(created.commit());

    const dev = as(env, 'dev');
    const submitted = writeBatch(dev);
    submitted.update(doc(dev, 'tasks/t2'), {
      status: 'submitted_for_review', assigneeId: 'admin', workerId: 'dev', updatedAt: serverTimestamp(),
    });
    submitted.set(doc(dev, 'tasks/t2/activity/a2'), entry('a2', 'dev', { taskId: 't2', type: 'submitted', body: '' }));
    await assertSucceeds(submitted.commit());
  });
});

describe('changing', () => {
  it('is never an update', async () => {
    await seedEntry('dev');
    await assertDenied(updateDoc(ref('dev', 'a1'), { body: 'Edited' }));
    await assertDenied(updateDoc(ref('admin', 'a1'), { body: 'Edited' }));
  });

  it('lets only the author delete, and only a comment', async () => {
    await seedEntry('dev');
    await assertDenied(deleteDoc(ref('admin', 'a1')));
    await assertSucceeds(deleteDoc(ref('dev', 'a1')));
    await seedEntry('dev', 'rejected');
    await assertDenied(deleteDoc(ref('dev', 'a1')));
  });
});
