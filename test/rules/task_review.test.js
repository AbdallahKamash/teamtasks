// Review integrity, the v2 task fields, and the exact writes the current
// production app (v1) makes, which must keep working.
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  deleteDoc, deleteField, doc, serverTimestamp, setDoc, Timestamp, updateDoc, writeBatch,
} from 'firebase/firestore';
import { as, assertDenied, createEnv, seed } from './helpers.js';
import { memberDoc, seedWorkspace, W, workspaceDoc } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
afterAll(async () => { await env.cleanup(); });

const setWorkspace = (overrides) =>
  seed(env, (db) => setDoc(doc(db, `workspaces/${W}`), { ...workspaceDoc, ...overrides }));

// fixtures: `dev` (r_dev, tasks_add) reports to r_admin, held by `admin`.
// Added here: `editor`, who reports to r_admin too but holds tasks_edit.
beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
  await setWorkspace({
    roles: { ...workspaceDoc.roles, r_editor: 'Editor' },
    scheme: { r_dev: 'r_admin', r_editor: 'r_admin' },
    rolePermissions: { ...workspaceDoc.rolePermissions, r_editor: { tasks_edit: true } },
  });
  await seed(env, async (db) => {
    await setDoc(doc(db, `workspaces/${W}/members/editor`), memberDoc('editor', 'r_editor'));
    await setDoc(doc(db, `workspaces/${W}/members/drifter`), memberDoc('drifter', null));
  });
});

const ISO = '2026-01-03T00:00:00.000';
const task = (overrides = {}) => ({
  id: 't1', workspaceId: W, title: 'Fix login', description: '', type: 'normal',
  assigneeId: 'dev', workerId: 'dev', creatorId: 'admin', status: 'assigned',
  createdAt: ISO, meta: null, ...overrides,
});
const seedTask = (overrides) => seed(env, (db) => setDoc(doc(db, 'tasks/t1'), task(overrides)));
const update = (uid, data) => updateDoc(doc(as(env, uid), 'tasks/t1'), data);
const create = (uid, overrides) =>
  setDoc(doc(as(env, uid), 'tasks/t1'), task({ creatorId: uid, ...overrides }));

const complete = { status: 'completed', 'meta.completedAt': ISO };
const submitTo = (reviewer, worker) => ({
  status: 'submitted_for_review', assigneeId: reviewer, workerId: worker,
  'meta.lastSubmittedAt': ISO, 'meta.reviewerRoleId': 'r_admin',
});
const reject = (to) => ({
  status: 'rejected', assigneeId: to, 'meta.rejectedAt': ISO, 'meta.rejectionReason': 'Spacing',
});

describe('completing without review', () => {
  it('is refused when the role has a manager, even with tasks_edit', async () => {
    await seedTask();
    await assertDenied(update('dev', complete));
    await seedTask({ status: 'rejected' });
    await assertDenied(update('dev', complete));
    await seedTask({ assigneeId: 'editor', workerId: 'editor' });
    await assertDenied(update('editor', complete));
  });

  it('is allowed at the top of the hierarchy, or without a role', async () => {
    await seedTask({ assigneeId: 'admin', workerId: 'admin' });
    await assertSucceeds(update('admin', complete));
    await seedTask({ assigneeId: 'drifter', workerId: 'drifter' });
    await assertSucceeds(update('drifter', complete));
  });

  it('is allowed when the hierarchy is empty or links the role to itself', async () => {
    for (const scheme of [null, {}, { r_dev: 'r_dev' }]) {
      await setWorkspace({ scheme });
      await seedTask();
      await assertSucceeds(update('dev', complete));
    }
  });

  it("is refused for someone else's task, even with tasks_edit", async () => {
    await seedTask();
    await assertDenied(update('editor', complete));
    await assertDenied(update('admin', complete));
  });
});

