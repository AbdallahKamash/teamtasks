# Live Firestore rules

## Current

The live ruleset is `firestore.rules` as of commit `4f3ae37`, deployed on 2026-12-23. Before that the live rules were those of commit `74971ce`, deployed on 2026-12-22 together with `firestore.indexes.json` (indexes first, then rules). Before those they were those of commit `34decaa`, deployed on 2026-12-14 to allow notification `params` (step 94); the first deploy was the same day, from `d135879` (guide step 68). Deploy changes with:

```bash
cd test/rules && npm test
```

```bash
firebase deploy --only firestore:rules --project team-tasks-203
```

The tests start their own Firestore emulator on port 8089 (`test/rules/firebase.json`), so they can run beside `tool/emulators.sh`.

### What changed at the 2026-12-23 deploy

- **Joining a workspace** needs an invitation whose own `workspaceId` and `email` match. Before, only its id was checked, and an invitation from another workspace could have the same id, which let a stranger join with any role.
- **Deleting an account** also deletes `users/{uid}`. Before, the rules refused, and the email stayed.

Both work with every installed build.

## Rollback

The Firebase console keeps every published ruleset. Open project `team-tasks-203`, then **Firestore Database → Rules**, open the history panel, pick the version to return to and publish it.

The rules from before step 68 were not copied into this repo. The console history is the only record of them.

## What changed for users at the 2026-12-14 deploy

- **Older app builds:** they can no longer remove members or delete workspaces, because those actions wrote other users' `users_workspaces` docs. Everything else keeps working.
- **Invitations sent before 2026-12-14:** they have random ids and can't be accepted. Re-send them.
- **Inviting existing users:** someone can be invited by email only after they've opened the app once on the current version, which publishes their `email_lookup` entry.
- **Unverified accounts:** they can't read workspace data. The app already keeps them on the verify screen.
- **Not covered without Cloud Functions:** protecting a workspace's last admin, and deleting very large workspaces (over about 450 documents) in one go.

## What changed for users at the 2026-12-22 deploy

To go back to the rules of 2026-12-14, publish that version from the console history, or deploy `firestore.rules` as it is in commit `34decaa`. The indexes can stay: an unused index refuses nothing.

### Older installed builds

"Older" means every build whose data layer has not been changed to match these rules, including the current production app.

- **Deleting a workspace stops working.** Those builds first list every notification in the workspace, which is now refused. The delete fails before anything is removed, so no data is half-deleted. Release a build that lists only the user's own notifications before deploying, or accept this.
- **Completing a task directly is refused when the user's role has a manager role.** Older builds complete directly when nobody holds the manager role, so those users get an error until someone holds it or the hierarchy changes.
- **Changing the assignee of a task in review from the edit form is refused**, because those builds also make the new assignee the worker, who would then review their own work.
- **Rejecting a task whose worker has left is still refused**, as it is today. Approving it still works, unless the notification sent in the same batch goes to someone who has left.
- Creating, submitting, approving, rejecting, reassigning and editing tasks otherwise work as before. Tests cover the exact writes.

### What changes for users

- **Roles:** `roles_add` only adds roles, `roles_edit` only changes them, `roles_delete` only removes them. Nobody can grant a permission they lack, or change the permissions of their own role.
- **Assigning and inviting:** `people_edit` and `people_add` work only with roles whose permissions the user also holds. For example, someone with only `people_add` can't invite into a role that has `tasks_add`. Nobody can change their own role.
- **Admins** (roles with `workspace_delete`) can't leave a workspace or demote themselves. Another admin has to remove or demote them. Only someone holding all of an admin's permissions can demote or remove that admin, or weaken or delete the admin role.
- **Role editors who don't hold every permission** can change role permissions only in workspaces with up to 12 roles, and about 4 roles per save. Rules can evaluate only 1,000 expressions per request. Full admins have no such limit.
- **Reviews:** a worker can't submit to themself, or approve or reject their own task, whatever their permissions. `tasks_edit` no longer completes, approves or rejects tasks; only the assignee does.
- **Undoing an approval** (`completed` back to `submitted_for_review`) is allowed for 10 minutes, only for the person who approved the task (`meta.approvedBy`) and only while it is still assigned to them. The worker can't do it. Approvals made by older builds can't be undone, because those builds don't store `meta.approvedBy` or `updatedAt`. Reopening a completed task to `assigned` works as before.
- **Tasks:** `dueAt`, `checklist` and `updatedAt` are accepted. The worker and the assignee can update the checklist until the task is completed. Changing `dueAt` needs `tasks_edit`.
- **Notifications:** only the five types the app uses are accepted. Only the recipient can read or delete a notification, so deleting a workspace leaves other people's notifications behind.
- **Activity:** `tasks/{taskId}/activity` opens to workspace members.

### How the last admin is protected

Rules can't count members. Instead, admins can't demote or remove themselves, their own role's permissions are fixed for them, and only an equal can act on another admin. Whoever removes an admin is therefore an admin who stays.

### What stays unprotected

- **Two admins demoting each other at the same moment.** Each write may be checked before the other lands. This is not tested.
- **A workspace that already has no admin** can't be repaired by these rules.
- **The workspace creator** has no special protection, because no document records who created the workspace. Another admin with the same permissions can remove them.
- **Accounts:** an admin who deletes their account or loses access to it still counts as the last admin.
- **Choice of reviewer:** a worker can submit to any other member, not only to someone in the manager role.
- **Hierarchy:** someone with `roles_edit` can remove their own role's manager, and then complete their own tasks without review.
- **Taking work out of review:** someone with `tasks_edit` can set their own task back to `assigned` and give it to somebody else.
- **Invitations sent before the deploy** keep their role, even one the inviter could not hand out now.
- **The undo window** is counted from `updatedAt`, which the app sets. An approver who writes a later time, or a `tasks_edit` holder who edits the completed task, makes the window longer.
- **Checklist items** are not checked one by one, only that there are at most 50.
- **Activity entries** prove who wrote them, not that the event happened: a member can add an `approved` entry by hand, and `authorName` is free text.
- **Activity left after a task is deleted** can't be removed by the app, since only a comment's author can delete it. Someone who knows the old task id could create a task with that id in their own workspace and read the entries.
- **Large workspaces:** deleting more than about 450 documents takes several batches, so a failure can still leave a workspace partly deleted. A user with `workspace_delete` but not every permission may be refused if other admins have to be removed in an earlier batch.
