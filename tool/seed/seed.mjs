// Seeds the LOCAL Firebase emulators with demo data.
// Refuses to run unless the emulator host variables are set, so it can
// never write to the real project. Run through tool/emulators.sh --seed.
//
// Due dates are relative to the moment of seeding, so re-seed before a demo
// to get tasks that are overdue, due today and upcoming.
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
const ALL = Object.fromEntries(PERMISSION_KEYS.map((k) => [k, true]));

initializeApp({ projectId: process.env.GCLOUD_PROJECT ?? 'team-tasks-203' });
const auth = getAuth();
const db = getFirestore();

const base = new Date();
/** A moment `days` days from now at `hour` o'clock local time. */
function at(days, hour = 17) {
  const d = new Date(base);
  d.setDate(d.getDate() + days);
  d.setHours(hour, 0, 0, 0);
  return d;
}
const iso = (d) => d.toISOString();
const ts = (d) => Timestamp.fromDate(d);

async function user(uid, email, displayName) {
  await auth.createUser({ uid, email, displayName, password: SEED_PASSWORD, emailVerified: true })
    .catch((e) => { if (e.code !== 'auth/uid-already-exists') throw e; });
  await db.doc(`users/${uid}`).set({
    email, displayName, pfp: '', dob: null, createdAt: Timestamp.now(),
  });
  await db.doc(`email_lookup/${email}`).set({ uid, displayName });
  return { uid, email, displayName };
}

const lead = await user('lead', 'lead@example.test', 'Lina Lead');
const dev = await user('dev', 'dev@example.test', 'Omar Dev');
const sara = await user('sara', 'sara@example.test', 'Sara Nasser');
const ahmad = await user('ahmad', 'ahmad@example.test', 'أحمد سالم');

async function workspace(id, data, members) {
  await db.doc(`workspaces/${id}`).set({
    id, logoUrl: null, createdAt: iso(at(-60)), ...data,
  });
  for (const [m, roleId] of members) {
    await db.doc(`workspaces/${id}/members/${m.uid}`).set({
      uid: m.uid, email: m.email, displayName: m.displayName,
      roleId, pfp: null, joinedAt: iso(at(-50)),
    });
  }
}

const ws = 'demo-workspace';
await workspace(ws, {
  name: 'Demo Team',
  color: '#1E5AA8',
  description: 'Seeded workspace for local development.',
  roles: { r_lead: 'Lead', r_dev: 'Developer', r_design: 'Designer' },
  scheme: { r_dev: 'r_lead', r_design: 'r_lead' },
  rolePermissions: {
    r_lead: ALL,
    r_dev: { tasks_add: true },
    r_design: { tasks_add: true },
  },
}, [[lead, 'r_lead'], [dev, 'r_dev'], [sara, 'r_design'], [ahmad, 'r_dev']]);

const ws2 = 'marketing-workspace';
await workspace(ws2, {
  name: 'فريق التسويق',
  color: '#1E7A46',
  description: 'مساحة عمل تجريبية باللغة العربية.',
  roles: { r_admin: 'مدير', r_member: 'عضو' },
  scheme: { r_member: 'r_admin' },
  rolePermissions: { r_admin: ALL, r_member: { tasks_add: true } },
}, [[ahmad, 'r_admin'], [lead, 'r_member'], [sara, 'r_member']]);

// Legacy membership index the app still reads as a fallback.
const memberships = { lead: [ws, ws2], dev: [ws], sara: [ws, ws2], ahmad: [ws, ws2] };
for (const [uid, ids] of Object.entries(memberships)) {
  await db.doc(`users_workspaces/${uid}`).set({
    workspaces: ids.map((workspaceId) => ({ workspaceId })),
  });
}

// An invitation waiting in Omar's inbox.
await db.doc('pending_assignments/invite-dev-marketing').set({
  id: 'invite-dev-marketing', workspaceId: ws2, inviterName: ahmad.displayName,
  inviterId: ahmad.uid, roleId: 'r_member', email: dev.email, createdAt: ts(at(-1, 9)),
});

const item = (id, title, done = false) => ({ id, title, done });
const review = (submitted) => ({ reviewerRoleId: 'r_lead', lastSubmittedAt: iso(submitted) });

