# TeamTasks — Mistara redesign: 25-phase plan

**Goal:** fix every known defect, rebuild the whole interface on a new identity (Mistara), add the task features a team actually needs, and prove the result on one iOS simulator and one Android emulator.

**Spec:** [`docs/design/IDENTITY.md`](design/IDENTITY.md) for everything visual. This file for scope, order and ownership. The older [`IMPROVEMENT_GUIDE.md`](IMPROVEMENT_GUIDE.md) stays as background; where the two disagree, this plan wins.

**Stack:** Flutter 3.50 / Dart 3.14, `material_ui` + `cupertino_ui`, Riverpod 3 with `riverpod_generator`, `go_router` 18, Firebase Auth + Cloud Firestore (project `team-tasks-203`), `freezed` + `json_serializable`.

**Baseline (2026-12-22, branch `claude/nostalgic-mcnulty-355afd`):** analyzer 0 issues, 140/140 tests passing, 22,746 lines of hand-written Dart.

## Where the app stands

Four audits were run before this plan. The short version:

- **Correctness.** Ten high-impact defects, listed in Phase 9. The worst: a user who has just verified their email can be locked out, because the auth token is never refreshed and the rules read `email_verified` from it.
- **Security.** Any single `roles_*` permission can rewrite every role's permissions; `people_edit` can promote itself to admin; an assignee can mark a task completed without review.
- **Architecture.** A migration stopped halfway: every screen still lives in `lib/screens`, shared widgets in `lib/components`, models in `lib/models`.
- **Design.** Tailwind-violet on grey, one card style for everything, tint pills everywhere, default Flutter app icon and splash on both platforms. Nothing identifies the product, and its one distinctive idea (work travelling up a reporting line) is never drawn.
- **Function.** No due dates, checklists, comments, activity history, sorting, account deletion or way to leave a workspace. Task lists are unbounded reads.

## Global constraints

Every step inherits these.

- **Identity.** Colours, type, spacing, radii and motion come from Mistara tokens. No raw hex, `fontSize`, `EdgeInsets` literal outside the 4-pt scale, or `Duration` literal in feature code.
- **The signal rule.** Vermilion marks only: overdue, rejected, very urgent, unread, error, destructive. Primary actions are ink.
- **Two languages.** Every user-visible string is in both `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`. Layout uses start/end, never left/right.
- **Accessibility.** Text contrast ≥ 4.5:1, control boundaries ≥ 3:1, touch targets ≥ 48 × 48 dp, every icon-only control has a semantic label, nothing breaks at 200% text, reduced motion is honoured.
- **States.** Every screen that loads data has loading (skeleton), empty, error (with retry) and offline handling.
- **Layering.** `domain` ← `data` ← `ui`. Screens live in `lib/ui/features/<feature>/views/`, view models beside them. `test/architecture_test.dart` enforces it.
- **Schema compatibility.** New Firestore fields are optional. Documents written by the current production build must still parse, and every model parses defensively: one malformed document must not break a list.
- **Production is not touched.** Device testing runs against the Firebase Emulator Suite (`--dart-define=USE_EMULATORS=true`). Deploying rules or indexes to `team-tasks-203` needs the owner's approval each time.
- **Commits.** One commit per step, conventional-commit subject, no co-author or tool attribution lines. Analyzer clean and the touched tests green before each commit.
- **Devices.** Exactly one iOS simulator (iPhone 18 Pro, iOS 27.3) and one Android emulator (Pixel 10 Pro XL, `emulator-5554`). A physical phone is also attached over wireless ADB and is never targeted.

## Review focus

The failure modes most likely to reach a user that no single step's tests would catch. Each is pinned to an owning phase.

1. **A task opened from the Inbox belongs to a workspace other than the selected one.** Members, permissions and reviewer must come from the task's workspace. (Phases 9, 15)
2. **A recipient of a notification has left the workspace.** Approve and reject must still succeed. (Phase 9)
3. **A document from the current production build lacks every new field, or has a malformed one.** Lists still render; the bad document is skipped and logged. (Phase 7)
4. **The device is offline during a write.** The UI neither hangs nor reports success for something that later fails. (Phase 9)
5. **Arabic at 200% text on a 360 dp wide phone.** No overflow, no clipped controls. (Phase 22)

## Target structure

