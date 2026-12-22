# Firestore listeners

Every live query of the app, who opens it and when it ends. Update this table
when you add a `snapshots()` call or a provider that uses one.

Three rules keep the number down:

- One listener per query. Streams that read the same documents share it through
  `SharedQueries` (`lib/data/services/shared_queries.dart`).
- Every stream of models ends with `distinctByValue()`, so a snapshot that
  changes no model rebuilds nothing.
- Every provider in the first table is in `userDataProviders`
  (`session_providers.dart`), which sign-out resets.
  `test/data/session_teardown_test.dart` checks it.

## Live providers

"5 min" means `keepStreamCached`: the listener ends five minutes after the last
watcher is gone, so switching tabs or going back costs no read. "Session" means
it runs until sign-out.

| Provider | Query | Bound | Watched by | Ends |
|---|---|---|---|---|
| `currentUserData` | `users/{uid}` | 1 document | shell avatar, settings, profile, first run, invitations | session |
| `workspaceIds`, `myRoleIds` | collection group `members` where `uid` = me (one shared listener) | one per workspace of the user | router, shell, `workspaces`, permissions | session |
| `workspaces`, and `rolePermissions(id)` of a listed workspace | `workspaces` where id in the user's ids (one shared listener per set of ids, one query per 30 ids) | one per workspace of the user | router, shell, switcher, Today, Inbox, workspace | `workspaces`: session; `rolePermissions`: 5 min |
| `rolePermissions(id)` and the workspace itself, not (yet) in that list | `workspaces` where id in `[id]` (one shared listener) | 1 document | `workspaceContext`, only for such a workspace | 5 min |
| `workspaceMembers(id)` | `workspaces/{id}/members` | people in one workspace, at most a few hundred | `workspaceContext`, switcher rows, workspace home; `currentUserPermissions` and `myRoleId` only when `myRoleIds` has no answer | 5 min |
| `pendingAssignments` | `pending_assignments` where `email` = mine | one per inviting workspace (fixed ids) | shell badge, Inbox, first run | session |
| `sentInvitations(id)` | `pending_assignments` where `workspaceId` = id | one per invited address (fixed ids) | members screen | with the screen |
| `appNotifications` | `notifications` where `userId` = me, newest first | limit 100 | shell badge, Inbox | session |
| `myOpenTasks(id)` | open `tasks` assigned to or worked on by me | limit 200 | Today, Tasks, workspace home | 5 min |
| `assignedByMeOpenTasks(id)` | open `tasks` created by me | limit 200 | Tasks | 5 min |
| `doneTasks(id)` | completed `tasks` of mine, newest first | first 30 live, older pages read once | Tasks, workspace home | 5 min |
| `task(id)` | `tasks/{id}` | 1 document | task detail, edit form | 5 min |
| `taskActivity(id)` | `tasks/{id}/activity`, latest | limit 200 | task detail | with the screen |

While the index of the membership query is still building, `users_workspaces/{uid}`
is listened to instead. It has no roles, so permissions then come from
`workspaceMembers`.

`includeMetadataChanges` is on for two queries, because something reads the
metadata: the membership query (an empty cache is not "no workspace") and
`myOpenTasks` (the connection banner).

`workspaceContext`, `currentUserPermissions`, `myRoleId`, `assignableRoles`,
`selectedWorkspace`, `workspaceSelection`, `todayGroups` and
`unreadNotificationsCount` only combine the providers above. `workspaceById`
reads once and keeps the answer for 5 min.

## Reads without a limit

One-off reads that must see everything, so they have none on purpose:
`markAllAsRead` (all unread notifications), `deleteWorkspace` (everything in the
workspace), `leaveBlock` and `getWorkspaceMembers` (all members).

## Cold start to Today

Signed in, two workspaces, compact window:

| Listener | Before | Now |
|---|---|---|
| `users/{uid}` | 1 | 1 |
| membership records | 1 | 1 |
| workspaces | 1 | 1 |
| selected workspace again, for its role permissions | 1 | shared |
| invitations | 1 | 1 |
| notifications | 1 | 1 |
| my open tasks | 1 | 1 |
| members of the selected workspace | 1 | only when Today has tasks to list |
| **Total** | **8** | **6**, or 7 with tasks |

## Warm cache

`LocalCacheService` keeps the user, their workspaces and the first 50 tasks of
each list in shared preferences. It writes only what differs from what is
stored. The workspaces are not capped: leaving one out would briefly select
another at the next start.