/** [task fields, activity entries] */
const tasks = [
  // Omar's open work.
  [{ id: 'task-overdue', title: 'Fix the crash when opening a task offline', type: 'urgent', status: 'assigned',
     assigneeId: 'dev', workerId: 'dev', dueAt: at(-3), created: at(-9),
     description: 'Happens on Android 14 when the device has been offline for more than a minute.',
     checklist: [item('c1', 'Reproduce on a real device', true), item('c2', 'Find the failing listener'), item('c3', 'Add a regression test')] }],
  [{ id: 'task-today', title: 'Hotfix: sign-in button stays disabled', type: 'very_urgent', status: 'assigned',
     assigneeId: 'dev', workerId: 'dev', dueAt: at(0), created: at(-1) }],
  [{ id: 'task-tomorrow', title: 'Draft the onboarding copy', type: 'normal', status: 'assigned',
     assigneeId: 'dev', workerId: 'dev', dueAt: at(1), created: at(-4),
     checklist: [item('c1', 'Welcome screen', true), item('c2', 'Empty states', true), item('c3', 'Invitation email')] }],
  [{ id: 'task-arabic', title: 'مراجعة الترجمة العربية لشاشة الإعدادات', type: 'suggestion', status: 'assigned',
     assigneeId: 'dev', workerId: 'dev', dueAt: at(5), created: at(-2),
     description: 'التأكد من أن جميع النصوص واضحة وطبيعية، وأن الأرقام تظهر بالشكل الصحيح.' }],
  [{ id: 'task-nodate', title: 'Tidy up unused image assets', type: 'normal', status: 'assigned',
     assigneeId: 'dev', workerId: 'dev', created: at(-12) }],
  [{ id: 'task-rejected', title: 'Update the icon set', type: 'suggestion', status: 'rejected',
     assigneeId: 'dev', workerId: 'dev', dueAt: at(-1), created: at(-7),
     meta: { rejectedAt: iso(at(-1, 11)), rejectionReason: 'Use the outline set, and keep the chevrons mirrored in Arabic.' } },
   [['submitted', 'dev', 'Omar Dev', '', at(-2, 15)],
    ['rejected', 'lead', 'Lina Lead', 'Use the outline set, and keep the chevrons mirrored in Arabic.', at(-1, 11)],
    ['comment', 'dev', 'Omar Dev', 'Understood. I will switch to the outline set today.', at(-1, 12)]]],
  // Waiting for Lina's review.
  [{ id: 'task-review-1', title: 'Fix login screen spacing', type: 'urgent', status: 'submitted_for_review',
     assigneeId: 'lead', workerId: 'dev', dueAt: at(0), created: at(-5), meta: review(at(-1, 16)),
     checklist: [item('c1', 'Phone', true), item('c2', 'Tablet', true)] },
   [['submitted', 'dev', 'Omar Dev', '', at(-1, 16)],
    ['comment', 'dev', 'Omar Dev', 'Checked on a 360 dp phone and on a tablet.', at(-1, 16)]]],
  [{ id: 'task-review-2', title: 'New empty-state illustrations', type: 'normal', status: 'submitted_for_review',
     assigneeId: 'lead', workerId: 'sara', dueAt: at(2), created: at(-6), meta: review(at(0, 9)) },
   [['submitted', 'sara', 'Sara Nasser', '', at(0, 9)]]],
  [{ id: 'task-review-3', title: 'تحديث صفحة الأسعار', type: 'normal', status: 'under_review',
     assigneeId: 'lead', workerId: 'ahmad', dueAt: at(3), created: at(-8), meta: review(at(-2, 10)) },
   [['submitted', 'ahmad', 'أحمد سالم', '', at(-2, 10)]]],
  // Lina's own work (no reviewer above her).
  [{ id: 'task-lead-1', title: 'Plan the next release', type: 'normal', status: 'assigned',
     assigneeId: 'lead', workerId: 'lead', dueAt: at(0), created: at(-3),
     checklist: [item('c1', 'Collect open issues', true), item('c2', 'Agree the scope'), item('c3', 'Write the announcement')] }],
  [{ id: 'task-lead-2', title: 'Renew the developer account', type: 'urgent', status: 'assigned',
     assigneeId: 'lead', workerId: 'lead', dueAt: at(6), created: at(-1) }],
  // Sara's and Ahmad's open work, assigned by Lina.
  [{ id: 'task-sara-1', title: 'Design the workspace switcher', type: 'normal', status: 'assigned',
     assigneeId: 'sara', workerId: 'sara', dueAt: at(-1), created: at(-10) }],
  [{ id: 'task-ahmad-1', title: 'كتابة ملاحظات الإصدار', type: 'normal', status: 'assigned',
     assigneeId: 'ahmad', workerId: 'ahmad', dueAt: at(4), created: at(-2) }],
  // Finished.
  [{ id: 'task-done-1', title: 'Ship the release notes', type: 'normal', status: 'completed',
     assigneeId: 'lead', workerId: 'dev', dueAt: at(-4), created: at(-14),
     meta: { completedAt: iso(at(-4, 14)), approvedBy: 'lead' } },
   [['submitted', 'dev', 'Omar Dev', '', at(-5, 17)], ['approved', 'lead', 'Lina Lead', '', at(-4, 14)]]],
  [{ id: 'task-done-2', title: 'Set up crash reporting', type: 'urgent', status: 'completed',
     assigneeId: 'lead', workerId: 'dev', created: at(-20),
     meta: { completedAt: iso(at(-11, 10)), approvedBy: 'lead' } },
   [['submitted', 'dev', 'Omar Dev', '', at(-12, 17)], ['approved', 'lead', 'Lina Lead', '', at(-11, 10)]]],
  [{ id: 'task-done-3', title: 'Agree the colour palette', type: 'normal', status: 'completed',
     assigneeId: 'lead', workerId: 'sara', created: at(-25),
     meta: { completedAt: iso(at(-18, 12)), approvedBy: 'lead' } }],
];