```
lib/
  main.dart
  domain/models/          every model, no Firebase imports
  domain/services/        pure logic: filters, sorting, due wording, validation
  data/converters/        Firestore <-> model
  data/repositories/
  data/providers/
  data/services/
  router/
  l10n/
  ui/core/design_system/
    tokens/               colours, type, space, shape, motion, breakpoints
    theme/                ThemeData built from tokens
    brand/                mark and wordmark
    components/           TT* widgets
  ui/features/<feature>/  view_models/  views/  views/widgets/
```

`lib/screens`, `lib/components`, `lib/models`, `lib/auth` and `lib/ui/core/widgets` are gone by the end of Phase 25.

## Route map

One table every screen phase builds against. Paths, class names and files are fixed; `AppRoutes` holds the constants and builders named in the last column.

| Path | Screen class | File under `lib/ui/features/` | `AppRoutes` | Phase |
|---|---|---|---|---|
| `/` | launch (redirect only) | `shell/views/launch_screen.dart` | `launch` | 11 |
| `/welcome` | `WelcomeScreen()` | `auth/views/welcome_screen.dart` | `welcome` | 12 |
| `/sign-in` | `SignInScreen()` | `auth/views/sign_in_screen.dart` | `signIn` | 12 |
| `/sign-up` | `SignUpScreen()` | `auth/views/sign_up_screen.dart` | `signUp` | 12 |
| `/forgot-password` | `ForgotPasswordScreen()` | `auth/views/forgot_password_screen.dart` | `forgotPassword` | 12 |
| `/verify` | `VerifyEmailScreen()` | `auth/views/verify_email_screen.dart` | `verify` | 12 |
| `/start` | `FirstRunScreen()` | `auth/views/first_run_screen.dart` | `start` | 12 |
| `/today` (shell) | `TodayScreen()` | `today/views/today_screen.dart` | `today` | 13 |
| `/tasks?tab=mine\|assigned\|done` (shell) | `TasksScreen({TasksTab tab})` | `tasks/views/tasks_screen.dart` | `tasks`, `tasksTab(tab)` | 14 |
| `/inbox` (shell) | `InboxScreen()` | `notifications/views/inbox_screen.dart` | `inbox` | 17 |
| `/workspace` (shell) | `WorkspaceHomeScreen()` | `workspace/views/workspace_home_screen.dart` | `workspace` | 18 |
| `/tasks/new` | `TaskFormScreen()` | `tasks/views/task_form_screen.dart` | `taskNew` | 16 |
| `/tasks/:taskId` | `TaskDetailScreen({required String taskId})` | `tasks/views/task_detail_screen.dart` | `taskDetail(id)` | 15 |
| `/tasks/:taskId/edit` | `TaskFormScreen({String? taskId})` | `tasks/views/task_form_screen.dart` | `taskEdit(id)` | 16 |
| `/workspaces/new` | `WorkspaceFormScreen()` | `workspace/views/workspace_form_screen.dart` | `workspaceNew` | 18 |
| `/workspaces/:workspaceId/edit` | `WorkspaceFormScreen({String? workspaceId})` | same | `workspaceEdit(id)` | 18 |
| `/workspaces/:workspaceId/members` | `MembersScreen({required String workspaceId})` | `workspace/views/members_screen.dart` | `workspaceMembers(id)` | 19 |
| `/workspaces/:workspaceId/roles` | `RolesScreen({required String workspaceId})` | `workspace/views/roles_screen.dart` | `workspaceRoles(id)` | 19 |
| `/settings` | `SettingsScreen()` | `settings/views/settings_screen.dart` | `settings` | 20 |
| `/settings/profile` | `ProfileScreen()` | `settings/views/profile_screen.dart` | `settingsProfile` | 20 |
| `/settings/password` | `ChangePasswordScreen()` | `settings/views/change_password_screen.dart` | `settingsPassword` | 20 |
| `/settings/delete-account` | `DeleteAccountScreen()` | `settings/views/delete_account_screen.dart` | `settingsDeleteAccount` | 20 |
| `/_design` (debug builds) | `DesignGalleryScreen()` | `design_gallery/views/design_gallery_screen.dart` | `designGallery` | 6 |

Rules that go with the table:

