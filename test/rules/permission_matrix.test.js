// Permission matrix (guide step 65): every gated action must succeed for a
// member whose role holds exactly that permission, and fail for every other
// single-permission role, for unverified accounts and for non-members.
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, setDoc, updateDoc } from 'firebase/firestore';
import { as, createEnv, seed } from './helpers.js';
import { memberDoc, PERMISSIONS, W, workspaceDoc } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
afterAll(async () => { await env.cleanup(); });

// One role and one member per permission: role `r_<perm>`, member `<perm>`.
const roleOf = (perm) => `r_${perm}`;

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, async (db) => {
    await setDoc(doc(db, `workspaces/${W}`), {
      ...workspaceDoc,
      roles: Object.fromEntries(PERMISSIONS.map((p) => [roleOf(p), p])),
      rolePermissions: Object.fromEntries(PERMISSIONS.map((p) => [roleOf(p), { [p]: true }])),
    });
    for (const p of PERMISSIONS) {
      await setDoc(doc(db, `workspaces/${W}/members/${p}`), memberDoc(p, roleOf(p)));
    }
    await setDoc(doc(db, `workspaces/${W}/members/target`), memberDoc('target', null));
    await setDoc(doc(db, 'tasks/t1'), {
      id: 't1', workspaceId: W, title: 'Task', description: '', type: 'normal',
      assigneeId: 'target', workerId: 'target', creatorId: 'target',
      status: 'assigned', createdAt: '2026-01-03T00:00:00.000', meta: null,
    });
  });
});

// Each gated action, as a function of the acting Firestore client.
const actions = {
  workspace_edit: (db) => updateDoc(doc(db, `workspaces/${W}`), { name: 'Renamed' }),
  workspace_delete: (db) => deleteDoc(doc(db, `workspaces/${W}`)),
  tasks_add: (db, uid) => setDoc(doc(db, 'tasks/new'), {
    id: 'new', workspaceId: W, title: 'New', description: '', type: 'normal',
    assigneeId: null, workerId: null, creatorId: uid, status: 'assigned',
    createdAt: '2026-01-04T00:00:00.000', meta: null,
  }),
  tasks_edit: (db) => updateDoc(doc(db, 'tasks/t1'), { title: 'Edited' }),
  tasks_delete: (db) => deleteDoc(doc(db, 'tasks/t1')),
  roles_add: (db) => updateDoc(doc(db, `workspaces/${W}`), { 'roles.r_new': 'New role' }),
  roles_edit: (db) => updateDoc(doc(db, `workspaces/${W}`), { 'roles.r_tasks_add': 'Renamed role' }),
  roles_delete: (db) => updateDoc(doc(db, `workspaces/${W}`), { 'scheme.r_tasks_add': 'r_people_add' }),
  people_add: (db, uid) => setDoc(doc(db, `pending_assignments/${W}_new@example.test`), {
    id: `${W}_new@example.test`, workspaceId: W, inviterName: uid, inviterId: uid,
    roleId: roleOf('tasks_add'), email: 'new@example.test',
    createdAt: '2026-01-04T00:00:00.000', inviteeId: null,
  }),
  people_edit: (db) => updateDoc(doc(db, `workspaces/${W}/members/target`), { roleId: roleOf('tasks_add') }),
  people_delete: (db) => deleteDoc(doc(db, `workspaces/${W}/members/target`)),
};

// Permissions that are allowed to perform an action besides its own.
// Roles permissions are interchangeable for role edits, and deleting a whole
// workspace may delete its tasks and members as part of the cascade.
const alsoAllowed = {
  roles_add: ['roles_edit', 'roles_delete'],
  roles_edit: ['roles_add', 'roles_delete'],
  roles_delete: ['roles_add', 'roles_edit'],
  tasks_delete: ['workspace_delete'],
  people_delete: ['workspace_delete'],
};

describe.each(Object.keys(actions))('%s', (perm) => {
  const act = actions[perm];

  it('is allowed with the permission', async () => {
    await assertSucceeds(act(as(env, perm), perm));
  });

  it('is refused for every other single-permission role', async () => {
    const others = PERMISSIONS.filter(
      (p) => p !== perm && !(alsoAllowed[perm] ?? []).includes(p),
    );
    for (const other of others) {
      await assertFails(act(as(env, other), other));
    }
  });

  it('is refused without a verified email, or for a non-member', async () => {
    await assertFails(act(as(env, perm, { verified: false }), perm));
    await assertFails(act(as(env, 'outsider'), 'outsider'));
  });
});

it('messages_* permissions gate nothing yet (no messages collection)', () => {
  // Recorded so a future messages feature adds its rules and matrix rows.
  for (const p of ['messages_add', 'messages_edit', 'messages_delete']) {
    if (p in actions) throw new Error(`${p} now gates an action: add tests`);
  }
});