let activityCount = 0;
for (const [t, activity = []] of tasks) {
  const { created, dueAt, ...rest } = t;
  await db.doc(`tasks/${t.id}`).set({
    description: '', meta: null, checklist: [], ...rest,
    ...(dueAt ? { dueAt: ts(dueAt) } : {}),
    workspaceId: ws, creatorId: 'lead',
    createdAt: iso(created), updatedAt: ts(created),
  });
  const entries = [['created', 'lead', 'Lina Lead', '', created], ...activity];
  for (const [i, [type, authorId, authorName, body, when]] of entries.entries()) {
    const id = `a${i}`;
    await db.doc(`tasks/${t.id}/activity/${id}`).set({
      id, taskId: t.id, workspaceId: ws, authorId, authorName, type, body, createdAt: ts(when),
    });
    activityCount++;
  }
}

const notifications = [
  ['n1', 'dev', 'task_assigned', 'New task', 'Hotfix: sign-in button stays disabled', 'task-today', at(-1, 9), false],
  ['n2', 'dev', 'task_rejected', 'Task rejected', 'Update the icon set', 'task-rejected', at(-1, 11), false],
  ['n3', 'dev', 'task_approved', 'Task approved', 'Ship the release notes', 'task-done-1', at(-4, 14), true],
  ['n4', 'lead', 'task_submitted', 'Ready for review', 'Fix login screen spacing', 'task-review-1', at(-1, 16), false],
  ['n5', 'lead', 'task_submitted', 'Ready for review', 'New empty-state illustrations', 'task-review-2', at(0, 9), false],
  ['n6', 'lead', 'task_submitted', 'Ready for review', 'تحديث صفحة الأسعار', 'task-review-3', at(-2, 10), true],
];
for (const [id, userId, type, title, body, relatedId, when, isRead] of notifications) {
  await db.doc(`notifications/${id}`).set({
    id, userId, workspaceId: ws, title, body, type, relatedId, createdAt: ts(when), isRead,
    // What the app writes too, so that each reader sees their own language.
    params: { taskTitle: body },
  });
}

console.log(
  `Seeded 4 users, 2 workspaces, ${tasks.length} tasks, ${activityCount} activity entries, ` +
  `${notifications.length} notifications and 1 invitation. ` +
  'Sign in as lead@example.test or dev@example.test.',
);