- The four shell destinations live in a `StatefulShellRoute` on `AdaptiveScaffold`. Everything else is pushed on the root navigator with `context.push`, so Back returns to wherever the user came from. On expanded widths the Tasks screen shows the selected task beside the list itself; the pushed detail page is for compact widths and deep links.
- Screens take IDs, never model objects, and load their own data. No route uses `extra`.
- Old paths (`/home`, `/assigned`, `/history`, `/notifications`, `/workspace-settings`, `/auth`) redirect to their replacements.
- Invitations are answered inline in the Inbox; `/invitations/:id` redirects to `/inbox`.
- Shared pieces with one owner each: `TaskRow` (`tasks/views/widgets/task_row.dart`, Phase 11), `showQuickAddSheet(context)` (`tasks/views/quick_add_sheet.dart`, stub in 11, real in 16), `WorkspaceSwitcherButton` and `showWorkspaceSwitcher(context)` (`workspace/views/widgets/switcher/workspace_switcher.dart`, stub in 11, real in 18).

## New data (schema v2)

All additions are optional and backwards compatible.

**`tasks/{id}` gains**

| Field | Type | Notes |
|---|---|---|
| `dueAt` | timestamp or null | Due moment, stored as a Firestore `Timestamp` |
| `checklist` | list of `{id, title, done}` | At most 50 items, title at most 200 chars |
| `updatedAt` | timestamp | Set on every write |

`workerId` is already present; from v2 it is never cleared on submit, so the worker keeps their history.

**New subcollection `tasks/{taskId}/activity/{id}`**

| Field | Type | Notes |
|---|---|---|
| `id` | string | |
| `taskId`, `workspaceId` | string | |
| `authorId`, `authorName` | string | `authorId` must equal the signed-in uid |
| `type` | `comment` \| `created` \| `submitted` \| `approved` \| `rejected` \| `reassigned` \| `edited` | |
| `body` | string | Comment text or rejection reason, at most 2,000 chars |
| `createdAt` | timestamp | |

Members of the task's workspace can read. Any member can create with their own `authorId`. A comment can be deleted by its author. Nothing can be updated.

## How the work is run

Phases are grouped into waves. Inside a wave, agents work at the same time on files nobody else in that wave owns.

| Wave | Phases | Runs |
|---|---|---|
| 0 | 1 | Lead |
| 1 | 2, 3, 7, 8 | 4 agents in parallel |
| 2 | 4, 5, 6, 9, 10 | 5 agents in parallel (6 starts when 4 and 5 land) |
| 3 | 11 | 1 agent: the shell every screen plugs into |
| 4 | 12–16 | 5 agents in parallel |
| 5 | 17–20 | 4 agents in parallel |
| 6 | 21–24 | by concern, partitioned by directory |
| 7 | 25 | Lead, on devices |

**Shared-checkout rules for agents**

- Edit only the files your phase owns. If another file must change, say so in the report instead of editing it.
- `tool/with_lock.sh codegen dart run build_runner build --delete-conflicting-outputs` for code generation, `tool/with_lock.sh codegen flutter gen-l10n` for strings. Never run either without the lock.
- Commit with `tool/with_lock.sh git git commit -m "<subject>" -- <your paths>` after `git add -- <your paths>`. Never `git add -A`, never amend, never push.
- Run `flutter analyze <your paths>` and `flutter test <your test paths>`, not the whole tree: other agents' files may be mid-edit.
- ARB files are shared. Add all your keys in one step, with your phase's key prefix, at the end of both files.

---

## Phase 1 — Baseline and safety net

*Owner: lead.*

1. Record the baseline (analyzer, tests, line counts) in this file.
2. Write the identity spec, `docs/design/IDENTITY.md`.
3. Add `tool/with_lock.sh` so code generation and commits from parallel agents queue.
4. Allow cleartext to the local emulator in **debug builds only**: `android/app/src/debug/res/xml/network_security_config.xml` (10.0.2.2, localhost) and `NSAllowsLocalNetworking` for iOS debug.
5. Extract the test helpers that are copy-pasted across files into `test/helpers/` (`pump_app.dart`, `fakes.dart`).
6. Build the current app for both devices, sign in with the seeded account and capture "before" screenshots into `docs/screens/before/`.

## Phase 2 — Identity foundations

*Owner: `lib/ui/core/design_system/tokens/**`, `…/theme/**`, `lib/ui/core/theme/**`, `pubspec.yaml` (fonts, icons), `test/ui/design_system/tokens/**`.*

