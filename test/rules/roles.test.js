// Role and member escalation: what each roles_* / people_* permission may and
// may not do, and the protection of the last admin.
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDocs, setDoc, updateDoc, writeBatch,
} from 'firebase/firestore';
import { as, assertDenied, createEnv, seed } from './helpers.js';
import { memberDoc, PERMISSIONS, W, workspaceDoc } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
afterAll(async () => { await env.cleanup(); });

const ALL = Object.fromEntries(PERMISSIONS.map((p) => [p, true]));
/** The full map the app writes: every key, true or false. */
const perms = (...held) =>
  Object.fromEntries(PERMISSIONS.map((p) => [p, held.includes(p)]));

const roles = {
  r_admin: 'Admin', r_adder: 'Adder', r_editor: 'Editor', r_deleter: 'Deleter',
  r_hr: 'HR', r_dev: 'Developer', r_none: 'Guest',
};
const scheme = {
  r_adder: 'r_admin', r_editor: 'r_admin', r_deleter: 'r_admin',
  r_hr: 'r_admin', r_dev: 'r_hr', r_none: 'r_dev',
};
const rolePermissions = {
  r_admin: ALL,
  r_adder: { roles_add: true, tasks_add: true },
  r_editor: { roles_edit: true, tasks_add: true },
  r_deleter: { roles_delete: true },
  r_hr: { people_add: true, people_edit: true, people_delete: true },
  r_dev: { tasks_add: true, tasks_edit: true },
  // r_none has no entry at all, as in older workspaces.
};
const people = {
  admin: 'r_admin', admin2: 'r_admin', adder: 'r_adder', editor: 'r_editor',
  deleter: 'r_deleter', hr: 'r_hr', dev: 'r_dev', guest: 'r_none', nobody: null,
};

const seedAll = (overrides = {}) =>
  seed(env, async (db) => {
    await setDoc(doc(db, `workspaces/${W}`), {
      ...workspaceDoc, roles, scheme, rolePermissions, ...overrides,
    });
    for (const [uid, role] of Object.entries(people)) {
      await setDoc(doc(db, `workspaces/${W}/members/${uid}`), memberDoc(uid, role));
    }
  });

beforeEach(async () => {
  await env.clearFirestore();
  await seedAll();
});

const ws = (uid) => doc(as(env, uid), `workspaces/${W}`);
const member = (uid, target) => doc(as(env, uid), `workspaces/${W}/members/${target}`);

/** The roles screen's save: all three maps, every role with explicit values. */
const save = (uid, change = {}) => {
  const next = {
    roles: { ...roles }, scheme: { ...scheme },
    rolePermissions: Object.fromEntries(Object.keys(roles).map((r) => [
      r, { ...perms(), ...(rolePermissions[r] ?? {}) },
    ])),
  };
  change.edit?.(next);
  return updateDoc(ws(uid), next);
};

describe('roles_add', () => {
  const add = (held) => ({
    edit: (n) => {
      n.roles.r_new = 'New';
      n.scheme.r_new = 'r_dev';
      n.rolePermissions.r_new = perms(...held);
    },
  });

  it('adds a role with permissions the caller holds', async () => {
    await assertSucceeds(save('adder', add(['tasks_add'])));
  });

  it('cannot add a role with a permission the caller lacks', async () => {
    await assertDenied(save('adder', add(['tasks_add', 'tasks_delete'])));
  });

  it('cannot change, rename, re-link or delete existing roles', async () => {
    await assertDenied(save('adder', { edit: (n) => { n.rolePermissions.r_dev.tasks_edit = false; } }));
    await assertDenied(save('adder', { edit: (n) => { n.rolePermissions.r_none.tasks_add = true; } }));
    await assertDenied(save('adder', { edit: (n) => { n.roles.r_dev = 'Renamed'; } }));
    await assertDenied(save('adder', { edit: (n) => { n.scheme.r_dev = 'r_admin'; } }));
    await assertDenied(save('adder', { edit: (n) => { delete n.scheme.r_adder; } }));
    await assertDenied(save('adder', { edit: (n) => { delete n.roles.r_none; delete n.rolePermissions.r_none; } }));
  });
});

