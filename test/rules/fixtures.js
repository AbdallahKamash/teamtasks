// A small workspace used by the rules tests.
import { doc, setDoc } from 'firebase/firestore';
import { seed } from './helpers.js';

export const PERMISSIONS = [
  'workspace_edit', 'workspace_delete',
  'tasks_add', 'tasks_edit', 'tasks_delete',
  'messages_add', 'messages_edit', 'messages_delete',
  'roles_add', 'roles_edit', 'roles_delete',
  'people_add', 'people_edit', 'people_delete',
];

export const W = 'w1';

export const workspaceDoc = {
  id: W,
  name: 'Team',
  color: '#7C3AED',
  createdAt: '2026-01-01T00:00:00.000',
  description: null,
  logoUrl: null,
  roles: { r_admin: 'Admin', r_dev: 'Developer' },
  scheme: { r_dev: 'r_admin' },
  rolePermissions: {
    r_admin: Object.fromEntries(PERMISSIONS.map((p) => [p, true])),
    r_dev: { tasks_add: true },
  },
};

export const memberDoc = (uid, roleId) => ({
  uid,
  email: `${uid}@example.test`,
  displayName: uid,
  roleId,
  pfp: null,
  joinedAt: '2026-01-01T00:00:00.000',
});

/** Workspace w1 with `admin` (all permissions) and `dev` (tasks_add only). */
export async function seedWorkspace(env) {
  await seed(env, async (db) => {
    await setDoc(doc(db, `workspaces/${W}`), workspaceDoc);
    await setDoc(doc(db, `workspaces/${W}/members/admin`), memberDoc('admin', 'r_admin'));
    await setDoc(doc(db, `workspaces/${W}/members/dev`), memberDoc('dev', 'r_dev'));
  });
}

/** An invitation of `uid@example.test` to w1 with [roleId]. */
export async function seedInvite(env, uid, roleId) {
  const email = `${uid}@example.test`;
  await seed(env, (db) =>
    setDoc(doc(db, `pending_assignments/${W}_${email}`), {
      id: `${W}_${email}`,
      workspaceId: W,
      email,
      roleId,
      inviterId: 'admin',
      inviterName: 'admin',
      createdAt: '2026-01-02T00:00:00.000',
      inviteeId: uid,
    }),
  );
}