1. `AppColors` theme extension with every token in IDENTITY.md, light and dark, with `lerp`.
2. Contrast test: every pairing in IDENTITY.md's contrast rules is asserted; adjust values that fail and update the spec table.
3. `AppType`: the seven roles, per-script metrics (Arabic +1 pt, line height 1.6), tabular-figure helper.
4. `AppSpace`, `AppShape`, `AppMotion` (durations, curves, reduced-motion helper), `AppBreakpoints` (window classes, margins, content caps), `AppIconSizes`.
5. Expose the app's icon vocabulary through one `AppIcons` class so the family can be swapped in one file. It is backed by Material outlined icons: `phosphor_flutter` does not compile on Flutter 3.50, where `IconData` is final.
6. `AppTheme` rebuilt from tokens: explicit `ColorScheme` (no `fromSeed`), every component theme (app bar, inputs, buttons, chips, sheets, dialogs, navigation, switch, checkbox, divider, snackbar, tooltip, text selection, scrollbar), system-bar overlay styles.
7. Remove the 1.35 text-scale clamp; allow up to 2.0.
8. Keep the old token names (`AppSpacing`, `AppRadii`, `AppSemanticColors`) as thin aliases over the new ones so legacy screens keep compiling until they are replaced.
9. Remove the Poppins assets and their `pubspec.yaml` entries; Latin uses Inter once bundled, Alexandria until then.

## Phase 3 — Brand and native surfaces

*Owner: `lib/ui/core/design_system/brand/**`, `tool/brand/**`, `android/**`, `ios/**`, `web/icons/**`, `web/favicon.png`, `web/manifest.json`, `web/index.html`.*

1. Brand mark as a `CustomPainter`: an ink dial with its first quarter filled and one plain vermilion hand pointing to twelve, plus a wordmark lockup.
2. `tool/brand/render_icons_test.dart`: renders the mark to PNG at every required size from one source, so icons are reproducible.
3. Android: adaptive icon (foreground, background, monochrome), legacy mipmaps, Android 12+ splash (`values-v31`, `values-night-v31`), pre-12 launch background in both themes.
4. iOS: complete AppIcon set including dark and tinted variants, launch screen with a named colour that follows light and dark.
5. App name `TeamTasks` on both platforms; `CFBundleLocalizations` (en, ar); Android `localeConfig`.
6. Android: remove the portrait lock and `resizeableActivity="false"`; enable predictive back.
7. Web: favicon, maskable icons, manifest and boot colours from the tokens.

## Phase 4 — Components I: actions and inputs

*Owner: `lib/ui/core/design_system/components/{tt_button,tt_icon_button,tt_text_field,tt_select,tt_checkbox,tt_switch,tt_radio,tt_segmented,tt_chip,tt_date_field}.dart` and their tests.*

1. `TTButton`: primary (ink), secondary (line), ghost, destructive; sizes sm 36 / md 44 / lg 52 with a 48 dp hit area; loading keeps its width; pressed state never shifts layout.
2. `TTIconButton`: semantic label required; tooltip on long-press and hover.
3. `TTTextField`: label above the field, helper, inline error with icon and text, counter, prefix and suffix slots, 1 dp line that becomes a 2 dp ink line on focus, password reveal.
4. `TTCheckbox`, `TTSwitch`, `TTRadio`, `TTSegmented` (2–4 options).
5. `TTChip` (filter chip that fills with ink when selected) and a horizontally scrolling `TTChipRow` with fade edges.
6. `TTSelect<T>`: sheet on compact widths, menu on wider ones, searchable past seven options.
7. `TTDateField`: opens the platform date picker themed to the tokens, with "Today", "Tomorrow", "Next week" and "No date" shortcuts.
8. Widget tests for every component: states, semantics, 48 dp targets, RTL, 200% text.

## Phase 5 — Components II: data display

*Owner: `…/components/{status_glyph,review_chain,priority_mark,tt_avatar,avatar_stack,workspace_plate,due_chip,tt_counter,tt_progress,tt_tag}.dart` and their tests.*

