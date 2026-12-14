// Seeds the LOCAL Firebase emulators with demo data (guide step 51).
// Refuses to run unless the emulator host variables are set, so it can
// never write to the real project. Run through tool/emulators.sh --seed.
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';

if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  console.error('Refusing to seed: FIRESTORE_EMULATOR_HOST and FIREBASE_AUTH_EMULATOR_HOST must be set.');
  process.exit(1);
}

// Local emulator test accounts only.
const SEED_PASSWORD = 'emulator-only-123';
const PERMISSION_KEYS = [
  'workspace_edit', 'workspace_delete',
  'tasks_add', 'tasks_edit', 'tasks_delete',
  'messages_add', 'messages_edit', 'messages_delete',
  'roles_add', 'roles_edit', 'roles_delete',
  'people_add', 'people_edit', 'people_delete',
];

initializeApp({ projectId: process.env.GCLOUD_PROJECT ?? 'team-tasks-203' });
const auth = getAuth();
const db = getFirestore();

async function user(uid, email, displayName) {
  await auth.createUser({ uid, email, displayName, password: SEED_PASSWORD, emailVerified: true })
    .catch((e) => { if (e.code !== 'auth/uid-already-exists') throw e; });
  await db.doc(`users/${uid}`).set({
    email, displayName, pfp: '', dob: null, createdAt: Timestamp.now(),
  });
  return { uid, email, displayName };
}

const lead = await user('lead', 'lead@example.test', 'Lina Lead');
const dev = await user('dev', 'dev@example.test', 'Omar Dev');

const ws = 'demo-workspace';
const now = new Date().toISOString();
await db.doc(`workspaces/${ws}`).set({
  id: ws,
  name: 'Demo Team',
  color: '#7C3AED',
  description: 'Seeded workspace for local development.',
  logoUrl: null,
  roles: { r_lead: 'Lead', r_dev: 'Developer' },
  scheme: { r_dev: 'r_lead' },
  createdAt: now,
  rolePermissions: {
    r_lead: Object.fromEntries(PERMISSION_KEYS.map((k) => [k, true])),
    r_dev: { tasks_add: true },
  },
});
for (const [m, roleId] of [[lead, 'r_lead'], [dev, 'r_dev']]) {
  await db.doc(`workspaces/${ws}/members/${m.uid}`).set({
    uid: m.uid, email: m.email, displayName: m.displayName,
    roleId, pfp: null, joinedAt: now,
  });
  // Legacy membership index the app still reads (replaced in guide step 64).
  await db.doc(`users_workspaces/${m.uid}`).set({ workspaces: [{ workspaceId: ws }] });
}

const tasks = [
  { id: 'task-1', title: 'Draft onboarding copy', type: 'normal', status: 'assigned', assigneeId: 'dev', workerId: 'dev' },
  { id: 'task-2', title: 'Fix login spacing', type: 'urgent', status: 'submitted_for_review', assigneeId: 'lead', workerId: 'dev', meta: { reviewerRoleId: 'r_lead', lastSubmittedAt: now } },
  { id: 'task-3', title: 'Ship release notes', type: 'normal', status: 'completed', assigneeId: 'lead', workerId: 'dev', meta: { completedAt: now } },
  { id: 'task-4', title: 'Update icons', type: 'suggestion', status: 'rejected', assigneeId: 'dev', workerId: 'dev', meta: { rejectedAt: now, rejectionReason: 'Use the outline set.' } },
  { id: 'task-5', title: 'Hotfix crash on launch', type: 'very_urgent', status: 'assigned', assigneeId: 'dev', workerId: 'dev' },
];
for (const t of tasks) {
  await db.doc(`tasks/${t.id}`).set({
    description: '', meta: null, ...t,
    workspaceId: ws, creatorId: 'lead', createdAt: now,
  });
}

console.log('Seeded 2 users, 1 workspace and 5 tasks. Sign in as lead@example.test or dev@example.test.');
