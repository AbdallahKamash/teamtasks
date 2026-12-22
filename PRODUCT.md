# TeamTasks — Product

## What it is

TeamTasks is a task manager for small teams in which every piece of work is
reviewed by someone. A task is assigned, done, submitted, and then approved or
sent back by the person the assignee reports to. It is built Arabic-first, works
equally in English, and runs on Android, iOS and the web from one Flutter
codebase with Firebase behind it.

## Who uses it

- **People doing the work** open the app to see what is due, tick off a
  checklist, hand the task in, and find out quickly when something comes back.
- **People reviewing the work** open it to see what is waiting for them,
  approve it or reject it with a reason, and keep an eye on what they assigned.
- **Whoever runs the workspace** invites people, defines roles, decides who
  reports to whom, and sets what each role may do.

One person is often all three, in more than one workspace.

## How it is organised

| Place | Answers |
| --- | --- |
| **Today** | What needs me now? Reviews waiting, work returned, overdue, due today. |
| **Tasks** | Everything open: mine, assigned by me, and what is done. Search, filter, sort. |
| **Inbox** | Invitations to answer and what happened to my tasks, across all workspaces. |
| **Workspace** | Who is here, the roles, and the workspace's own settings. |

A task page reads like a document: the title, where it stands on its review
path, its properties, a checklist, and a timeline of everything that happened
to it, with comments.

## The review path

`assigned → submitted for review → completed`, or `→ rejected → assigned` again.

- The assignee submits to the role they report to. If their role reports to no
  one, submitting completes the task directly.
- Only the reviewer can approve or reject, and never their own work. A
  rejection needs a reason, which the assignee sees at the top of the task.
- An approval can be undone by the approver for ten minutes.
- These rules are enforced by the Firestore security rules, not only by the
  interface.

## Roles and permissions

A workspace defines its own roles. Each role has permissions in four groups —
workspace, tasks, roles, people — and reports to at most one other role.
Nobody can change their own role, grant a permission they do not hold, or
assign someone to a role more powerful than their own.

## Principles

1. **The next action is obvious.** Each screen has one primary action; Today
   is ordered by who is waiting on whom.
2. **Calm by default, red only when it matters.** One signal colour, reserved
   for overdue, rejected, very urgent, unread, errors and destructive actions.
3. **Both languages are first-class.** Layout, typography, dates and plurals
   are correct in Arabic and English; nothing is a mirrored afterthought.
4. **Honest states.** Loading, empty, offline and failed are different and
   say so. Work done offline is kept and sent later; what truly needs a
   connection says that instead of spinning.
5. **Usable by everyone.** Screen-reader labels, 48 dp targets, text up to
   200%, reduced motion, keyboard and pointer on larger screens.
6. **Phone first, not phone only.** A bottom bar on phones, a rail on small
   tablets, a sidebar with list and detail side by side on wide windows.