1. `StatusGlyph`: the dial, drawn with a `CustomPainter`, animating its sweep between statuses; never mirrors.
2. `ReviewChain`: the task's stops on one hairline, current stop filled, responsible person named.
3. `PriorityMark`: one to four ticks, constant width, signal only for very urgent, with a text label variant.
4. `TTAvatar` and `AvatarStack` (initials with a contrast-safe foreground, "+N" overflow); `WorkspacePlate`.
5. `DueChip`: relative wording from the domain service ("Today", "Tomorrow", "Mon 12", "3 d overdue"), signal when overdue, caution when due today.
6. `TTCounter` (tabular, caps at 99+, announces its count), `TTProgress` (thin bar and 16 dp ring), `TTTag`.
7. Widget tests, including colour-independence: every status and priority is distinguishable in greyscale.

## Phase 6 — Components III: structure and feedback

*Owner: `…/components/{tt_list_row,tt_section_header,tt_top_bar,tt_tabs,adaptive_scaffold,tt_sheet,tt_dialog,tt_snackbar,tt_banner,tt_empty_state,tt_error_state,tt_skeleton,tt_menu}.dart`, `lib/ui/features/design_gallery/**` and their tests.*

1. `TTListRow`: leading, title, subtitle, meta and trailing slots; 56 and 72 dp; pressed, selected and focused states; hairline separator.
2. `TTSectionHeader`: title, count in tabular figures at the end edge, optional collapse with `expanded` semantics.
3. `TTTopBar`: large flush-start title that collapses on scroll for primary screens, small bar for detail screens.
4. `TTTabs` with an ink underline; `TTMenu` for overflow actions.
5. `AdaptiveScaffold`: bottom bar on compact, rail on medium, sidebar with the workspace switcher on expanded and wider.
6. `TTSheet` (drag handle, keyboard-safe insets) and `TTDialog` / `TTConfirm` (sheet on compact, dialog on wider; destructive variant; optional type-the-name confirmation).
7. `TTSnackbar`: one bottom snackbar with an optional action and Undo, queued, announced to screen readers. Replaces the custom top toast.
8. `TTBanner` (info, caution, signal, offline), `TTEmptyState`, `TTErrorState` (message plus retry), `TTSkeleton` shaped like real rows.
9. Design gallery at `/_design` (debug builds only): every token and component in both themes and both directions.

## Phase 7 — Domain models and schema v2

*Owner: `lib/domain/models/**`, `lib/models/**` (reduced to re-exports), `lib/data/converters/**`, `test/domain/models/**`, `test/data/converters/**`.*

1. Move every model into `lib/domain/models/` with no Firebase imports; leave `lib/models/*.dart` as one-line re-exports until Phase 25.
2. `Task` as a `freezed` class with value equality, adding `dueAt`, `checklist`, `updatedAt`; `ChecklistItem`; `TaskActivity` and `TaskActivityType`.
3. Converters parse defensively: wrong types and missing fields fall back to safe defaults; a document that cannot be made valid is skipped and reported through one `onMalformed` hook.
4. Dates: read ISO strings (legacy) and `Timestamp`s; always write `Timestamp`s in UTC.
5. `TaskDraft` no longer rewrites status, assignee or worker on edit: editing changes only the fields the form owns.
6. Tests: a production-shaped v1 document, a v2 document, and a malformed one for each model.

## Phase 8 — Security rules and indexes

*Owner: `firestore.rules`, `firestore.indexes.json`, `test/rules/**`, `docs/firebase/**`.*

1. Role edits: `roles_add` may only add a role, `roles_edit` may only change existing ones, `roles_delete` may only remove; none may grant a permission the caller does not hold, and none may change the caller's own role's permissions.
2. Member edits: `people_edit` cannot change the caller's own role or assign a role with permissions the caller lacks; `people_add` cannot invite into such a role.
3. Protect the last member holding every permission from demotion or removal.
4. Review integrity: an assignee can move a task to `completed` only when the workspace scheme gives their role no manager; a user can never approve a task they submitted.
5. Allow `dueAt`, `checklist`, `updatedAt` on tasks with type and size checks; validate `meta` keys; require `workerId` to be a member.
6. Notifications: allow creating one for a recipient who was a member when the task was created (so a departed member no longer fails the whole batch), restrict `type` to the known set, and stop `workspace_delete` holders listing other people's notifications.
7. `tasks/{taskId}/activity` rules as specified above.
8. Composite indexes for the bounded task queries of Phase 9.
9. Rules tests for every item above, run on the emulator; update `docs/firebase/LIVE_RULES_SNAPSHOT.md` with what a deploy will change for users.

