import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, documentId, getDoc, getDocs, query, setDoc,
  updateDoc, where, writeBatch,
} from 'firebase/firestore';
import { as, assertDenied, createEnv } from './helpers.js';
import { memberDoc, PERMISSIONS, seedInvite, seedWorkspace, W, workspaceDoc } from './fixtures.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => {
  await env.clearFirestore();
  await seedWorkspace(env);
});
afterAll(async () => { await env.cleanup(); });

describe('creating a workspace', () => {
  const newWorkspace = (roleId) => ({
    ...workspaceDoc,
    id: 'w2',
    rolePermissions: { [roleId]: Object.fromEntries(PERMISSIONS.map((p) => [p, true])) },
    roles: { [roleId]: 'Admin' },
  });

  it('succeeds when the creator adds themself as a member in the same batch', async () => {
    const db = as(env, 'sam');
    const batch = writeBatch(db);
    batch.set(doc(db, 'workspaces/w2'), newWorkspace('r1'));
    batch.set(doc(db, 'workspaces/w2/members/sam'), memberDoc('sam', 'r1'));
    await assertSucceeds(batch.commit());
  });

  it('fails without the creator membership, or with an undefined role', async () => {
    const db = as(env, 'sam');
    await assertDenied(setDoc(doc(db, 'workspaces/w2'), newWorkspace('r1')));
    const batch = writeBatch(db);
    batch.set(doc(db, 'workspaces/w2'), newWorkspace('r1'));
    batch.set(doc(db, 'workspaces/w2/members/sam'), memberDoc('sam', 'r_missing'));
    await assertDenied(batch.commit());
  });

  it('fails for unverified accounts', async () => {
    const db = as(env, 'sam', { verified: false });
    const batch = writeBatch(db);
    batch.set(doc(db, 'workspaces/w2'), newWorkspace('r1'));
    batch.set(doc(db, 'workspaces/w2/members/sam'), memberDoc('sam', 'r1'));
    await assertDenied(batch.commit());
  });
});

describe('reading', () => {
  it('lets members read the workspace and its members', async () => {
    const db = as(env, 'dev');
    await assertSucceeds(getDoc(doc(db, `workspaces/${W}`)));
    await assertSucceeds(getDocs(collection(db, `workspaces/${W}/members`)));
  });

  it('hides it from outsiders, but shows it to invitees', async () => {
    await assertDenied(getDoc(doc(as(env, 'eve'), `workspaces/${W}`)));
    await assertDenied(getDocs(collection(as(env, 'eve'), `workspaces/${W}/members`)));
    await seedInvite(env, 'sam', 'r_dev');
    await assertSucceeds(getDoc(doc(as(env, 'sam'), `workspaces/${W}`)));
  });

  it('allows the documentId-in query only for your own workspaces', async () => {
    // WorkspaceRepository.watchWorkspacesByIds loads workspaces this way.
    const db = as(env, 'dev');
    await assertSucceeds(
      getDocs(query(collection(db, 'workspaces'), where(documentId(), 'in', [W]))),
    );
    await assertDenied(
      getDocs(query(collection(db, 'workspaces'), where(documentId(), 'in', [W, 'someone-elses']))),
    );
  });
});

describe('editing', () => {
  it('needs workspace_edit to rename', async () => {
    await assertDenied(updateDoc(doc(as(env, 'dev'), `workspaces/${W}`), { name: 'Hijacked' }));
    await assertSucceeds(updateDoc(doc(as(env, 'admin'), `workspaces/${W}`), { name: 'Renamed' }));
  });

  it('needs a roles permission to change permissions', async () => {
    const grantAll = {
      'rolePermissions.r_dev': Object.fromEntries(PERMISSIONS.map((p) => [p, true])),
    };
    await assertDenied(updateDoc(doc(as(env, 'dev'), `workspaces/${W}`), grantAll));
    await assertSucceeds(updateDoc(doc(as(env, 'admin'), `workspaces/${W}`), grantAll));
  });

  it('never lets id or createdAt change', async () => {
    await assertDenied(updateDoc(doc(as(env, 'admin'), `workspaces/${W}`), { createdAt: 'x' }));
  });

  it('needs workspace_delete to delete', async () => {
    await assertDenied(deleteDoc(doc(as(env, 'dev'), `workspaces/${W}`)));
    await assertSucceeds(deleteDoc(doc(as(env, 'admin'), `workspaces/${W}`)));
  });
});

describe('members', () => {
  it('blocks joining without an invitation', async () => {
    const db = as(env, 'eve');
    await assertDenied(setDoc(doc(db, `workspaces/${W}/members/eve`), memberDoc('eve', 'r_admin')));
  });

  it('lets an invitee join only with the invited role', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    const db = as(env, 'sam');
    await assertDenied(setDoc(doc(db, `workspaces/${W}/members/sam`), memberDoc('sam', 'r_admin')));
    await assertSucceeds(setDoc(doc(db, `workspaces/${W}/members/sam`), memberDoc('sam', 'r_dev')));
  });

  it('matches the invite email case-insensitively', async () => {
    await seedInvite(env, 'sam', 'r_dev');
    const db = as(env, 'sam', { email: 'Sam@Example.test' });
    await assertSucceeds(
      setDoc(doc(db, `workspaces/${W}/members/sam`), {
        ...memberDoc('sam', 'r_dev'),
        email: 'Sam@Example.test',
      }),
    );
  });

  it('blocks self-promotion', async () => {
    await assertDenied(updateDoc(doc(as(env, 'dev'), `workspaces/${W}/members/dev`), { roleId: 'r_admin' }));
  });

  it('lets people_edit assign a defined role, not an unknown one', async () => {
    const db = as(env, 'admin');
    await assertSucceeds(updateDoc(doc(db, `workspaces/${W}/members/dev`), { roleId: 'r_admin' }));
    await assertDenied(updateDoc(doc(db, `workspaces/${W}/members/dev`), { roleId: 'r_ghost' }));
  });

  it('lets members update only their own name and avatar', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'dev'), `workspaces/${W}/members/dev`), { displayName: 'Dev 2' }));
    await assertDenied(updateDoc(doc(as(env, 'dev'), `workspaces/${W}/members/admin`), { displayName: 'x' }));
  });

  it('lets members leave, and only people_delete remove others', async () => {
    await assertDenied(deleteDoc(doc(as(env, 'dev'), `workspaces/${W}/members/admin`)));
    await assertSucceeds(deleteDoc(doc(as(env, 'admin'), `workspaces/${W}/members/dev`)));
    await seedWorkspace(env);
    await assertSucceeds(deleteDoc(doc(as(env, 'dev'), `workspaces/${W}/members/dev`)));
  });
});