describe('roles_edit', () => {
  it('changes existing roles within the permissions the caller holds', async () => {
    await assertSucceeds(save('editor', {
      edit: (n) => {
        n.roles.r_none = 'Visitor';
        n.scheme.r_none = 'r_hr';
        n.rolePermissions.r_none.tasks_add = true;
        n.rolePermissions.r_dev.tasks_edit = false;
      },
    }));
  });

  it('cannot grant a permission the caller lacks', async () => {
    await assertDenied(save('editor', { edit: (n) => { n.rolePermissions.r_none.workspace_delete = true; } }));
    await assertDenied(updateDoc(ws('editor'), { 'rolePermissions.r_dev': ALL }));
  });

  it("cannot change the caller's own role, up or down", async () => {
    await assertDenied(save('editor', { edit: (n) => { n.rolePermissions.r_editor = ALL; } }));
    await assertDenied(save('editor', { edit: (n) => { n.rolePermissions.r_editor.tasks_add = false; } }));
    await assertDenied(save('admin', { edit: (n) => { n.rolePermissions.r_admin.people_add = false; } }));
  });

  it('cannot add or delete roles', async () => {
    await assertDenied(save('editor', { edit: (n) => { n.roles.r_new = 'New'; n.rolePermissions.r_new = perms(); } }));
    await assertDenied(save('editor', { edit: (n) => { delete n.roles.r_none; delete n.scheme.r_none; delete n.rolePermissions.r_none; } }));
  });

  it('cannot weaken a role that may delete the workspace', async () => {
    await assertDenied(save('editor', { edit: (n) => { n.rolePermissions.r_admin.tasks_edit = false; } }));
    await assertDenied(save('editor', { edit: (n) => { delete n.rolePermissions.r_admin; } }));
  });
});

describe('roles_delete', () => {
  const remove = (id) => ({
    edit: (n) => {
      delete n.roles[id];
      delete n.rolePermissions[id];
      delete n.scheme[id];
      for (const [k, v] of Object.entries(n.scheme)) if (v === id) delete n.scheme[k];
    },
  });

  it('deletes a role with every link to it', async () => {
    await assertSucceeds(save('deleter', remove('r_dev')));
  });

  it('cannot delete its own role or an admin role', async () => {
    await assertDenied(save('deleter', remove('r_deleter')));
    await assertDenied(save('deleter', remove('r_admin')));
  });

  it('cannot drop unrelated links, leave permissions behind, or edit', async () => {
    await assertDenied(save('deleter', { edit: (n) => { remove('r_none').edit(n); delete n.scheme.r_hr; } }));
    await assertDenied(save('deleter', { edit: (n) => { delete n.scheme.r_deleter; } }));
    await assertDenied(save('deleter', { edit: (n) => { delete n.roles.r_none; } }));
    await assertDenied(save('deleter', { edit: (n) => { n.rolePermissions.r_dev.tasks_edit = false; } }));
    await assertDenied(save('deleter', { edit: (n) => { n.roles.r_dev = 'Renamed'; } }));
  });
});

describe('saving the roles screen', () => {
  it('accepts a save that only spells out false permissions', async () => {
    for (const uid of ['admin', 'adder', 'editor', 'deleter']) {
      await assertSucceeds(save(uid));
      await seedAll();
    }
    await assertDenied(save('hr'));
  });

  it('lets an admin add, edit and delete in one save', async () => {
    await assertSucceeds(save('admin', {
      edit: (n) => {
        n.roles.r_new = 'Lead';
        n.rolePermissions.r_new = ALL;
        n.scheme.r_new = 'r_admin';
        n.scheme.r_dev = 'r_new';
        delete n.roles.r_none; delete n.rolePermissions.r_none; delete n.scheme.r_none;
      },
    }));
  });

  it('works when scheme is null, as in a new workspace', async () => {
    await seedAll({ scheme: null });
    await assertSucceeds(save('admin'));
  });

  // Rules may evaluate at most 1,000 expressions per request, which bounds
  // how many roles one save may change for someone who is not a full admin.
  const CHANGES = 4;
  const many = (count) => {
    const ids = Array.from({ length: count - 2 }, (_, i) => `x${i}`);
    return {
      roles: { r_admin: 'Admin', r_most: 'Most', ...Object.fromEntries(ids.map((i) => [i, i])) },
      scheme: Object.fromEntries(['r_most', ...ids].map((i) => [i, 'r_admin'])),
      rolePermissions: {
        r_admin: ALL,
        r_most: { ...ALL, workspace_delete: false, roles_edit: true },
        ...Object.fromEntries(ids.map((i) => [i, perms('tasks_add', 'tasks_edit')])),
      },
    };
  };
  const seedMany = async (count) => {
    await seedAll(many(count));
    await seed(env, (db) => setDoc(doc(db, `workspaces/${W}/members/most`), memberDoc('most', 'r_most')));
  };
  /** Changes the permissions of the first [changed] ordinary roles. */
  const changeSome = (count, changed) => {
    const next = many(count);
    for (let i = 0; i < changed; i++) {
      next.rolePermissions[`x${i}`] = perms('tasks_add', 'people_add');
    }
    return next;
  };

  it('checks up to 12 roles for a caller who lacks some permission', async () => {
    await seedMany(12);
    await assertSucceeds(updateDoc(ws('most'), changeSome(12, CHANGES)));
    await seedMany(12);
    const bad = changeSome(12, 1);
    bad.rolePermissions.x9 = ALL;
    await assertDenied(updateDoc(ws('most'), bad));
  });

  it('beyond 12 roles, only someone holding everything may change them', async () => {
    await seedMany(13);
    await assertDenied(updateDoc(ws('most'), changeSome(13, 1)));
    await assertSucceeds(updateDoc(ws('admin'), changeSome(13, 11)));
  });

  it('stays within the limit when roles_delete removes a role with 9 links', async () => {
    const before = many(12);
    before.rolePermissions.r_most = perms('roles_delete');
    for (let i = 1; i < 10; i++) before.scheme[`x${i}`] = 'x0';
    await seedAll(before);
    await seed(env, (db) => setDoc(doc(db, `workspaces/${W}/members/most`), memberDoc('most', 'r_most')));
    const after = structuredClone(before);
    delete after.roles.x0; delete after.rolePermissions.x0; delete after.scheme.x0;
    for (let i = 1; i < 10; i++) delete after.scheme[`x${i}`];
    await assertSucceeds(updateDoc(ws('most'), after));
  });
});