## Phase 9 — Data-layer correctness and repositories v2

*Owner: `lib/data/repositories/**`, `lib/data/providers/**`, `lib/data/services/**`, `lib/main.dart`, `lib/auth/**`, `test/data/**`. Starts after Phase 7.*

1. **Verified-user lockout:** force `getIdToken(true)` after verification succeeds and before any workspace read.
2. **Wrong workspace:** task reads and every task action resolve members, permissions and reviewer from `task.workspaceId`, through a `workspaceContextProvider(workspaceId)` family.
3. **Departed members:** approve and reject no longer fail when a notification recipient has left; notifications go in a separate best-effort write.
4. **Lost history:** submit keeps `workerId`; history queries include `workerId`; the worker is notified on approval.
5. **Late write failures:** every write passes an `onLateError` that surfaces a snackbar with Retry; nothing reports success before the local commit.
6. **Offline hangs:** workspace, role, member, profile and invite writes go through the same local-commit helper with a bounded wait.
7. **Approval undo:** the 5 s deferred approval becomes an immediate write with a real Undo that reverts it; reject cancels any pending approval.
8. **Bounded queries:** open tasks ordered by `dueAt`/`createdAt`, completed tasks paged 30 at a time; no more client-side filtering of completed tasks out of an unbounded stream.
9. `TaskRepository` v2: `setDueDate`, `setChecklist`, `toggleChecklistItem`; edits set `updatedAt`.
10. `ActivityRepository`: stream a task's activity, add a comment, delete own comment; status changes write their activity entry in the same batch.
11. Membership: `leaveWorkspace`, `revokeInvitation`, a stream of sent invitations.
12. Account: `changePassword` and `deleteAccount` with re-authentication.
13. A global error boundary in `main.dart` (`FlutterError.onError`, `PlatformDispatcher.onError`) and a visible failure screen if Firebase cannot initialise.
14. Sign-out cancels live streams before clearing caches, and clears Firestore's disk cache.
15. Tests with `fake_cloud_firestore` for every item above.

## Phase 10 — Domain logic

*Owner: `lib/domain/services/{task_query,task_grouping,due_date,task_permissions,search}.dart`, `test/domain/services/**`. Pure Dart, no Flutter imports.*

1. `TaskQuery`: status set, priority set, assignee, due window, text; `apply(List<Task>)`.
2. `TaskSort`: due date, priority, newest, title; stable, with nulls last.
3. `groupForToday(tasks, now, uid)`: overdue, due today, waiting on your review, rejected and returned to you, upcoming (next 7 days).
4. `DueDescriptor.of(dueAt, now)`: a typed result (overdue by n days, today, tomorrow, weekday, date) that the UI localises.
5. `TaskPermissions.forTask(task, member, workspace)`: can edit, submit, review, reassign, delete; replaces the eligibility logic duplicated in two view models.
6. Arabic-aware search folding (alef and ya variants, tashkeel, ta marbuta) so search matches what people type.
7. Unit tests with a fixed clock for every function, including midnight and week boundaries.

## Phase 11 — App shell, navigation and router

*Owner: `lib/router/**`, `lib/ui/features/shell/**`, `lib/main.dart` (app widget only), stub files for every screen in Phases 12–20, `test/router/**`.*

1. New information architecture: **Today, Tasks, Inbox, Workspace**. Settings sits behind the avatar in the top bar. The drawer is removed.
2. `StatefulShellRoute` on `AdaptiveScaffold`, so each destination keeps its scroll position. Detail pages are pushed over the shell (see "Route map").
3. Route table with typed paths; every legacy `extra`-based route is deleted.
4. Redirect keeps the original deep link through sign-in and verification.
5. The Workspace destination is visible to every member; what it shows depends on permissions.
6. Loading or failed workspaces are distinct from "you have no workspace".
7. Unread count on the Inbox destination; offline banner in the shell.
8. Stub screens at their final paths and class names so Phases 12–20 can run in parallel.
9. Router tests: redirects, deep-link preservation, shell state.

## Phase 12 — Sign-in and onboarding

*Owner: `lib/ui/features/auth/**`, `lib/screens/auth/**` (deleted), `test/ui/features/auth/**`.*