describe('submitting and reviewing your own work', () => {
  it('cannot submit to yourself, to nobody, or in another name', async () => {
    await seedTask();
    await assertDenied(update('dev', submitTo('dev', 'dev')));
    await assertDenied(update('dev', submitTo(null, 'dev')));
    await assertDenied(update('dev', submitTo('admin', 'admin')));
    await assertDenied(update('dev', submitTo('admin', null)));
    await assertSucceeds(update('dev', submitTo('admin', 'dev')));
  });

  it('the worker can never approve or reject, whatever they hold', async () => {
    for (const status of ['submitted_for_review', 'under_review']) {
      await seedTask({ status, assigneeId: 'admin', workerId: 'admin' });
      await assertDenied(update('admin', complete));
      await assertDenied(update('admin', reject('admin')));
      await seedTask({ status, assigneeId: 'admin', workerId: 'editor' });
      await assertDenied(update('editor', complete));
      await assertDenied(update('editor', reject('editor')));
    }
  });

  it('a worker with tasks_edit cannot rename the worker or take over the review', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin', workerId: 'editor' });
    await assertDenied(update('editor', { workerId: 'dev' }));
    await assertDenied(update('editor', { workerId: null }));
    await assertDenied(update('editor', { workerId: deleteField() }));
    await assertDenied(update('editor', { assigneeId: 'editor' }));
    await assertDenied(update('editor', { workerId: 'dev', assigneeId: 'editor', ...complete }));
  });

  it('tasks_edit cannot put a task into review', async () => {
    await seedTask({ assigneeId: 'editor', workerId: 'editor' });
    await assertDenied(update('editor', {
      status: 'submitted_for_review', workerId: 'dev', assigneeId: 'editor',
    }));
  });

  it('a reviewer cannot change the worker', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin' });
    await assertDenied(update('admin', { ...complete, workerId: 'admin' }));
  });

  it('the assigned reviewer can start, approve and reject', async () => {
    const pending = { status: 'submitted_for_review', assigneeId: 'admin' };
    await seedTask(pending);
    await assertSucceeds(update('admin', { status: 'under_review' }));
    await assertSucceeds(update('admin', complete));
    await seedTask(pending);
    await assertSucceeds(update('admin', { ...reject('dev'), updatedAt: serverTimestamp() }));
  });

  it('tasks_edit can still edit, change the reviewer and take a task back', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin' });
    await assertSucceeds(update('editor', { title: 'Renamed' }));
    await assertSucceeds(update('editor', { assigneeId: 'editor' }));
    await assertSucceeds(update('editor', { status: 'assigned', assigneeId: 'dev', workerId: 'dev' }));
  });
});