describe('assigning roles', () => {
  it('people_edit assigns roles within its own permissions, or none', async () => {
    await assertSucceeds(updateDoc(member('hr', 'dev'), { roleId: 'r_none' }));
    await assertSucceeds(updateDoc(member('hr', 'dev'), { roleId: null }));
    await assertSucceeds(updateDoc(member('admin', 'dev'), { roleId: 'r_admin' }));
  });

  it('people_edit cannot assign a role holding a permission it lacks', async () => {
    await assertDenied(updateDoc(member('hr', 'guest'), { roleId: 'r_admin' }));
    await assertDenied(updateDoc(member('hr', 'guest'), { roleId: 'r_dev' }));
  });

  it('nobody changes their own role', async () => {
    await assertDenied(updateDoc(member('hr', 'hr'), { roleId: 'r_none' }));
    await assertDenied(updateDoc(member('hr', 'hr'), { roleId: 'r_admin' }));
    await assertDenied(updateDoc(member('admin', 'admin'), { roleId: 'r_dev' }));
  });

  const invite = (uid, roleId) => {
    const email = 'new@example.test';
    return setDoc(doc(as(env, uid), `pending_assignments/${W}_${email}`), {
      id: `${W}_${email}`, workspaceId: W, inviterName: uid, inviterId: uid, roleId,
      email, createdAt: '2026-01-02T00:00:00.000', inviteeId: 'new',
    });
  };

  it('people_add invites only into roles within its own permissions', async () => {
    await assertDenied(invite('hr', 'r_admin'));
    await assertDenied(invite('hr', 'r_dev'));
    await assertSucceeds(invite('hr', 'r_none'));
  });

  it('an admin may invite into any role', async () => {
    await assertSucceeds(invite('admin', 'r_admin'));
  });
});

describe('last admin', () => {
  it('admins cannot demote or remove themselves', async () => {
    await assertDenied(updateDoc(member('admin', 'admin'), { roleId: null }));
    await assertDenied(deleteDoc(member('admin', 'admin')));
  });

  it('an admin may demote or remove another admin', async () => {
    await assertSucceeds(updateDoc(member('admin', 'admin2'), { roleId: 'r_dev' }));
    await seedAll();
    await assertSucceeds(deleteDoc(member('admin', 'admin2')));
  });

  it('people_edit and people_delete cannot touch an admin, but can others', async () => {
    await assertDenied(updateDoc(member('hr', 'admin'), { roleId: 'r_none' }));
    await assertDenied(deleteDoc(member('hr', 'admin')));
    await assertSucceeds(deleteDoc(member('hr', 'dev')));
  });

  it('workspace_delete alone cannot remove an admin while the workspace stays', async () => {
    await seedAll({
      rolePermissions: { ...rolePermissions, r_dev: { workspace_delete: true } },
    });
    await assertDenied(deleteDoc(member('dev', 'admin')));
    await assertSucceeds(deleteDoc(member('dev', 'guest')));
  });

  it('an admin can still delete the whole workspace, own membership included', async () => {
    const db = as(env, 'admin');
    const batch = writeBatch(db);
    const all = await getDocs(collection(db, `workspaces/${W}/members`));
    all.docs.forEach((d) => batch.delete(d.ref));
    batch.delete(doc(db, `workspaces/${W}`));
    await assertSucceeds(batch.commit());
  });

  it('members who are not admins can leave', async () => {
    await assertSucceeds(deleteDoc(member('dev', 'dev')));
    await assertSucceeds(deleteDoc(member('nobody', 'nobody')));
  });
});