1. Welcome: the mark, one sentence, two actions, the language switch. No illustration.
2. Sign in and create account as two clear screens sharing one layout, with inline validation, password reveal, autofill hints and a visible error summary.
3. Forgot password with a resend countdown.
4. Verify email: checks automatically, refreshes the token on success, resend with countdown, "use another account".
5. First run with no workspace: join a pending invitation or create a workspace.
6. Widget tests for validation, error mapping and the verify flow.

## Phase 13 — Today

*Owner: `lib/ui/features/today/**`, `test/ui/features/today/**`.*

1. View model over `groupForToday` for the selected workspace.
2. Header: the date, then index numerals for overdue, due today and waiting on review.
3. Sections as `TTListRow`s with `StatusGlyph`, `PriorityMark` and `DueChip`.
4. "All clear" empty state; skeleton, error and offline states.
5. Quick add from the primary action.
6. Widget tests with a fixed clock.

## Phase 14 — Tasks

*Owner: `lib/ui/features/tasks/views/tasks_screen.dart` and `views/widgets/list/**`, `lib/ui/features/tasks/view_models/tasks_list_*`, `lib/ui/features/home/**` (deleted), `lib/screens/home/{my_tasks,assigned,history}*` and `components/task_view.dart` (deleted), tests.*

1. Three tabs: Mine, Assigned by me, Done.
2. Search with Arabic folding; filter sheet (status, priority, assignee, due); sort menu; an active-filter row with "Clear".
3. Lazy sliver list with sticky section headers; the Done tab pages.
4. Task row: dial glyph, full title on up to two lines, tick mark, due chip, assignee avatar.
5. Swipe to submit or open, each with a menu alternative.
6. List and detail side by side on expanded widths.
7. Empty states per tab and per filter; skeleton; error with retry.
8. Widget tests.

## Phase 15 — Task detail

*Owner: `lib/ui/features/tasks/views/task_detail_screen.dart` and `views/widgets/detail/**`, `…/view_models/task_detail_*`, `…/view_models/task_activity_*`, `lib/screens/tasks/task_detail_screen.dart` (deleted), tests.*

1. Document layout: full title, the review chain, then a property grid (assignee, reviewer, due, priority, created).
2. Description, then checklist with progress, add, reorder and inline edit.
3. Activity: status events and comments in one timeline, with a composer.
4. One primary action for the current user and status (Submit, Approve, Reject with reason), pinned to the bottom on compact widths.
5. Rejection reason shown only while the task is rejected.
6. A task deleted while open shows a "this task was deleted" state.
7. Everything resolves from the task's own workspace.
8. Widget tests for each role and status.

## Phase 16 — Create and edit

*Owner: `lib/ui/features/tasks/views/{task_form_screen,quick_add_sheet}.dart`, `views/widgets/form/**`, `…/view_models/{add_task,task_form}_*`, `lib/screens/tasks/add_task_screen.dart` (deleted), tests.*

1. Quick-add sheet: title plus chips for assignee, due date and priority; "More" opens the full form.
2. Full form: title, description, assignee, due date, priority, checklist.
3. Edit keeps the form's state across live updates (the provider is keyed by task id, not instance) and never changes status.
4. Inline validation and an unsaved-changes guard.
5. Widget tests, including the reset regression.

## Phase 17 — Inbox

*Owner: `lib/ui/features/notifications/**`, `lib/screens/home/notification*` (deleted), tests.*

1. Invitations pinned on top with Accept and Decline, each with its own busy state.
2. Notifications grouped into Today and Earlier; unread marked by the signal dot with a semantic label.
3. Opening a task notification goes to the task in its own workspace.
4. Mark all read; swipe or menu to mark one read.
5. A partial failure never renders as "empty"; a broken invitation is shown as such.
6. Widget tests.

## Phase 18 — Workspace

*Owner: `lib/ui/features/workspace/views/{workspace_home,workspace_form}_screen.dart`, `views/widgets/{switcher,color_picker}/**`, their view models, `lib/screens/workspace/{add,edit}_workspace*`, `lib/screens/home/workspace_settings.dart`, `lib/components/workspace_swapper.dart` (deleted), tests.*

1. Workspace home: plate, name, description, member stack, open and done counts, then rows to Members, Roles, Edit — each shown only with the matching permission.
2. Switcher: searchable sheet on compact, popover on wider, selected state announced.
3. Create and edit share one form with inline validation; colour swatches have distinct labels.
4. Leave workspace; delete workspace with type-the-name confirmation.
5. Widget tests.