describe('undoing an approval', () => {
  const minutesAgo = (n) => Timestamp.fromMillis(Date.now() - n * 60000);
  const approve = (uid) => ({ ...complete, 'meta.approvedBy': uid, updatedAt: serverTimestamp() });
  const undo = {
    status: 'submitted_for_review', assigneeId: 'admin', updatedAt: serverTimestamp(),
    'meta.approvedBy': deleteField(), 'meta.completedAt': deleteField(),
  };
  const seedApproved = (overrides) => seedTask({
    status: 'completed', assigneeId: 'admin', updatedAt: minutesAgo(1),
    meta: { approvedBy: 'admin', completedAt: ISO }, ...overrides,
  });

  it('works for the approver, who can then approve again', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin' });
    await assertSucceeds(update('admin', approve('admin')));
    await assertSucceeds(update('admin', undo));
    await assertSucceeds(update('admin', approve('admin')));
  });

  it('may leave the meta keys in place', async () => {
    await seedApproved();
    await assertSucceeds(update('admin', { status: 'submitted_for_review' }));
  });

  it('is refused for other members, the worker and people who left', async () => {
    await seedApproved();
    await assertDenied(update('editor', undo));
    await assertDenied(update('editor', { ...undo, assigneeId: 'editor' }));
    await assertDenied(update('dev', undo));
    await assertDenied(update('dev', { ...undo, assigneeId: 'dev' }));
    await seedApproved({ workerId: 'admin' });
    await assertDenied(update('admin', undo));
    await seedApproved({ assigneeId: 'gone', meta: { approvedBy: 'gone' } });
    await assertDenied(update('gone', { status: 'submitted_for_review' }));
  });

  it('is refused after 10 minutes, or without updatedAt or approvedBy', async () => {
    await seedApproved({ updatedAt: minutesAgo(9) });
    await assertSucceeds(update('admin', undo));
    await seedApproved({ updatedAt: minutesAgo(11) });
    await assertDenied(update('admin', undo));
    await seedApproved({ updatedAt: ISO });
    await assertDenied(update('admin', undo));
    await seedApproved({ meta: { completedAt: ISO } });
    await assertDenied(update('admin', undo));
  });

  it('cannot change anything else', async () => {
    await seedApproved();
    for (const extra of [
      { workerId: 'editor' }, { workerId: null }, { title: 'Renamed' }, { creatorId: 'dev' },
      { workspaceId: 'w2' }, { assigneeId: 'dev' }, { dueAt: Timestamp.now() },
      { 'meta.rejectionReason': 'x' }, { status: 'under_review' },
    ]) {
      await assertDenied(update('admin', { ...undo, ...extra }));
    }
  });

  it('approvedBy can only name the person completing the task', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin' });
    await assertDenied(update('admin', approve('editor')));
    await assertDenied(update('editor', { 'meta.approvedBy': 'editor' }));
    await seedApproved();
    await assertDenied(update('editor', { 'meta.approvedBy': 'editor' }));
    await assertDenied(create('dev', { meta: { approvedBy: 'dev' } }));
  });

  it("an earlier approver cannot undo someone else's later approval", async () => {
    await seedTask({
      status: 'submitted_for_review', assigneeId: 'editor', meta: { approvedBy: 'admin' },
    });
    // An older build approves without touching approvedBy.
    await assertSucceeds(update('editor', { ...complete, updatedAt: serverTimestamp() }));
    await assertDenied(update('admin', undo));
  });

  it('reopening to assigned still works after an approval', async () => {
    await seedApproved({ updatedAt: minutesAgo(60) });
    await assertSucceeds(update('dev', {
      status: 'assigned', assigneeId: 'dev', workerId: 'dev',
      'meta.rejectionReason': null, 'meta.reassignedAt': ISO,
    }));
  });
});

describe('departed members', () => {
  it('a worker who has left does not block approval', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin', workerId: 'gone' });
    await assertSucceeds(update('admin', complete));
  });

  it('a rejected task goes back to a current member or nobody', async () => {
    await seedTask({ status: 'submitted_for_review', assigneeId: 'admin', workerId: 'gone' });
    await assertDenied(update('admin', reject('gone')));
    await assertSucceeds(update('admin', reject(null)));
  });
});