## Phase 19 — People and roles

*Owner: `lib/ui/features/workspace/views/{members,roles}_screen.dart`, `views/widgets/{members,roles}/**`, their view models, `lib/screens/workspace/{workspace_users,edit_workspace_scheme}_screen.dart` (deleted), tests.*

1. Members: rows with avatar, name, role; search and role filter; change role and remove from a menu, with the last-admin guard applied even while permissions load.
2. Invite from a sheet with inline validation; pending invitations listed with Revoke.
3. Roles: one page per role on compact, a roles × permissions matrix on expanded; each permission described in plain words; the reporting line drawn as a chain.
4. Unsaved role edits survive pull-to-refresh; deleting a role asks first.
5. The three `messages_*` permissions are hidden until a feature uses them.
6. Widget tests.

## Phase 20 — Settings and account

*Owner: `lib/ui/features/settings/**`, `lib/screens/settings/**` (deleted), tests.*

1. Grouped rows: Account, Appearance, Language, Data, About.
2. Profile: name, avatar, birth date with inline validation.
3. Change password; delete account behind re-authentication and a typed confirmation.
4. Theme (system, light, dark) and language applied without a restart.
5. Version read from the package, not hard-coded.
6. Widget tests.

## Phase 21 — Motion and haptics

1. Shared-axis transition between a list and its detail; fade-through between shell destinations.
2. The dial glyph sweeps on status change with a selection haptic.
3. Checklist completion: strike and fade, progress animating.
4. List inserts and removals animate only for changes that came from someone else.
5. Haptic tokens (selection, success, warning, error) respecting system settings.
6. Reduced-motion test helper; every animation above verified to collapse to a fade.

## Phase 22 — Accessibility, RTL and adaptive layout

1. Semantics pass: labels, roles, selected and expanded states, live regions for banners and snackbars.
2. RTL pass on every screen; numbers and emails isolated as LTR.
3. 200% text on a 360 dp phone, in both languages, on every screen.
4. Window classes: 360, 600, 840 and 1200 dp, plus landscape phone.
5. Keyboard: focus order, visible focus ring, Escape closes overlays.
6. `meetsGuideline` tests (tap target, labelled tap target, text contrast) for every screen.

## Phase 23 — Performance and Firestore cost

1. Listener audit: one listener per query, shared through providers, released when unused.
2. `select` and split providers where a screen rebuilds on unrelated changes.
3. Lists use slivers with keys and `const` rows; no layout work in `build`.
4. Stop re-emitting on metadata-only snapshots.
5. Font and asset size check; release build size for both platforms recorded here.
6. Frame-time check on both devices for list scroll and screen transitions.

## Phase 24 — Test hardening

1. Golden tests for the component library: light and dark, LTR and RTL.
2. Golden tests for each screen's main states.
3. `integration_test/` on the emulator suite: sign in, create a task with a due date, submit, approve, comment.
4. Coverage gate raised from 50% to 70%.
5. Architecture test extended to forbid the legacy directories and raw colours in feature code.

## Phase 25 — Device verification and release hygiene

*Owner: lead.*

1. Delete `lib/screens`, `lib/components`, `lib/models`, `lib/auth`, `lib/ui/core/widgets` and the token aliases.
2. Full analyzer and test run; regenerate code and strings; format.
3. iOS simulator walkthrough of every flow, light and dark, English and Arabic, with screenshots into `docs/screens/after/`.
4. Android emulator walkthrough of the same flows.
5. Fix everything the walkthroughs find, and re-verify.
6. Rewrite `DESIGN.md`, `PRODUCT.md` and `README.md` to match the code.
7. Final review of the whole branch, then a draft pull request with before and after screenshots.

## Needs the owner

These are not done without an explicit yes.

- **Bundling Inter.** One font file (SIL Open Font License) downloaded from the Google Fonts repository. Until then Latin text uses Alexandria.
- **Deploying rules and indexes to `team-tasks-203`.** The new features and the security fixes only reach real users after a deploy. Older installed builds are affected; the snapshot doc lists how.
- **Renaming the app id** from `com.example.teamtasks`. It requires new Firebase app registrations and is out of scope here.

## Out of scope

Push notifications (needs APNs keys and Cloud Functions), file attachments (needs Cloud Storage and its rules), social sign-in, home-screen widgets, labels and recurring tasks.