describe('v2 fields', () => {
  const item = (i) => ({ id: `c${i}`, title: `Step ${i}`, done: false });
  const items = (n) => Array.from({ length: n }, (_, i) => item(i));

  it('are accepted on create, all optional', async () => {
    await assertSucceeds(create('dev', {
      createdAt: Timestamp.now(), dueAt: Timestamp.now(), checklist: items(50),
      updatedAt: serverTimestamp(),
    }));
    await seed(env, (db) => deleteDoc(doc(db, 'tasks/t1')));
    await assertSucceeds(create('dev', { dueAt: null }));
  });

  it('are refused with the wrong type or size', async () => {
    await assertDenied(create('dev', { dueAt: ISO }));
    await assertDenied(create('dev', { checklist: 'x' }));
    await assertDenied(create('dev', { checklist: items(51) }));
    await assertDenied(create('dev', { updatedAt: ISO }));
    await assertDenied(create('dev', { updatedAt: null }));
    await assertDenied(create('dev', { createdAt: 5 }));
  });

  it('dueAt needs tasks_edit; the assignee cannot move it', async () => {
    await seedTask();
    await assertDenied(update('dev', { dueAt: Timestamp.now(), updatedAt: serverTimestamp() }));
    await assertSucceeds(update('editor', { dueAt: Timestamp.now(), updatedAt: serverTimestamp() }));
    await assertSucceeds(update('editor', { dueAt: null }));
  });

  it('the worker and the assignee may update the checklist until completion', async () => {
    const change = { checklist: items(2), updatedAt: serverTimestamp() };
    await seedTask();
    await assertSucceeds(update('dev', change));
    await assertDenied(update('dev', { ...change, title: 'Renamed' }));
    await assertDenied(update('drifter', change));
    await assertDenied(update('dev', { checklist: items(51) }));
    await seedTask({ status: 'completed' });
    await assertDenied(update('dev', change));
  });

  it('meta accepts only known keys with sane values', async () => {
    await seedTask();
    await assertDenied(update('editor', { 'meta.note': 'x' }));
    await assertDenied(update('editor', { 'meta.rejectionReason': 5 }));
    await assertDenied(update('editor', { 'meta.completedAt': true }));
    await assertSucceeds(update('editor', { 'meta.reassignedAt': Timestamp.now() }));
    await assertDenied(create('dev', { id: 't1', meta: { note: 'x' } }));
  });

  it('an old unknown meta key does not block later updates', async () => {
    await seedTask({ assigneeId: 'admin', workerId: 'admin', meta: { comments: [] } });
    await assertSucceeds(update('admin', complete));
  });

  it('one edit may change every editable field (expression limit)', async () => {
    await seedTask({ status: 'rejected' });
    await assertSucceeds(update('editor', {
      title: 'New', description: 'Longer', type: 'urgent', status: 'assigned',
      assigneeId: 'admin', workerId: 'drifter', dueAt: Timestamp.now(),
      checklist: items(50), updatedAt: serverTimestamp(),
      meta: {
        lastSubmittedAt: ISO, reviewerRoleId: 'r_admin', completedAt: ISO,
        rejectedAt: ISO, rejectionReason: 'x', reassignedAt: ISO,
      },
    }));
  });

  it('workerId must be a member when it is set', async () => {
    await assertDenied(create('dev', { workerId: 'eve' }));
    await seedTask();
    await assertDenied(update('editor', { workerId: 'eve' }));
    await assertSucceeds(update('editor', { workerId: null }));
  });
});

// Shapes and batching copied from TaskRepository as shipped.
describe('v1 app regression', () => {
  const note = (id, userId, type) => ({
    id, userId, workspaceId: W, title: 'Task', body: 'Fix login', type,
    relatedId: 't1', createdAt: Timestamp.now(), isRead: false,
    params: { taskTitle: 'Fix login' },
  });
  const commit = (uid, change, noteTo, type) => {
    const db = as(env, uid);
    const batch = writeBatch(db);
    change(batch, doc(db, 'tasks/t1'));
    if (noteTo) batch.set(doc(db, `notifications/${type}`), note(type, noteTo, type));
    return batch.commit();
  };
  const v1Create = {
    workspaceId: W, title: 'Fix login', description: '', type: 'urgent',
    assigneeId: 'dev', workerId: 'dev', creatorId: 'admin', status: 'assigned',
    id: 't1', createdAt: '2026-01-03T10:00:00.000123',
  };

  it('create, submit, reject, resubmit, approve, reassign', async () => {
    await assertSucceeds(commit('admin', (b, t) => b.set(t, v1Create), 'dev', 'task_assigned'));
    await assertSucceeds(commit('dev', (b, t) => b.update(t, submitTo('admin', 'dev')), 'admin', 'task_submitted'));
    await assertSucceeds(commit('admin', (b, t) => b.update(t, reject('dev')), 'dev', 'task_rejected'));
    // Each note has its own random id in the app; free this fixed one.
    await seed(env, (db) => deleteDoc(doc(db, 'notifications/task_submitted')));
    await assertSucceeds(commit('dev', (b, t) => b.update(t, submitTo('admin', 'dev')), 'admin', 'task_submitted'));
    await assertSucceeds(commit('admin', (b, t) => b.update(t, complete), 'admin', 'task_approved'));
    await assertSucceeds(update('dev', {
      status: 'assigned', assigneeId: 'dev', workerId: 'dev',
      'meta.rejectionReason': null, 'meta.reassignedAt': ISO,
    }));
  });

  it('saves the whole edit form', async () => {
    await seedTask();
    const { id, createdAt, ...form } = v1Create;
    await assertSucceeds(update('editor', { ...form, title: 'New title', assigneeId: 'admin', workerId: 'admin' }));
  });
});
