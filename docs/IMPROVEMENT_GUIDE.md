# TeamTasks — 500-Step Improvement Guide

## Context

You asked for a review of the whole TeamTasks app and a detailed guide to improving it. The guide aims for both **production readiness** (app stores) and **portfolio quality**, in a balanced order where each phase sets up the next.

It has two parts:
- **Part I (steps 1–250)** fixes and hardens the app as it is today.
- **Part II (steps 251–500)** adds what you asked for next: a **new minimalist identity** built to the ui-ux-pro-max standard, plus **new features** in all four areas you picked: core task features, views and insight, collaboration and reach, and platform extras with an AI assistant.

Five parallel reviews fed into it:
- Flutter architecture and Riverpod
- Security and Firebase
- Performance and Firestore cost
- An Impeccable native design and accessibility audit, scored **11/20 "Acceptable"**
- Testing, tooling and release

Baseline measured during the review:
- 93 of 93 tests pass.
- Line coverage is 52.4%.
- `flutter analyze` is clean.
- 73 files are not formatted.
- English and Arabic strings are at full parity (425 keys each).

The biggest risks found:
1. There are **no Firestore security rules in the repo**. Permissions are checked only in the UI, so any signed-in user could promote themselves to admin, delete workspaces, or read other users' email and date of birth.
2. Release builds are **signed with the debug key** and use the app id `com.example.teamtasks`.
3. Two **data-loss UX bugs**:
   - Dismissing the role picker strips the member's role.
   - Offline saves can spin forever.
4. The **architecture migration is only about 35% done**:
   - 4,900 lines still sit in `lib/screens`.
   - The dependency direction is inverted: new layers import the legacy ones.
5. **Unbounded Firestore queries**, a non-lazy task list, and every card watches the full member list.

**What happens on approval:** save this guide as `docs/IMPROVEMENT_GUIDE.md`, then carry out **Phase 0**, committing *and pushing* after each step (see "Execution now: Phase 0" below). No app code changes beyond what Phase 0 calls for.

### Execution now: Phase 0, with a commit and push after every step

Work happens on the branch `improve/phase-0-baseline`, created from `main` and pushed to `origin` (github.com/AbdallahKamash/teamtasks). Nothing is pushed to `main`. Each step below becomes its own commit, with a Conventional Commit message and the Co-Authored-By trailer, followed by `git push`. A step that changes no files gets no empty commit; the report will say so.

| Order | Guide step | What I'll do | Commit |
|---|---|---|---|
| a | 2 | `git switch -c improve/phase-0-baseline`, then `git push -u origin improve/phase-0-baseline` | (branch only) |
| b | 1 | Review the diff in `auth_screen.dart` (+178/−102) and `forgot_password_screen.dart`, confirm analyze and tests pass, then commit them as they are | `style(auth): …` (wording taken from the diff) |
| c | (guide) | Add `docs/IMPROVEMENT_GUIDE.md` (this file) | `docs: add 500-step improvement guide` |
| d | 3 | `flutter pub get` and `flutter analyze` (expect 0 issues). Commit only if `pubspec.lock` changes | `chore(deps): …` or none |
| e | 4 | Create `docs/BASELINE.md` with tests, coverage, analyzer, unformatted-file count and Impeccable score (11/20) | `docs: record quality baseline` |
| f | 5 | `flutter build apk --release --analyze-size` and `flutter build web --release` (in the background). Add the sizes to `BASELINE.md`; if a build can't run on this machine, record why | `docs: record build size baseline` |
| g | 6 | **Needs you:** Firebase console usage. I'll add a "Firestore reads per session" table with a script for you to follow and fill in | `docs: add read-cost baseline template` |
| h | 7 | Capture the signed-out screens (launch, sign-in, sign-up, forgot password) from a local web build in the browser pane: light and dark, English and Arabic, phone and desktop widths, into `docs/screens/before/`. **Signed-in screens need you:** I won't sign in to the production Firebase project | `docs: capture before screenshots` |
| i | 8 | If the `firebase` CLI is logged in and can read the deployed ruleset, save it as `firestore.rules`. Otherwise you'll need to copy it from the console; I'll leave a placeholder that explains this. **This file is not deployed** | `chore(firebase): snapshot live Firestore rules` |
| j | 9 | Add `build/`, `.kotlin/` and `**/build/` to `android/.gitignore` | `chore(git): ignore Android build outputs` |
| k | 10 | Scan `.agents/` (and `skills-lock.json` if present) for secrets, then commit them. The guide relies on `.agents/skills/ui-ux-pro-max` | `chore: track project agent skills` |
| l | 11 | Add `.vscode/launch.json` (Chrome, macOS and device configs) and keep `teamtasks.code-workspace` | `chore(ide): add VS Code launch configs` |
| m | 12 | Remove `lib/firebase_options.dart` from `.gitignore` and commit the file. It holds Firebase client keys only, which are public by design and match the `google-services.json` already committed. Confirm a clean build | `build: commit firebase_options for reproducible builds` |

When Phase 0 is done, I'll report each commit with its SHA, the baseline numbers, and the three steps that need you (6, 7 signed-in screens, and 8 if the CLI can't read the rules). Then I'll ask whether to open a PR for the branch.

**How to use it:**
- Work phase by phase, in order.
- Each phase is one branch and one PR. Commit after every step or two, using Conventional Commits.
- `path:line` references point to code as it is today. Re-check them after earlier phases move files.
- **Skills to use:**
  - `superpowers:test-driven-development` for behavior changes
  - `ecc:flutter-review` after each phase
  - `flutter-apply-architecture-best-practices` for Phase 5
  - `/impeccable <command>` for Phase 8
  - `flutter-add-widget-test` and `flutter-add-integration-test` for Phase 9
  - `superpowers:verification-before-completion` before closing each phase

---

## Phase 0: Baseline and safety net (steps 1–12)

1. **Clean the working tree.** Commit or stash the uncommitted edits in `lib/screens/auth/auth_screen.dart` and `forgot_password_screen.dart` before any restructuring.
   - *Done when:* `git status` shows no modified tracked files.
2. **Create the branch** `improve/phase-0-baseline`. Each later phase gets its own `improve/phase-N-*` branch.
3. **Run `flutter pub get`.** The checkout has no `.dart_tool/`, so the analyzer reports about 10k false errors. Confirm `flutter analyze` then reports 0 issues.
4. **Record the baseline** in `docs/BASELINE.md`:
   - test count and pass rate
   - coverage %
   - analyzer issues
   - unformatted-file count
   - Impeccable score (11/20)
5. **Record size baselines.** Run `flutter build apk --release --analyze-size` and `flutter build web --release`, and note the APK size and the `build/web` size. This is what step 180 (fonts) is measured against.
6. **Record the Firestore read baseline.** In the Firebase console's usage tab, run a scripted session (cold start, switch workspace twice, open 3 tasks) and note the read count. Steps 156–168 are measured against it.
7. **Capture "before" screenshots** of every screen in light and dark, English and Arabic, at phone and ≥900dp widths. Store them in `docs/screens/before/`.
8. **Snapshot the live Firestore rules.** Copy what is deployed now from the Firebase console into `firestore.rules`, so you know the starting point before replacing it.
9. **Fix ignored build folders.** Add `build/`, `.kotlin/` and `**/build/` to `android/.gitignore`. `android/build/` currently shows as untracked.
10. **Decide on agent tooling files.** Either commit `.agents/` and `skills-lock.json` deliberately (after checking they hold no secrets) or ignore them.
11. **Pick one editor setup.** Replace `teamtasks.code-workspace` with a committed `.vscode/launch.json` (one entry per flavor later), or keep the workspace file and say so in the README.
12. **Make fresh clones compile.** `lib/firebase_options.dart` is gitignored but `main.dart:20` imports it. Either commit it (Firebase client keys are not secrets), or have CI generate it with `flutterfire configure`.
    - *Done when:* a fresh clone builds.

## Phase 1: Tooling, lints, dependencies and CI (steps 13–32)

13. **Pin `material_ui` to the latest release.** Change `material_ui: any` to `material_ui: ^1.13.0` in `pubspec.yaml` (the lockfile currently resolves 1.11.1). Run `flutter pub upgrade material_ui`, then `flutter analyze` and the full test suite. 55 files import it, so check the 1.12 and 1.13 changelogs for breaking changes.
14. **Remove `hooks_riverpod` and `flutter_hooks`.** Nothing imports them.
15. **Remove `cupertino_icons`.** There are no `CupertinoIcons.` uses. Keep `cupertino_ui`: `app_dialog.dart`, `app_pages.dart` and `app_theme.dart` use it.
16. **Keep `json_annotation`.** `json_serializable` needs it. Add a comment saying so, so nobody "cleans it up".
17. **Clean up `pubspec.yaml`.** Remove the template comments and group dependencies by purpose: Firebase, state, routing, UI, i18n.
18. **Apply in-range upgrades.** Run `flutter pub outdated` and apply the 11 upgrades that stay within the current major versions. Run tests after each group.
19. **Turn on strict analysis.** In `analysis_options.yaml`, set `language: {strict-casts: true, strict-inference: true, strict-raw-types: true}`. Then fix the 5 issues this raises:
    - `local_cache_service.dart:75,106`
    - missing `showAppDialog<T>` type arguments at `task_detail_screen.dart:445,502` and `workspace_color_picker.dart:41`
20. **Exclude generated code from analysis:** `**/*.g.dart`, `**/*.freezed.dart`, `lib/firebase_options.dart`.
21. **Lint batch 1 (async safety).** Enable `unawaited_futures`, `discarded_futures`, `cancel_subscriptions` and `close_sinks`, then fix about 79 sites. Wrap intentional fire-and-forget calls in `unawaited(...)`.
22. **Lint batch 2.** Enable `avoid_catches_without_on_clauses` as a *warning* only. Its 50 hits get fixed in steps 127–128.
23. **Lint batch 3 (style).** Enable:
    - `directives_ordering`, `prefer_single_quotes`, `avoid_redundant_argument_values`
    - `prefer_const_constructors`, `prefer_final_locals`, `always_use_package_imports`
    - `use_build_context_synchronously`, `use_super_parameters`

    Then run `dart fix --apply`.
24. **Add Riverpod linting.** Add `riverpod_lint` and `custom_lint` as dev dependencies and enable them through `analyzer: plugins`.
25. **Format everything once.** Run `dart format .` in a single commit and add that commit's SHA to `.git-blame-ignore-revs`.
26. **Enforce layer boundaries.** Add `test/architecture_test.dart`. It scans imports and fails if:
    - `lib/domain/**` imports `flutter`, `cloud_firestore`, `firebase_auth`, `lib/ui` or `lib/data`
    - `lib/data/**` imports `lib/ui`
27. **Check generated files are current.** Add `tool/check_generated.sh`: `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code`.
28. **Add CI.** Create `.github/workflows/ci.yml` running:
    - `pub get`
    - `dart format --set-exit-if-changed .`
    - `flutter analyze --fatal-infos`
    - `flutter test --coverage`
    - `tool/check_generated.sh`
29. **Add build jobs to CI:** `flutter build web --release` and `flutter build apk --debug`, so platform breakage shows up on the PR.
30. **Add a coverage gate.** Filter generated files out of `lcov.info` and fail CI below 50%. The gate is raised in step 234.
31. **Add Dependabot** (`.github/dependabot.yml`) for `pub`, `gradle` and `github-actions`, weekly.
32. **Add `.github/pull_request_template.md` and `CODEOWNERS`.** The template's checklist covers tests, screenshots for UI changes, both locales, and dark mode.

## Phase 2: User-facing bugs, fixed now (steps 33–48)

Each fix starts with a failing test (`superpowers:test-driven-development`).

33. **Fix the role-picker dismissal bug (P0).** Dismissing the dialog (barrier, Back or Esc) returns `null`, and `null` also means "no role", so the member's role is silently removed.
    - Replace the `String?` result with a sealed `RolePick { cancel, none, role(id) }` and treat `null` as `cancel`.
    - Code: `workspace_users_screen.dart:116-131, 762-800` and `workspace_users_view_model.dart:249`.
34. **Add a widget test for step 33.** Tap the barrier and assert `updateMemberRole` is never called.
35. **Fix dead notification taps offline (P0).** Navigate first, then fire `markAsRead` with `unawaited`. It currently awaits a server write before navigating (`notifications_screen.dart:226-233`).
36. **Stop offline saves from hanging (P0).** Task create and update (`task_repository.dart:128,148`) must not await server acknowledgement. Commit the write locally, return, and show "Saved, will sync when online". Update the view models to match.
37. **Test offline saves.** Against the emulator, call `FirebaseFirestore.instance.disableNetwork()` and check that Save, Approve and Submit all return within 1 s.
38. **Block unassigned tasks.** When the member list fails to load, `add_task_screen.dart:202-203` shows nothing (`SizedBox.shrink()`), so the task saves with no assignee (`add_task_view_model.dart:122`). Show an inline error with Retry and disable Submit.
39. **Require a rejection reason.** Change the label to "Reason for rejection (required)" and validate it inline. Code: `task_detail_screen.dart:290-340` and `task_detail_view_model.dart:153-160`. Otherwise the assignee never sees why their task was rejected.
40. **Make the submit label match what happens.** At `task_detail_screen.dart:260-262`, show "Complete task" when there is no reviewer and "Send to {reviewer} for review" otherwise. Add the new ARB keys in both languages.
41. **Relabel the verify-email Back button.** It actually signs the user out (`verify_email_screen.dart:93-96`), so call it "Sign out / use another email".
42. **Confirm before declining an invitation.** Code: `notifications_screen.dart:430-436` and `notification_detail_screen.dart:136-139`.
43. **Make Approve undoable.** Show an Undo SnackBar for about 5 s before the approval is committed, or offer a revert transition.
44. **Stop forcing toasts to RTL.** Remove the `Directionality(textDirection: rtl)` wrapper at `app_toast.dart:155-156`. English toasts currently render mirrored.
45. **Stop trimming passwords.** Code: `validation_service.dart:51-52` and `auth_view_model.dart:98`. A password with a leading or trailing space currently can't be used.
46. **Use the right autofill hint for sign-up.** Change it to `AutofillHints.newPassword` at `auth_screen.dart:114,189`.
47. **Stop turning bad dates into "now".** `TaskModel._parseDateTime` (`task_model.dart:38-46`) returns `DateTime.now()` for corrupt data, which silently reorders lists. Return `null` instead and handle it where it is called.
48. **Show the newest notifications.** Add `.orderBy('createdAt', descending: true)` *before* `.limit()` in `notification_repository.dart:18-36`. Today the 100 returned are arbitrary, so the newest can be missing. Remove the client-side sort.

## Phase 3: Security rules, emulator and server-side trust (steps 49–78)

49. **Configure Firestore and the emulators.** Add a `firestore` block (`rules`, `indexes`) and an `emulators` block (`auth`, `firestore`, `functions`, `ui`) to `firebase.json`.
50. **Create `firestore.indexes.json`.** It starts empty and gets filled in step 157.
51. **Add `tool/emulators.sh`.** It starts the emulators with `--import ./emulator-seed --export-on-exit`. Commit a small seed: 2 users, 1 workspace, 5 tasks.
52. **Add a Firebase bootstrap service.** Create `lib/data/services/firebase_bootstrap.dart`. When `--dart-define=USE_EMULATORS=true` is set, it calls `useFirestoreEmulator` and `useAuthEmulator`.
53. **Set up rules testing.** Create `test/rules/` as a small Node package using `@firebase/rules-unit-testing` and `vitest`.
54. **Write the rule helpers:**
    - `signedIn()` (requires `email_verified`)
    - `isMember(w)`
    - `can(w, perm)`, which reads `rolePermissions[member.roleId][perm]`
    - `unchanged(keys)`
55. **`users/{uid}`:** only the owner can read it, and nobody can list users. Creation accepts only whitelisted keys, and `email` must equal `request.auth.token.email.lower()`.
56. **Add `user_directory/{uid}`.** It holds only `{displayName, pfp}` and is readable by co-members. Avatars and names come from here instead of from the private user doc.
57. **Replace email lookup by query.** `getUserByEmail` (`workspace_repository.dart:219-240`) needs list access on `users`. Replace it with a callable function, `lookupUserByEmail`, that returns only `{uid, displayName}` to callers who hold `people_add`.
58. **Move date of birth out of the shared user doc.** Put it in `users/{uid}/private/profile`, owner-only, or drop it if nothing uses it.
59. **`workspaces/{w}`:**
    - Only members can read it.
    - Updates are split: `workspace_edit` covers name, description, color and logo; `roles_edit` covers `roles`, `rolePermissions` and `scheme`. Use `affectedKeys().hasOnly(...)`.
    - `ownerId` and `createdAt` can never change.
    - Clients can't delete it.
60. **`workspaces/{w}/members/{uid}`:**
    - Create is allowed only for the owner bootstrapping the workspace, or for someone accepting a matching invite.
    - Changing `roleId` requires `people_edit`.
    - Delete is allowed for the member themselves or anyone with `people_delete`.
61. **`tasks/{t}`:**
    - Create needs `tasks_add`, `creatorId == uid`, whitelisted keys, a title of at most 200 characters and a description of at most 5,000.
    - Updates go through a `validTransition(before, after, uid)` status matrix: only the assignee may submit, and only the reviewer may approve or reject.
    - Delete needs `tasks_delete`.
62. **`pending_assignments/{id}`:**
    - The id is deterministic: `{workspaceId}_{sha256(email)}`.
    - Create needs `people_add`.
    - Only the invitee and members with `people_add` can read it.
63. **`notifications/{n}`:**
    - The recipient can read their own and may update only `isRead`.
    - Only members of the same workspace can create one, and only for a member of that workspace.
64. **Stop clients writing `users_workspaces`.** Find "my workspaces" with a collection-group query on `members` where `uid == me` (add the index). Remove the client writes at `workspace_repository.dart:167, 307, 402, 468, 472`.
65. **Write rules tests.** Cover every role × each of the 14 permissions × every operation, plus unverified-email and non-member cases.
66. **Write attack tests**, each expected to be denied:
    - self-join as admin
    - self-promotion
    - reading another user's PII
    - forging a notification to a non-member
    - editing `ownerId`
67. **Run rules tests in CI** as a separate job: `firebase emulators:exec "npm test --prefix test/rules"`.
68. **Deploy rules to a staging project first.** Smoke-test every flow in the app, then deploy to production.
69. **Scaffold Cloud Functions.** Create `functions/` (TypeScript, Node 22, 2nd gen), with its own lint, test and deploy in CI.
70. **Callable `acceptInvitation`.** It validates the invite (recipient, `roleId` still exists, not expired), writes the member and deletes the invite in one transaction. This replaces `workspace_repository.dart:361-406`.
71. **Callable `deleteWorkspace`.** It checks `workspace_delete`, sets `deleting: true` so rules block new writes, then deletes everything recursively. This replaces the client-side cascade at `workspace_repository.dart:289-325`.
72. **Trigger on Auth user deletion.** It removes the user's memberships, notifications and `user_directory` doc, and anonymizes tasks they wrote.
73. **Protect the last admin.** Keep an `adminCount` on the workspace, updated in a transaction or function, and enforce it in `updateMemberRole` and `removeMember`. Today `removeMember` never calls `isLastAdminMember` (`workspace_users_view_model.dart:288-326`).
74. **Close email-enumeration leaks.** Turn on Firebase Auth email-enumeration protection. Make the reset message neutral ("If an account exists, we sent a link") at `forgot_password_view_model.dart:75-85`, and don't echo the typed email back.
75. **Allow invites by email before an account exists.** The invite is claimed after the invitee signs up and verifies their email. This fixes the "user not found" enumeration leak and the unverified-email invite takeover.
76. **Add App Check.** Activate `firebase_app_check` in the bootstrap: Play Integrity on Android, App Attest on iOS, reCAPTCHA Enterprise on web, and the debug provider in dev. Monitor for a week, then enforce on Firestore, Auth and Functions.
77. **Restrict API keys** in Google Cloud: by Android package plus SHA-256, by iOS bundle id, and by HTTP referrer for web. Add budget and quota alerts.
78. **Rate-limit invites** to N per workspace per hour, using a counter in `acceptInvitation`/`createInvite`. Move the verification-resend cooldown server-side; it currently lives in SharedPreferences (`verify_email_view_model.dart:77-106`), so clearing the cache resets it.

## Phase 4: Data integrity and repository hygiene (steps 79–100)

79. **Make task creation atomic.** `createTask` (`task_repository.dart:116-145`) should write the task and its notification in one `WriteBatch`, with `createdAt: FieldValue.serverTimestamp()`.
80. **Guard lifecycle transitions.** `submitTaskForReview`, `approveTask` and `rejectTask` (`:151-235`) should run in a `runTransaction` that reads the current `status` and aborts if the transition isn't allowed. The notification goes in the same transaction.
81. **Stop overwriting `meta`.** Use dotted-path updates such as `'meta.completedAt'` instead of `{...?task.meta}`, which loses concurrent changes.
82. **Use partial updates for schemes.** `updateWorkspaceSchemeAndPermissions` (`workspace_repository.dart:184-192`) should send only the changed fields, never `workspace.toJson()`.
83. **Fix `createWorkspace`:**
    - Use an auto-id for the admin role, not `microsecondsSinceEpoch` (`:120`).
    - Generate the permission map from `allPermissionKeys` instead of 15 hard-coded keys (`:140-151`).
    - Use server timestamps.
84. **Delete the leftover `users_workspaces` code**, including the `arrayUnion`-of-maps write at `:167`. Step 64 already replaced it.
85. **Make role deletion safe.** Count users of the role and delete it inside a transaction or function (`workspace_scheme_view_model.dart:~205-247`). Treat an unknown `roleId` as having no permissions.
86. **Fix invite races.** The deterministic invite id removes the check-then-act race (`workspace_repository.dart:248-257`). Add `expiresAt`, and re-check `roleId` when the invite is accepted.
87. **Chunk `markAllAsRead`.** Use the existing `FirestoreBatchHelper.runChunked` with pages of 500 (`notification_repository.dart:45-58`). It currently fails past 500 unread.
88. **Normalize stored emails.** Write a one-off script (`tool/migrations/001_lowercase_emails.ts`) that lowercases them, then delete the fallback query at `workspace_repository.dart:228-235`.
89. **Stop silent document recreation.** Replace `SetOptions(merge: true)` with explicit create or update calls (`:170, 402, 472`), so failures surface.
90. **Read permissions from the live stream.** `_getDocCacheThenServer` (`:86-94`) can show privileged UI after a demotion. Use the live stream for permissions, and replace the empty `catch (_) {}` at `:92` with a typed catch that logs.
91. **Share timeouts.** Move `_readTimeout` and a `guard()` helper into `lib/data/firestore_guard.dart` and apply them consistently. Today some reads have timeouts and others don't.
92. **Add typed converters.** Use `withConverter<T>()` or `DocumentSnapshot` extensions (`toTask()`, `toWorkspace()`) to replace the 12+ copies of `fromJson({...data, 'id': doc.id})`.
93. **Type task inputs.** Replace `Map<String, dynamic>` in `createTask` and `updateTask` with a `TaskDraft` and a typed `TaskPatch`.
94. **Localize notifications for the reader.** Store `type` plus params in the notification doc and localize when it is shown. Remove the `AppLocalizations` parameters from the repositories (`task_repository.dart:111-228`, `workspace_repository.dart:383`). Today a notification is written in the sender's language, not the recipient's.
95. **Split `WorkspaceRepository` (475 lines)** into `WorkspaceRepository`, `MembershipRepository`, `RolePermissionsRepository` and `InvitationRepository`.
96. **Add repository interfaces.** Define abstract repositories in `lib/domain/repositories/` and rename the implementations `FirestoreXRepository`. View models depend on the interfaces.
97. **Route the auth language through the repository.** Move `FirebaseAuth.setLanguageCode` out of `locale_provider.dart:83` into `AuthRepository.setLanguageCode`, so tests can replace it.
98. **Move Firestore settings into the bootstrap.**
    - On mobile, cap the cache at 100 MB instead of `CACHE_SIZE_UNLIMITED`.
    - On web, enable multi-tab persistence.
    - Log whether persistence actually turned on; `main.dart:28-34` currently swallows failures.
99. **Delete dead code:** `getTaskById`, `getRolePermissions`, `invalidEmailFailure` (`auth_errors.dart:66`), and `watchWorkspaceById` if step 145 doesn't adopt it.
100. **Narrow `NetworkStatusService` catches.** At `network_status_service.dart:26`, catch only `SocketException` and `TimeoutException` and log the rest. Don't assume online after an unknown error.

## Phase 5: Finish the architecture migration (steps 101–130)

Use `flutter-apply-architecture-best-practices`. Move files with `git mv`, then rewrite imports in both `lib/` and `test/`, one feature per commit.

101. **Write `docs/ARCHITECTURE.md`.** Describe the layers (`domain` ← `data` ← `ui`), the folder layout, and how a feature is built: view, view model, repository interface. Add `docs/adr/0001-layered-architecture.md`.
102. **Move `lib/models/*` to `lib/domain/models/`.**
103. **Remove Firestore from models.** Convert `Timestamp` to `DateTime` in `lib/data/converters/`, and move `TimestampConverter` out of `user_model.dart`. Models must not import `cloud_firestore`.
104. **Store all dates one way.** `TaskModel` stores ISO strings while other models use `Timestamp`. Standardize on `Timestamp` and write `tool/migrations/002_task_dates.ts`.
105. **Take localization out of the domain.** `task_enums.dart` imports l10n. Add UI extensions instead (`TaskPriority.localizedLabel(l10n)`) and delete the hard-coded Arabic `.label` getters (`task_enums.dart:6-9, 35-39`).
106. **Split `lib/auth/auth_errors.dart`:**
    - a sealed `AppFailure` (network, permission, notFound, auth(code), unknown) goes to `lib/domain/failures/`
    - the exception mapper goes to `lib/data/`
    - `AuthField` moves into the auth feature
    - delete the duplicate `isValidEmail`
107. **Move shared widgets.** `components/{app_toast, app_dialog, my_textfield, fade_through_indexed_stack}` go to `lib/ui/core/widgets/`.
108. **Split `app_toast.dart` (491 lines)** into `toast_controller.dart`, `toast_host.dart` and `toast_card.dart`. Replace the static `Toast._controller` singleton with a `toastControllerProvider`.
109. **Move feature widgets.** `app_drawer` and `bottom_navbar` go to `ui/features/home/views/widgets/`; `workspace_swapper` goes to `ui/features/workspace/views/widgets/`.
110. **Move navigation UI out of the router.** `lib/router/{auth_curtain, auth_transition, motion}.dart` go to `lib/ui/core/navigation/`.
111. **Make route loaders watch providers.** Move `route_loaders.dart` into `ui/`. Loaders should watch `workspaceByIdProvider` and a new `invitationByIdProvider` instead of reading repositories (`route_loaders.dart:169`, `auth_transition.dart:113,119`).
112. **Isolate the redirect logic.** Move `authRedirect` and `kPublicPaths` into `lib/router/auth_redirect.dart`, so they can be tested without importing 19 screens.
113. **Migrate auth screens.** `lib/screens/auth/*` goes to `lib/ui/features/auth/views/`.
114. **Migrate home screens.** `lib/screens/home/*` and `components/task_view.dart` go to `lib/ui/features/home/views/` (with `views/widgets/`).
115. **Migrate notification screens.** `notifications_screen` and `notification_detail_screen` go to `lib/ui/features/notifications/views/`.
116. **Migrate settings screens.** `lib/screens/settings/*` goes to `lib/ui/features/settings/views/`.
117. **Migrate task screens.** `lib/screens/tasks/*` goes to `lib/ui/features/tasks/views/`.
118. **Migrate workspace screens.** `lib/screens/workspace/*` goes to `lib/ui/features/workspace/views/`.
119. **Delete the empty legacy folders** (`lib/screens`, `lib/components`, `lib/models`, `lib/auth`) and the stray `.DS_Store` files. The architecture test from step 26 must now pass.
120. **Delete the legacy duplicate routes** at `router.dart:326-415`: `/edit-workspace`, `/edit-workspace-scheme`, `/workspace-users`, `/notification-detail`, `/task-detail`. Nothing in `lib/` calls them. Update `router_redirect_test.dart` first.
121. **Adopt typed routes.** Use `go_router_builder` (`@TypedGoRoute`), which removes the 8 unchecked `state.extra is T ? … as T : null` casts and the fragile string matching in `AppRoutes.titleForLocation` (`app_routes.dart:41-66`).
122. **Redirect when the email gets verified.** Use `userChanges()` instead of `authStateChanges()` as the router refresh source (`router.dart:~72`), because the latter doesn't fire on `emailVerified`. Merge it with `authTransitionProvider` through `Listenable.merge`.
123. **Replace the custom `GoRouterRefreshStream`** (`router.dart:422-436`, which notifies listeners from its constructor) with a notifier that listens to the providers.
124. **Load workspace routes the same way.** Route all three workspace routes through `WorkspaceRouteLoader`, with one helper for `pathParameters`.
125. **Take UI side effects out of view models.** View models should expose typed `AppFailure` or one-off effects, and views should `ref.listen` and show the feedback. This affects the 16 view models that call `Toast.*` or `describeAuthError`.
126. **Remove locale lookups from view models.** Drop the `appLocalizationsProvider` and `locale_provider` imports there; localization happens in views only.
127. **Add a `runAction` helper.** In `lib/ui/core/utils/run_action.dart`: check `ref.mounted`, set busy, map exceptions to `AppFailure`, report, and clear busy. Use it to replace the 33 copy-pasted `catch (e) { debugPrint; Toast.error }` blocks.
128. **Replace the 18 silent `catch (_) {}` blocks** with typed catches that log. Sites include `app_haptics.dart:10,17,24`, `locale_provider.dart:40,62,84`, `theme_mode_provider.dart:31`, `workspace_providers.dart:90,99` and `l10n_ext.dart:17`.
129. **Use one fallback localization.** Add a single `fallbackL10n()` in `l10n_ext.dart` and replace the 5 copies of `lookupAppLocalizations(Locale('ar'))`: `bottom_navbar.dart:27`, `app_routes.dart:40`, `validation_service.dart:11`, `display_formatters.dart:34` and the old `auth_errors.dart:11`.
130. **Delete more dead code:**
    - `AppTheme.light/dark`, which hard-code Arabic (`app_theme.dart:20-21`)
    - `MarqueeText`, which has no callers (`marquee_text.dart`)
    - the pass-through `settings_view_model.dart`

## Phase 6: Models and Riverpod state (steps 131–155)

131. **Convert `TaskModel` to `@freezed`.** This fixes `copyWith(assigneeId: null)` doing nothing (`task_model.dart:84-106`) and gives value equality.
132. **Convert `NotificationModel` to `@freezed`.**
133. **Make `Permissions` and its five sub-classes freezed or const,** and add `const Permissions.none()` to replace `emptyPermissions()`.
134. **Store task status and priority as enums.** Make `TaskModel.status` and `type` real enums, with `@JsonValue('very_urgent')` and `unknownEnumValue`, and delete the string getters.
135. **Type the task metadata.** Add a freezed `TaskMeta` (`lastSubmittedAt`, `reviewerRoleId`, `completedAt`, `rejectedAt`, `rejectionReason`) to replace `Map<String, dynamic>? meta`.
136. **Clean up `WorkspaceModel`.** Make its maps non-null with `@Default({})`, and add typed `Role` and `RolePermissions` (`Map<String, Map<String, bool>>`).
137. **Add a sealed `NotificationItem { app, invite }`.** Build and sort it in the view model, and switch over it exhaustively in the view (`notifications_screen.dart:72-194`).
138. **Convert UI state to freezed.** `WorkspaceUsersUiState`, `TasksListUiState` and `WorkspaceSchemeUiState` become freezed, which removes the `clearX` flags in `copyWith`.
139. **Replace per-action busy flags** (`isInviting`, `isSaving`, …) with a sealed `ActionStatus { idle, busy, failure(AppFailure) }`.
140. **Fail loudly when signed out.** Add a `requireUid` provider that throws `NotSignedIn`, replacing `?? ''` (`workspace_users_view_model.dart:298`) and the silent nulls from `ref.read(authStateProvider).value`.
141. **Simplify the scheme view model.** In `workspace_scheme_view_model.dart:100,120-123`, remove `Future.microtask(loadPermissions)` from `build()`. Derive permissions with `ref.watch` and keep only the unsaved edits in notifier state.
142. **Share one cache helper.** Replace `_keepStreamCached` and `_keepWorkspaceStreamCached` (`task_providers.dart:12`, `workspace_providers.dart:15`) with one `Ref.cacheFor(Duration)` extension, and cut the TTL from 5 min to 60 s.
143. **Remove duplicate task providers.** `assignedTasks`, `createdTasks` and `taskHistory` are copy-pastes (`task_providers.dart:24-69`); build them from one `_cachedTaskStream`.
144. **Narrow auth watches.** `pendingAssignments` (`workspace_providers.dart:~141`) and `currentUserData` (`auth_providers.dart:15-29`) should `select` only `uid`/`email`, so token refreshes don't re-create Firestore listeners.
145. **Make `workspaceById` a stream.** Remove the manual `ref.invalidate` calls at `edit_workspace_view_model.dart:110` and `workspace_scheme_view_model.dart:334`.
146. **Require the SharedPreferences override.** Remove the `try/catch` in `localCacheServiceProvider` (`repository_providers.dart:24-30`) that hides a missing override in tests.
147. **Clean up the workspace switcher.** Remove the `try/catch` around `ref.watch` in `WorkspaceSwitcherViewModel.build` and add a `currentUserRoleTitleProvider`.
148. **Make `HomeShellState` freezed,** so equal states stop notifying listeners.
149. **Read permissions from the user's own member doc.** `currentUserPermissions` should return `Permissions` from a stream of that single doc, not `AsyncValue` from a sync provider over all members.
150. **Clean up `NetworkStatus`.** Replace its four private bools with a freezed `NetworkState`, and inject the connectivity probe.
151. **Move the retry policy to `lib/data/retry_policy.dart`.** Take it out of `main.dart:55-75`, unit-test it, and log `TypeError`/`FormatException` instead of swallowing them.
152. **Move toast clearing out of `MyApp`.** The `ref.listen` at `main.dart:158` belongs in a session host widget.
153. **Use one task-list tab.** Add `enum TaskListKind { mine, assigned, history }` and a single `TaskListTab(kind)` to replace the three near-identical tab screens and the `listKey` string.
154. **Catch errors globally.** Set `FlutterError.onError` and `PlatformDispatcher.instance.onError`, and add a `ProviderObserver` whose `providerDidFail` reports them.
155. **Add a logger.** Wrap `package:logging` in `lib/core/logging/`, scrub PII, and make it silent in release except for the crash sink. Replace every `debugPrint('… $e')` with logging that includes the error and stack trace.

## Phase 7: Performance and Firestore cost (steps 156–182)

Profile in DevTools on a low-end Android device before and after. Measure each change against the baselines from steps 5–6.

156. **Paginate task queries.** Add `.orderBy('createdAt', descending: true).limit(50)` and load more with `startAfterDocument` (`task_repository.dart:27-92`). History currently grows without limit.
157. **Add the composite indexes** to `firestore.indexes.json` and deploy them through CI:
    - `tasks(workspaceId, assigneeId, createdAt desc)`
    - `tasks(workspaceId, creatorId, createdAt desc)`
    - `tasks(workspaceId, participants array-contains, status, createdAt desc)`
    - `notifications(userId, createdAt desc)`
    - `notifications(userId, isRead)`
    - the collection-group index on `members.uid`
158. **Collapse history to one query.** Store `participants: [creatorId, assigneeId]` on each task and query with `array-contains`. That replaces the two overlapping listeners merged with `combineLatest2`, which shows nothing until both respond.
159. **Turn off metadata-change snapshots on the task list.** `includeMetadataChanges` is always true at `task_repository.dart:35`, so every local write fires two snapshots, two parses and two cache writes. Get connectivity from one dedicated small listener (`repository_providers.dart:71-83`) and add `.distinct()`.
160. **Listen to one member doc for permissions.** Add `watchMember(workspaceId, uid)` and use it for permissions and the switcher. Keep the full member stream only for the users screen and assignee pickers.
161. **Stop each task card scanning all members.** Add `workspaceMembersByIdProvider` (a `Map<uid, Member>`) and have each card `select` its assignee. Today every card watches all members and scans them (`task_view.dart:602-676`).
162. **Remove duplicate workspace listeners.** Derive `rolePermissions` from the already-streamed workspace with `select`, which removes the 2 extra reads of `workspaces/{id}` (`workspace_repository.dart:105-111, 202-206`).
163. **Reuse loaded tasks for the detail screen.** Derive `taskById` from the list streams, falling back to a cache-first `get` only on deep links. The route loader skips the listener when `initialTask` is passed (`route_loaders.dart:76`).
164. **Use the members already loaded in task actions.** Read the existing members provider instead of fetching from the server each time (`task_detail_view_model.dart:87-89, 202-205`). This also makes the actions work offline.
165. **Run independent lookups in parallel.** Use `Future.wait` for `isUserPending` with `getUserByEmail`, and for the two counts in role deletion.
166. **Stop needless workspace re-subscriptions.** Key the `workspaces` provider on a sorted, `distinct()` list of ids, so it doesn't tear down and re-subscribe on every emission (`workspace_providers.dart:46-59`).
167. **Fix pull-to-refresh.** It invalidates the live streams (`task_view.dart:20-30`), which re-reads every document. Make it a connectivity re-check instead.
168. **Count unread notifications cheaply.** Use a small `isRead == false` query or the `count()` aggregate with `.distinct()`, instead of scanning 100 docs on every emission.
169. **Make the task list lazy.** Rebuild it as a `CustomScrollView` with a `SliverList.builder` or `SliverGrid` per section and `ValueKey(task.id)`. Today `ListView(children:)` with `Column`/`Wrap` builds every card up front (`task_view.dart:415-540`).
170. **Move grouping out of `build()`.** The five `.where().toList()` partitions (`task_view.dart:369-406`) become a pure `groupTasks(tasks, uid) → TaskGroups` in the view model, memoized and unit-tested.
171. **Split `TaskView` into separate consumers** (header, search field, filter chips, list), each using `select`. Debounce search by 250 ms, so typing no longer rebuilds the whole screen.
172. **Remove the `AnimatedSwitcher` around the whole list** (`task_view.dart:268-273`). Fade only between the skeleton and the content.
173. **Notifications screen:**
    - Build the merged, sorted list in a memoized provider.
    - Delete the unused `ref.watch(currentUserDataProvider)` at `notifications_screen.dart:35`.
    - Pass the workspace name down instead of giving each card its own provider.
174. **Split the root consumers** of `workspace_users_screen` (5 watches) and `task_detail_screen` (5 watches) into child consumers with `select`. Memoize the parsed meta dates and `filterMembers`.
175. **Share one shimmer animation.** Each skeleton box currently runs its own `AnimationController` (`app_skeleton.dart:23-100`), so a loading list runs about 30 tickers. Use one shared `ShimmerScope` ticker and wrap skeleton groups in `RepaintBoundary`.
176. **Lighten `FadeThroughIndexedStack`:**
    - Drop the full-screen `ScaleTransition`, which forces `saveLayer`.
    - Wrap each tab in a `RepaintBoundary`.
    - Pause hidden tabs' heavy providers with a `TabActive` inherited flag.
177. **Start up in parallel.** Run `SharedPreferences.getInstance()` and `Firebase.initializeApp()` with `Future.wait` (`main.dart:23-34`).
178. **Reduce `MyApp` rebuilds.** Use `MediaQuery.withClampedTextScaling` instead of `MediaQuery.of(context)` in `builder` (`main.dart:173`), and memoize `ThemeData` per locale and brightness.
179. **Make the warm cache cheaper:**
    - Skip writes when nothing changed (compare ids and `updatedAt`).
    - Debounce writes by 1 s.
    - Encode and decode lists over 20 items with `Isolate.run`.
    - Stop caching `email` and `dob`.
180. **Trim fonts.** Remove the 9 italic Poppins files and the unused weights (Thin, ExtraLight, Light, ExtraBold, Black). Keep 400/500/600/700 and subset to Latin with `pyftsubset`. This saves about 2 MB.
181. **Cache avatars on disk.** Use `cached_network_image` (`app_avatar.dart:78-100`), set `filterQuality: low`, and add a `RepaintBoundary` in lists.
182. **Speed up web loading.** Add `preconnect` to `firestore.googleapis.com` and `identitytoolkit.googleapis.com` in `web/index.html`, and try `flutter build web --wasm`. Re-measure read counts and frame times against steps 5–6 and record them in `docs/BASELINE.md`.

## Phase 8: Design, accessibility and UX with Impeccable (steps 183–220)

> **Part II replaces the visual identity.** Do the *behavior and accessibility* steps here now. Skip the purely visual ones (188–195, 203, 216, 218) until Phase 11's new tokens exist, then apply them to the new design.

Run the `/impeccable` command named in each group. Read `craft-floor.md` before editing UI. Check every change in light and dark, Arabic and English, at phone and ≥900dp widths.

183. **Run `/impeccable doctor`** to fix the stale context in `PRODUCT.md`, then `/impeccable harden` for steps 184–186.
184. **Make text fields visible and focusable.** In `MyTextField`, add a resting outline of at least 3:1 contrast and a 1.8 px primary-color `focusedBorder`. Today it shows no focus at all, and the field is white on #F5F5F7 (1.09:1). Code: `my_textfield.dart:89-94, 154-156`.
185. **Show field errors in words.** Give each field its own `errorText` from the view model and a persistent `labelText`, and draw hints at full `textMuted` instead of 0.7 opacity (3.41:1). Today errors are only a red tint, a shake and a toast.
186. **Turn the auth text links into buttons.** Replace the `GestureDetector` links with `TextButton`, so they get button semantics, keyboard focus and 44 dp targets. Code: `auth_screen.dart:216-231, 255-270` and `forgot_password_screen.dart:96-110`.
187. **Let text grow (`/impeccable adapt`).** Raise the text-scale cap from 1.35× to at least 2.0× (`main.dart:176-179`). Replace the fixed heights that would clip with `ConstrainedBox(minHeight:)`: `task_view.dart:158, 670` and `workspace_swapper.dart:140`. Update DESIGN.md.
188. **Fix white text on dark-mode buttons (`/impeccable colorize`).** Add `onSuccess`/`onDanger` tokens to `AppSemanticColors`. The Approve button (`task_detail_screen.dart:316-319`, 1.74:1) and "Delete forever" (`delete_confirmation_dialog.dart:75-78`, 2.77:1) fail WCAG.
189. **Darken pill text.** Give each hue a darker text tone, for example urgent text #92400E, and set the pill text to `labelSmall` at 12sp or more. Today: urgent 2.81:1, suggestion 3.51:1, very urgent 4.01:1, submitted 4.48:1.
190. **Code status and priority differently.** Show priority as an icon and text, and status as a filled chip. Build shared `StatusPill` and `PriorityBadge` components, replacing the three different inline pills (`task_view.dart:649-749`, `task_detail_screen.dart:625-641`). Today "rejected" and "very urgent" are both red.
191. **Rename the review statuses (`/impeccable clarify`).** Use "Submitted" and "In review" (both languages), and give `underReview` its own section or a color that matches its pill. Today it is grouped under "In progress" (`task_view.dart:378-385`).
192. **Map toast colors to tokens.** `app_toast.dart:18-23` uses raw `Colors.green/red/orange/purple`.
193. **Pick initials color from the workspace color.** Choose the text color with `ThemeData.estimateBrightnessForColor` instead of always white, in 6 places:
    - `workspace_swapper.dart:151`
    - `notifications_screen.dart:373`
    - `notification_detail_screen.dart:84`
    - `edit_workspace_screen.dart:138`
    - `workspace_picker_sheet.dart:317`
    - `workspace_color_picker.dart:118`
194. **Add a field-outline token of at least 3:1.** The current outline is #E0E2E7 on white, 1.3:1 (`app_theme.dart:186-193`).
195. **Finish the color scheme overrides.** Set `surfaceContainer*` and `outlineVariant` explicitly (`app_theme.dart:65-78`), so menus and drawers stop picking up the purple seed. Fix the dark border mismatch: `app_tokens.dart:81` is #333745 but DESIGN.md says #313543.
196. **Show errors where they happen.** Put validation and load errors inline. Keep toasts (or a SnackBar on Android) for confirmations only, and don't auto-dismiss errors after 4.2 s.
197. **Label the permission checkboxes for screen readers.** Use `CheckboxListTile`, or `MergeSemantics` with labels like "Tasks: Add" (`edit_workspace_scheme_screen.dart:440-475`). Today screen readers hear 14 bare "Add/Edit/Delete" boxes, with two focus stops each.
198. **Collapsible sections:** add `expanded` semantics (`task_view.dart:545-588`) and use `chevron_right_rounded` so the arrow points the right way in both directions (`:581`).
199. **Announce unread notifications.** Put the unread count in the bell's tooltip and semantics label (`main_page.dart:153-167`), and add "Unread" to unread notification cards.
200. **Make skeletons announce loading.** Wrap skeletons in `Semantics(label: l10n.loading)` and exclude the individual boxes (`app_skeleton.dart:49-98`).
201. **Fix the connection banner.** Make it a `liveRegion` and use one retry label in both states (`connection_status_banner.dart:99-129`).
202. **Enlarge touch targets to 48 dp:**
    - `language_toggle_button.dart:37-41` (about 32 dp)
    - `workspace_swapper.dart:44-48, 93-97` (about 34 dp)
    - `workspace_swapper.dart:140` (40 dp)
203. **Use the type scale (`/impeccable typeset`).** Map the one-off font sizes to `textTheme` roles:
    - `auth_screen.dart:125, 134, 226, 251, 264`
    - `launch_screen.dart:58, 68`
    - `task_view.dart:661, 699, 745, 754`
    - `my_textfield.dart:130, 144`

    Raise the 10sp role pill (`workspace_swapper.dart:184`) to at least 11sp.
204. **Format dates by locale.** `display_formatters.dart:20-24` hard-codes `en_US` with `yyyy/MM/dd · HH:mm`. Use `DateFormat.yMMMd(locale).add_Hm()` and wrap any mixed-direction text in an LTR isolate.
205. **Keep invitation cards when their workspace is gone.** Show a fallback card that can still be declined (`notifications_screen.dart:339, 485`).
206. **Fix copy:**
    - "Remove member / إزالة" instead of "Delete".
    - Make the priority field's label agree: English says "Priority", Arabic says "نوع المهمة" (task type).
    - Use one word for "role" everywhere (role vs. job title).
207. **Fix pluralization and translation checks.**
    - Make 6 strings ICU plurals: `verifyEmailResendCountdown`, `schemePendingInvitesMessage`, `schemeActiveMembersMessage`, `timeMinutesAgo`, `timeHoursAgo`, `timeDaysAgo`.
    - Add `@key` descriptions.
    - Set `untranslated-messages-file` in `l10n.yaml`, and fail CI if that file isn't empty.
208. **Give empty states a next step (`/impeccable onboard`).** Add a "Create task" button when the user has permission (`task_view.dart:282-355`).
209. **Show pending invitations on first run.** In `no_workspace_view.dart:40-62`, list them above "Create workspace", so invited users join instead of creating a duplicate workspace.
210. **Remove duplicated navigation (`/impeccable layout`).** The drawer shouldn't repeat the tab destinations (`app_drawer.dart:105-131`). Next to the rail, use the rail's trailing area; at ≥1200dp, use a `NavigationDrawer` (`main_page.dart:129-147`).
211. **Add desktop and web keyboard shortcuts** with `Shortcuts`/`Actions`: `N` new task, `/` search, `Ctrl/⌘+Enter` submit, `Esc` close. Let the mouse drag the chip row and show its scrollbar (`main.dart:117-118`, `task_view.dart:176`).
212. **Respect reduced motion in page transitions (`/impeccable animate`).** When `MediaQuery.disableAnimationsOf` is true, use a fade (`app_theme.dart:312-322`).
213. **Name each color swatch** for screen readers instead of one shared label (`workspace_color_picker.dart:86-90`).
214. **Apply the full bottom inset** in the workspace picker (`workspace_picker_sheet.dart:249`).
215. **Fix haptics (`/impeccable polish`).** A failure gets a stronger pattern than a success; today it's the other way round. Remove the toast's duplicate haptic. Code: `auth_screen.dart:70-76`, `add_task_screen.dart:214/223`.
216. **Polish batch:**
    - Remove the decorative accent bar (`task_view.dart:110-117`).
    - Use one color for app-bar icons (`task_detail_screen.dart:414-430`).
    - Make the FAB icon 24 instead of 30 (`main_page.dart:187`).
    - Show a spinner only on the button that was pressed for Accept/Decline.
    - Use `MediaQuery.sizeOf` (`auth_screen.dart:293`, `forgot_password_screen.dart:127`).
217. **Upload images instead of pasting URLs (`/impeccable shape`).**
    - Use `image_picker` plus Firebase Storage, replacing the URL fields in `edit_profile_screen.dart:157-170` and `edit_workspace_screen.dart:183`.
    - Add `storage.rules` with size and type limits.
    - Allow `https` only.
218. **Brand the launch screen.** Replace the generic rocket with the brand mark and use the radius token instead of 15 (`launch_screen.dart:48-95`).
219. **Fix the web shell.** Set `lang`/`dir` in `web/index.html` from the chosen locale at the first frame, and add an English meta description, `og:image` and a canonical URL. Make the manifest `background_color` match the splash (#F8FAFC).
220. **Re-audit.** Run `/impeccable audit` again; the target is at least 16/20. Update DESIGN.md with `/impeccable document`, and capture "after" screenshots in `docs/screens/after/`.

## Phase 9: Testing (steps 221–236)

221. **Add test libraries:** `fake_cloud_firestore`, `firebase_auth_mocks`, `mocktail` and `alchemist` as dev dependencies.
222. **Add shared test helpers** in `test/helpers/`:
    - `pumpApp(widget, {locale, themeMode, overrides, size})`
    - model builders such as `aTask()`, `aWorkspace()`, `aMember()`
    - a `ProviderContainer` factory

    Remove the copy-pasted `MaterialApp` and l10n setup.
223. **Test the task repository** (currently 0%): create, the atomic batch, every allowed and forbidden status transition, pagination, and `participants`.
224. **Test the split workspace repositories** (currently 4.8%), including `whereIn` chunking at 30 ids (`workspace_repository.dart:18, 63-67`) and invite id determinism.
225. **Test the auth and notification repositories:** sign-up, verify, reset, `markAllAsRead` with more than 500 notifications, and query ordering.
226. **Test the 8 untested view models:** `auth`, `forgot_password`, `verify_email`, `notifications`, `invitation_detail`, `add_workspace`, `workspace_switcher`, and the real `home_shell` notifier (it is overridden in `main_shell_responsive_test.dart:83` today).
227. **Test the real router.** Build `GoRouter` with fake auth streams to check deep links, the email-verified redirect (step 122), typed routes and the not-found route (`router.dart` is at 3% today).
228. **Stop hard-coding Arabic in tests.** Assert through `AppLocalizations` lookups instead of literals (`task_detail_test.dart:30-50`), and run key screens in both English/LTR and Arabic/RTL.
229. **Add golden tests (alchemist)** for core widgets, the auth screen, task cards, the status and priority pills, and an empty state: light and dark × LTR and RTL × 375 and 900 widths. Load Poppins and Alexandria in `test/flutter_test_config.dart`.
230. **Add accessibility tests** with `meetsGuideline(androidTapTargetGuideline)`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline` on every screen.
231. **Test large text.** Pump key screens at 2.0× text scale and assert there are no overflow errors.
232. **Add an end-to-end test** in `integration_test/` against the emulators: sign up, verify (via the emulator API), create a workspace, invite, accept, create a task, submit, reject with a reason, resubmit, approve.
233. **Silence intended test noise.** `local_cache_service_test.dart:70` prints parse errors from deliberately corrupt JSON; capture them with a `debugPrint` override.
234. **Raise the coverage gate to 70%** (excluding generated code) and publish coverage to Codecov with a README badge.
235. **Add a scroll performance test.** An `integration_test` uses `binding.traceAction` to scroll a 500-task list. Record the frame build and raster times and fail on regression.
236. **Arrange the CI test matrix:** unit and widget tests, goldens on macOS only, rules tests, and e2e on the emulators. Run e2e nightly plus on PRs labeled `e2e`.

## Phase 10: Platform hardening and release (steps 237–250)

237. **Choose the real app id**, for example `dev.<you>.teamtasks`.
    - Rename the Android `applicationId` and `namespace` (`build.gradle.kts:12,24`).
    - Rename the iOS and macOS bundle ids (`project.pbxproj:397,582,606`, `AppInfo.xcconfig:11`).
    - Re-run `flutterfire configure`.
238. **Add flavors.** Create dev, staging and prod, each with its own Firebase project, using `--dart-define-from-file=env/<flavor>.json` plus Android `productFlavors` and iOS schemes. Dev points at the emulators.
239. **Sign Android releases properly.** Add a release signing config that reads an untracked `key.properties`, and fail the build if it is missing. Release currently uses the debug key (`build.gradle.kts:36-39`).
240. **Shrink and obfuscate.** Turn on `isMinifyEnabled` and `isShrinkResources`, add `proguard-rules.pro`, and build with `--obfuscate --split-debug-info=build/symbols`. Upload the symbols to Crashlytics.
241. **Update `AndroidManifest.xml`:**
    - Set `allowBackup="false"` or add data-extraction rules that exclude `shared_prefs`.
    - Set `usesCleartextTraffic="false"`.
    - Remove the portrait lock and `resizeableActivity="false"`, which conflict with the tablet layout.
    - Set the label to "TeamTasks", with Arabic in `values-ar/strings.xml`.
242. **Update iOS:**
    - Use one deployment target (15.0) in both the project and the Runner target (`pbxproj:372-601` mixes 15.0 and 18.0).
    - Add `CFBundleLocalizations` (en, ar) and a localized `CFBundleDisplayName`.
    - Add `ITSAppUsesNonExemptEncryption=false` and `PrivacyInfo.xcprivacy`.
243. **Let macOS reach the network.** Add `com.apple.security.network.client` and a keychain access group to both entitlements files. Without them, every Firebase call fails in the macOS build.
244. **Add crash reporting.** Use `firebase_crashlytics` on mobile, wired to the handlers from step 154, and Sentry on web. Add `firebase_analytics` only behind a consent toggle in Settings.
245. **Complete account management.**
    - Delete account, with reauthentication, calling the cleanup trigger from step 72 (required by App Store 5.1.1(v) and Google Play).
    - Change password with `updatePassword`.
    - Change email with `verifyBeforeUpdateEmail`.
246. **Clean up on sign-out.**
    - *Await* `clearForUser`, which is currently fire-and-forget (`auth_transition.dart:115`).
    - Call `FirebaseFirestore.instance.terminate()` then `clearPersistence()`.
    - Run the same cleanup whenever `authStateChanges` emits null, so forced sign-outs are cleaned up too.
247. **Replace the template icons and splash.** Generate them with `flutter_launcher_icons` (adaptive icon plus monochrome) and `flutter_native_splash`, using brand #7C3AED with a dark variant. The Android icons and the favicon are still the Flutter defaults.
248. **Automate versioning.**
    - Read the version shown in Settings from `package_info_plus` instead of the hard-coded `'1.0.0 (1)'` (`settings_screen.dart:21`).
    - Add `release-please` for CHANGELOG and tags.
    - Take the build number from the CI run number.
249. **Ship through CI.** Add a `hosting` block to `firebase.json` with:
    - security headers: CSP including `'wasm-unsafe-eval'`, HSTS, `nosniff`, `Referrer-Policy`, `frame-ancestors 'none'`
    - cache headers: immutable for hashed assets, `no-cache` for `index.html`, the service worker and `version.json`

    Deploy web from CI. Add Fastlane or Codemagic lanes for TestFlight and Play internal testing.
250. **Finish the docs and close out.**
    - Update the README: go_router 18, Poppins plus Alexandria, English and Arabic, setup with `pub get`/`gen-l10n`/emulators, testing, CI badges, and a link to the rules.
    - Add LICENSE, CONTRIBUTING.md and a privacy-policy URL for the store listings.
    - Re-run every baseline from steps 4–7. Publish the before/after table in `docs/BASELINE.md`: tests, coverage, analyzer, Impeccable score, APK and web size, reads per session, frame times.

---

# Part II: a new minimalist identity and new features (steps 251–500)

**Design direction (your choice: a new minimalist identity).** Swiss minimalism to the *ui-ux-pro-max* standard:
- Near-monochrome "ink and paper" surfaces with **one** accent color.
- Type, not color or ornament, carries the hierarchy.
- Color only ever means *state*.
- No resting shadows, gradients, glows, decorative bars, illustrations or emoji-as-icons.

"Magnificent" comes from precision: one grid, one type scale, one icon family, one motion vocabulary, and perfect alignment in both LTR and RTL.

These came from the ui-ux-pro-max searches run for this plan:
- Style: *Minimalism & Swiss*. It is fully RTL-safe, low performance cost, and needs visible focus, keyboard support, reduced motion and 4.5:1 text.
- Dials: variance 2, motion 3, density 6.
- Latin type: *Inter*, paired with Alexandria for Arabic.
- Charts: line or waffle charts with direct labels, never hue-only.
- Boards: dragging must never be the only way to move something.

The guide proposes defaults (Ink + Cobalt, Inter). Step 254 is where you confirm or replace them.

**Ordering with Part I:**
- Do Phase 11 **before** the purely visual parts of Phase 8 (steps 188–195, 203, 216, 218) and the brand assets in 247. Those would only polish a look that is being replaced.
- Keep every *behavior and accessibility* step in Phase 8. Each feature phase (15–18) starts with a short written spec, using the brainstorming skill, and ships with rules tests, ARB strings in both languages, and goldens.

## Phase 11: New identity foundations (steps 251–280)

251. **Write the design brief** in `docs/design/BRIEF.md`.
    - Principles: one accent and everything else ink, a Swiss grid, content first, type for hierarchy, color for state.
    - Anti-goals: gradients, glows, resting shadows, decorative accents, emoji icons, illustrations.
    - Success: a new user can tell status, priority and the next action in under 2 s per row.
252. **Rebuild `PRODUCT.md`.** Run `/impeccable init` to recreate it in the current schema (this clears the stale-context warning). Cover both English and Arabic audiences and every surface: phone, tablet, desktop and web.
253. **Generate a starting design system.** Run ui-ux-pro-max:
    `python3 .agents/skills/ui-ux-pro-max/scripts/search.py "team task management productivity minimal" --design-system --rtl --variance 2 --motion 3 --density 6 --persist --tokens dtcg -p TeamTasks --output-dir "<repo root>"`
    This writes `design-system/teamtasks/MASTER.md` and `tokens.json`. Treat them as input, not as the final answer.
254. **Choose the world.** Run `/impeccable new-work` for a replacement world and make 3 comps of the task list (phone and desktop, light and dark, Arabic and English):
    - *Ink + Cobalt* (the default)
    - *Paper + Vermilion*
    - *Graphite + Teal*

    Choose one and record why in `docs/adr/0002-visual-identity.md`.
255. **Build the neutral ramp.** Make a 12-step gray ramp for each theme (`neutral0…neutral11`) and map it to semantic roles:
    - `canvas`, `surface`, `surfaceRaised`, `surfaceSunken`
    - `line`, `lineStrong`
    - `textTertiary`, `textSecondary`, `textPrimary`

    Check every text pair against 4.5:1 and every control boundary against 3:1, in both themes.
256. **Define the accent.** Pick one hue (default Cobalt, about `#2448E5` light and `#8EA2FF` dark) with `accent`, `accentHover`, `accentPressed`, `accentSubtle` and `onAccent`. Verify the contrast numbers; don't assume them. The accent is the only saturated color at rest.
257. **Define a restrained set of states:**
    - `danger`, `warning` and `success`, each with a text, surface and line tone
    - "info" merges into the accent

    Status stops using hue, except for rejected, overdue and blocked.
258. **Choose the fonts.**
    - Latin: **Inter** variable (optical sizing). One file replaces the 18 Poppins TTFs.
    - Arabic: test Alexandria against IBM Plex Sans Arabic and Noto Kufi Arabic for x-height and weight balance next to Inter, and keep the best.
    - Subset both fonts.
259. **Use a 7-role type scale:**

    | Role | Size / line height | Notes |
    |---|---|---|
    | display | 32/40 | |
    | title | 22/28 | |
    | heading | 17/24 | semibold |
    | body | 15/22 | |
    | bodyStrong | 15/22 | |
    | label | 13/18 | medium |
    | caption | 12/16 | |

    Use tabular figures for counts and dates. In Arabic, go one step larger and use line height 1.6.
260. **Add `AppTypography.forLocale(locale)`**, which maps the scale onto `TextTheme` for each script and replaces building a separate `ThemeData` per locale.
261. **Spacing scale:** a 4 pt base with tokens 4, 8, 12, 16, 20, 24, 32, 40 and 56, plus `compact` and `comfortable` density variants for desktop.
262. **Breakpoints and grid.** Add `AppBreakpoints` following the M3 window classes, replacing the magic 600/720 numbers:

    | Class | Width | Columns | Margin |
    |---|---|---|---|
    | compact | <600 | 4 | 16 |
    | medium | 600–839 | 8 | 24 |
    | expanded | 840–1199 | 12 | 32 |
    | large | ≥1200 | 12 | 32, content capped at 1200 |
263. **Shapes:** radius 6 for controls, 10 for cards and rows, 14 for sheets and dialogs, and pills only for avatars and counters. Remove the 24 and 999 radii everywhere else.
264. **Elevation:** no resting shadows, and 1 px hairlines for separation. Overlays get one soft shadow token plus a scrim token, measured separately in each theme.
265. **One icon family.** Use Phosphor (regular weight, about 1.5 stroke) via `phosphor_flutter`, with size tokens 16, 20 and 24. The filled weight is used only for the selected navigation item. Replace Material `Icons.*` everywhere.
266. **Motion tokens:**
    - Durations: 120 / 200 / 320 ms.
    - Easings: `standard`, `emphasizedDecelerate`, `accelerate`.
    - Exits run faster than enters.
    - With reduced motion, everything becomes a fade or an instant change.
267. **Implement the tokens as `ThemeExtension`s** in `lib/ui/core/design_system/tokens/`: `AppColors`, `AppType`, `AppSpace`, `AppShape`, `AppMotion` and `AppIconSizes`, each with `lerp` so theme changes animate.
268. **Keep one source for tokens.** Add `tool/gen_tokens.dart`, which generates the token Dart files from `design-system/teamtasks/tokens.json`. Add the generated files to the CI freshness check (step 27).
269. **Build `ColorScheme` explicitly** from the neutrals and accent: no `fromSeed`, and every `surfaceContainer*` and `outline*` role set.
270. **Design the dark theme on its own, not as an inversion.** Raise surfaces with lightness instead of shadow, desaturate the accent, and re-verify every pair.
271. **Add a high-contrast variant.** Use it when `MediaQuery.highContrastOf` is true: stronger lines, `textPrimary` for secondary text, and a thicker focus ring.
272. **Brand mark:** a geometric monogram (a "T" fused with a check) as SVG, plus an Inter semibold wordmark and an Arabic wordmark lockup. Record the clear-space and minimum-size rules.
273. **App icons:** the monogram on the accent.
    - Android: adaptive (foreground, background, monochrome).
    - iOS: light, dark and tinted variants.
    - macOS: the squircle shape.
    - Web: favicon plus maskable icons.

    These replace the template icons (and supersede the asset part of step 247).
274. **Native splash:** the canvas color plus the monogram only, with a dark variant. Use `flutter_native_splash`.
275. **Launch screen:** the monogram fading in over 200 ms and nothing else. This supersedes step 218.
276. **Web shell:** set the boot splash, `theme-color` and manifest colors in `web/index.html` and `manifest.json` from the new tokens.
277. **Roll the theme out behind a flag.** Build the new theme behind `--dart-define=NEW_DS=true` so screens can migrate one at a time, then remove the flag once Phase 13 is done.
278. **Delete the old visual system:** the violet palette, the priority hues in `AppSemanticColors`, the Poppins assets and their pubspec entries, and `AppTokens` aliases nothing uses.
279. **Rewrite DESIGN.md.** Use `/impeccable document`, replacing the old content rather than appending, and link `design-system/teamtasks/MASTER.md`.
280. **Add a living style guide.** A debug-only `/_design` route renders every token, type role, icon size and component in light, dark and high contrast, in English and Arabic. This is where design QA happens.

## Phase 12: Component library (steps 281–310)

Everything lives in `lib/ui/core/design_system/components/`. Each component gets:
- a `@Preview` (`flutter-add-widget-preview`)
- a golden state matrix
- a line in `docs/design/components.md`

281. **Inventory and map the old widgets.** List `app_buttons`, `my_textfield`, `app_toast`, `app_dialog`, `app_skeleton`, `app_avatar`, `connection_status_banner` and the inline pills, and give each a target component. Delete each old widget once nothing uses it.
282. **`TTButton`:**
    - Variants: primary (accent fill), secondary (line), ghost, destructive.
    - Heights: sm 36 / md 44 / lg 52, always with a hit area of at least 48.
    - Loading keeps the width. Pressing changes the overlay only, with no scale and no layout shift.
283. **`TTIconButton`:** a semantic label is required, with a debug `assert`. It shows a tooltip on hover and long-press.
284. **`TTTextField`:**
    - A label above the field, plus helper, error (icon and text, never color alone) and counter.
    - Prefix and suffix slots.
    - A 1 px line that becomes a 2 px accent line on focus.
285. **`TTSelect`:** a sheet on compact widths and a popover menu on larger ones, searchable when there are more than 7 options (used for members).
286. **Selection controls:** checkbox, switch and radio themed to the tokens, plus a `TTSegmented` control for 2–4 filter options.
287. **`TTChip`:** a line chip that fills with ink when selected. Chip rows scroll horizontally with fade edges and can be dragged with a mouse.
288. **`StatusGlyph`:** a monochrome shape system with a label, colored only for rejected and overdue:

    | Status | Glyph |
    |---|---|
    | assigned | ○ |
    | submitted | ◔ |
    | in review | ◑ |
    | completed | ● |
    | rejected | ⊘ |
289. **`PriorityMark`:** 0–3 ascending bars plus a text label. Only "very urgent" is tinted. This replaces the colored pills.
290. **`TTAvatar` and `AvatarStack`:** initials with contrast-safe foregrounds, a presence-dot slot, and "+N" overflow.
291. **`TTListRow`:**
    - Slots: leading, title, subtitle, meta and trailing.
    - Heights 56 and 72.
    - States: hover, pressed, selected and focused.
    - Optional swipe actions, which also have a menu alternative.
292. **`TTCard`:** used rarely, with a hairline, radius 10 and no shadow. Prefer rows and dividers.
293. **`TTSectionHeader`:** collapsible, with a count, `expanded` semantics and keyboard toggling.
294. **`TTEmptyState`:** one 24 px line icon, one sentence and one action, with no illustration.
295. **`TTSkeleton`:** the shared shimmer from step 175, restyled to the neutral ramp and matching the real row shapes.
296. **`TTBanner`:** inline info, warning, danger or offline messages with an action, announced as a live region.
297. **`TTSnackbar`:** one direction-aware bottom snackbar with an action or Undo and a queue. It replaces the custom top toast completely.
298. **`TTDialog` and `TTConfirm`:** a sheet on compact widths and a dialog on larger ones, with a destructive variant that can require typing the name to confirm.
299. **`TTSheet`:** a drag handle, snap points and keyboard-safe insets.
300. **`AdaptiveScaffold`:** `NavigationBar` on compact, `NavigationRail` on medium, and a persistent sidebar with the workspace switcher on top for expanded and large.
301. **`TTTopBar`:** a large title that collapses on scroll on primary screens and a small bar on detail screens. Icons use `textSecondary` only.
302. **`TTTabs`:** an underline indicator, used for Mine / Assigned / History.
303. **`TTCounter`:** tabular figures, caps at "99+", and announces its count.
304. **`TTProgress`:** a thin bar and a 16 px ring, used for checklist and workspace progress.
305. **`DueChip`:** relative wording ("Today", "Tomorrow", "Mon 12", "3 d overdue"), localized, with overdue using the danger tone.
306. **`TTTooltip` and `Kbd`:** shortcut hints on desktop and web.
307. **`CommandPaletteShell`:** the overlay, input and result list used in step 406.
308. **Previews for every component:** light, dark and high contrast, in LTR and RTL.
309. **Golden matrix per component:** default, hover, pressed, focused, disabled, loading and error, in light and dark, LTR and RTL, at 1× and 2× text.
310. **Final component check.** Run the ui-ux-pro-max **Pre-Delivery Checklist** (`references/pro-rules.md`) on each component and record it in `docs/design/components.md`, with a do and don't for each.

## Phase 13: Screen redesigns (steps 311–335)

311. **Rework the information architecture.** Primary navigation is **Today, Tasks, Inbox, Workspace**. Settings sits under the avatar. Document it in `docs/design/IA.md`, with at most 4 bottom destinations.
312. **Wireframe first.** Low-fidelity wireframes for every screen with `/impeccable shape`, approved before any code.
313. **Auth:** one column, the wordmark, then email followed by password, with slots for Apple and Google sign-in (step 424). No decoration.
314. **Verify email and reset password:** the same shell, one clear action, and a visible resend countdown.
315. **Onboarding in 3 steps or fewer:**
    1. Name and avatar.
    2. **Join a pending invite**, or create a workspace.
    3. Done.

    It can be skipped. ui-ux-pro-max lists complex onboarding as an anti-pattern.
316. **New Today screen:** a one-line greeting, then *Overdue*, *Due today*, *Waiting on your review* and *Mentions*, all as rows.
317. **Task list:** dense `TTListRow`s showing status glyph, title, priority mark, due chip and assignee avatar, with sticky section headers and a multi-select mode.
318. **Task detail as a document:**
    - A large title, then a property grid: status, assignee, reviewer, due date, priority, labels.
    - Below it: description, checklist, then activity.
    - The primary action sits at the bottom on compact widths and in the header on larger ones.
319. **List and detail side by side** on expanded widths: selecting a task keeps the list visible.
320. **Quick-add sheet:** a title field plus smart chips, with "More options" opening the full form.
321. **Inbox:** grouped into Today and Earlier, with invitations pinned on top. Swipe or use a menu to mark read or archive.
322. **Workspace home:** name, member avatar stack, progress, and links to members, roles and settings.
323. **Members:** a table on expanded widths (name, role, open tasks, joined) and rows on compact. Invite from a sheet.
324. **Roles and permissions:** a roles × permissions matrix on expanded widths and a page per role on compact, with every permission described in plain language.
325. **Workspace switcher:** a sidebar list on large widths and a searchable sheet on compact, also reachable from the command palette.
326. **Settings:** plain grouped rows: Account, Appearance, Language, Notifications, Data & privacy, About.
327. **Profile:** avatar upload, name, email change, password, and a danger zone at the bottom with delete account.
328. **Error and offline states on every screen:** inline, calm wording, and a retry.
329. **Empty states on every screen:** one sentence and one action, in both languages.
330. **RTL pass on every screen:**
    - Don't mirror checkmarks, media or clock glyphs.
    - Wrap numbers and emails in LTR isolates.
    - Check Arabic line height.
331. **Check every screen at 360, 600, 840, 1200 and 1600 widths.** Reading surfaces cap at 720 px wide.
332. **Check landscape phones and split-screen.**
333. **Check every screen at 200% text** and walk through it with TalkBack, VoiceOver and NVDA (web).
334. **Copy pass (`/impeccable clarify`).** The voice is short and verb-first, with no exclamation marks. Add `docs/design/GLOSSARY.md` with English–Arabic term pairs and update both ARB files.
335. **Critique each screen.** Take before/after screenshots and run `/impeccable critique`, iterating until there are no P0 or P1 issues.

## Phase 14: Quiet motion and delight (steps 336–345)

336. **Write a motion spec** in `docs/design/MOTION.md`. Motion is allowed only for state change, spatial continuity or feedback.
337. **Transitions:** a shared-axis transition between list and detail, and a container transform from the FAB or quick-add into the create sheet (`animations` package).
338. **Status change:** the glyph morphs (○ to ●) over 200 ms with a selection haptic.
339. **Checklist item done:** a strike-through and fade, and the progress ring updates smoothly.
340. **Real-time list changes:** inserts and removes animate with `SliverAnimatedList` in 200 ms or less, and only for changes from other people.
341. **Sync indicator:** a small app-bar indicator replaces the pull-to-refresh spinner (follows step 167).
342. **Animated theme and density changes** using `ThemeExtension.lerp`.
343. **Haptic tokens:** `selection`, `success`, `warning` and `error`, mapped per platform and respecting system settings.
344. **Reduced-motion audit:** steps 336–343 must all become fades or instant changes, checked with a test helper that forces the flag.
345. **Review the motion.** Run `/impeccable animate` and the `impeccable-motion-reviewer` agent, and delete any motion that carries no meaning.

## Phase 15: Core task features (steps 346–385)

346. **Write the spec** in `docs/superpowers/specs/<date>-core-task-power-design.md`, using the brainstorming skill: data model, rules, UI, migration and rollout. Get approval before building.
347. **Task schema v2:**
    - New fields: `dueAt`, `startAt`, `labels[]`, `estimate`, `recurrence`, `participants[]`, `lastActivityAt`, `archived`, `schemaVersion`.
    - Counters that only Functions write: `checklistTotal/Done`, `commentCount`, `attachmentCount`.
    - New subcollections: `checklist`, `comments`, `attachments`, `activity`.
348. **Write migration `tool/migrations/003_task_schema_v2.ts`.** It is idempotent, sets defaults on existing tasks, and has a dry-run mode.
349. **Rules for the new fields and subcollections**, with tests. This is the standard for every feature from here on.
350. **Due dates:** a date and optional time picker, stored as UTC with the user's timezone kept on their profile, and shown with `DueChip`.
351. **Overdue logic in the domain layer:** a pure, tested function (including timezone and DST edge cases), plus an Overdue section and count.
352. **Local reminders** with `flutter_local_notifications` and `timezone`: 1 h before by default, or a custom time. Ask for notification permission, with an explanation, only when the user first sets a reminder.
353. **Reminder preferences:** a default lead time and quiet hours.
354. **Checklists:**
    - Add, edit and reorder items, by dragging *and* with Move up/Move down actions for keyboard and screen readers.
    - Show progress on the task row.
355. **Promote a checklist item into its own task,** linked back to the parent.
356. **Comments:**
    - Minimal markdown: bold, italic, links and inline code.
    - Optimistic sending.
    - Authors can edit or delete within 15 minutes, with an "edited" marker.
    - Paginated.
357. **@mentions:** a member picker opens on "@", `mentions[]` is stored on the comment, and mentioned people get a notification.
358. **Comment reactions:** a fixed small set, used as content (not as UI icons).
359. **Attachments:**
    - Upload to `workspaces/{w}/tasks/{t}/…` with a progress bar.
    - `storage.rules` enforce size and type limits.
    - Thumbnails come from the Resize Images extension.
360. **Attachment viewer:** pinch-zoom images, open PDFs with the platform viewer, and share or save.
361. **Labels:** a set per workspace, each with a name and one of 6 muted tones. Tasks can have several, and lists can filter by label.
362. **Label management.** Add a `labels_manage` permission, updating the permission model, the rules matrix and the roles UI.
363. **Recurring tasks:** a small RRULE subset (daily, weekly on chosen days, monthly on a date). A Function creates the next instance when one completes. Add a recurrence picker.
364. **Activity log:** a Function trigger writes who changed what (from → to) for every task change, shown as a timeline in task detail.
365. **Task templates:** save title, description, checklist and labels as a template, and create tasks from it.
366. **Bulk actions:** multi-select, then change status, assignee, labels or due date, archive, or delete. Permissions are checked per task and writes are batched in chunks.
367. **Archive instead of delete by default.** Add a setting to auto-archive completed tasks after N days, and allow restoring.
368. **Dependencies ("blocked by"):**
    - Blocked tasks show the ⊘ glyph.
    - Submitting is disabled until blockers are done.
    - Blockers are notified when a task they block becomes unblocked.
369. **Estimates and time tracking:** estimate points or hours, and a start/stop timer logged to the activity log, with per-member totals.
370. **Watchers:** follow a task to get its notifications without being the assignee.
371. **Natural-language quick add.** Parse input like `"Fix login tomorrow 5pm #bug @sara !urgent"` and its Arabic equivalent into chips. This is a pure domain parser with table-driven tests in both languages.
372. **Drafts:** the create form autosaves locally, and the user is offered a restore on return.
373. **Duplicate task** (with or without its checklist).
374. **Share a task:** copy a typed deep link or web URL, and use the platform share sheet.
375. **Sorting and filtering:** sort by due date, priority, last updated or created, remembered per list. A filter builder covers status, assignee, label and due range.
376. **Saved views,** such as "My urgent this week", stored per user per workspace and shown in the sidebar.
377. **Undo** for delete, archive and every bulk action, through the snackbar.
378. **Workspace search:** decide in `docs/adr/0003-search.md` between the Typesense/Algolia Firebase extension and Firestore prefix tokens. Index titles, descriptions and comments.
379. **Search screen:** recent searches, filters, and highlighted matches.
380. **New notification types:** mention, comment, due soon, overdue, reassigned and unblocked.
381. **Notification preferences:** a type × channel matrix (in-app, push, email).
382. **Localization:** every new string in both ARB files, ICU plurals wherever there is a count, and the glossary updated.
383. **Domain unit tests:** overdue, recurrence, the natural-language parser, transitions with dependencies, and bulk permission checks.
384. **Widget tests and goldens for the new screens,** and extend the end-to-end test with comment, mention, attachment and checklist.
385. **Performance:** every subcollection is paginated and counts are kept by Functions, never counted on the client. Profile a task with 500 comments.

## Phase 16: Views and insight (steps 386–420)

386. **Write the spec and get approval** (brainstorming skill), with wireframes for each view.
387. **View switcher:** List, Board, Calendar and Timeline, remembered per workspace and reflected in the URL.
388. **Kanban board:** columns by status, with optional grouping by label or assignee. On compact widths columns scroll horizontally; on larger widths all are visible.
389. **Drag and drop** with `LongPressDraggable` and `DragTarget`. The domain checks the transition is allowed. Moves are optimistic and roll back with a snackbar if refused.
390. **Every move has a non-drag alternative:** a "Move to…" menu, and keyboard support (Space to pick up, arrow keys to move, Enter to drop, Esc to cancel). This is the ui-ux-pro-max rule that dragging must never be the only way.
391. **Optional work-in-progress limits per column,** with a quiet warning when exceeded.
392. **Board cards are minimal:** title, priority mark, due chip, avatar and checklist progress.
393. **Calendar:**
    - A month grid on expanded widths and an agenda list on compact.
    - The week starts according to the locale.
    - Reschedule by dragging, or with a date menu.
394. **Optional Hijri date line** for Arabic users (`hijri` package), shown under the Gregorian date.
395. **Timeline (expanded widths only):** bars from start to due date, dependency connectors, and week or month zoom. Compact widths fall back to a grouped list.
396. **Today data:** providers that combine overdue, due today, awaiting your review and mentions, all from paginated streams.
397. **My week planner:** drag a task onto a day to set a personal `plannedFor` date, separate from the due date.
398. **Focus mode:** a single task full-screen with its checklist and timer, and the navigation hidden.
399. **Analytics dashboard,** behind a new `analytics_view` permission: completions over time, weekly throughput, overdue trend, average review time, and workload by member.
400. **Charts** with `fl_chart`, styled with the tokens: direct labels, solid/dashed/dotted lines instead of hue alone, tooltips, and a "View as table" toggle for accessibility.
401. **Server-side aggregation:** daily rollups by a scheduled Function into `workspaces/{w}/stats/{yyyy-mm-dd}`. The client never scans all tasks.
402. **Personal stats:** completed this week and on-time rate, presented quietly with no gamification.
403. **Export:** filtered tasks as CSV, and a PDF summary through the `pdf` package.
404. **Member workload view:** open tasks per member by status, with a Reassign menu for rebalancing.
405. **Review queue:** everything awaiting the current user's review, with approve and reject (with reason) inline.
406. **Command palette** (⌘K or Ctrl+K, and a search button on mobile):
    - Actions: new task, switch workspace, go to a screen, change theme or language.
    - Fuzzy search over tasks and members.
407. **Keyboard navigation on desktop and web:** `j`/`k` to move, `Enter` to open, `e` to edit, `x` to select, `?` for the shortcuts list.
408. **Shortcuts sheet:** a localized list of every binding.
409. **The URL reflects the view and its filters on web,** so a link reproduces exactly what you see.
410. **Resizable list and detail panes on desktop,** with the widths remembered.
411. **Density setting:** compact or comfortable, using the token variants from step 261.
412. **Saved views in the sidebar** (from step 376).
413. **Empty states for every view and chart:** one sentence and one action.
414. **Performance:** the board and calendar use paginated streams and render only what is visible. Profile with 1,000 tasks at 60 fps.
415. **RTL rules:**
    - Board columns follow reading order.
    - Timeline direction follows reading direction; record the decision in an ADR.
    - Chart axes are mirrored correctly.
416. **Accessibility:**
    - Board cards announce their position ("Card 2 of 5, In review").
    - The calendar grid has proper semantics.
    - Every chart has a text summary.
417. **Goldens for every view** at each breakpoint, in both themes and both directions.
418. **Rollup Function tests** against the emulator, including timezone boundaries.
419. **ARB strings and glossary** for every new view.
420. **Critique and simplify.** Run `/impeccable critique` and `/impeccable distill` on the views, and remove any option or element that doesn't earn its place.

## Phase 17: Collaboration and reach (steps 421–450)

421. **Write the spec and get approval** (brainstorming skill).
422. **Push notifications (FCM):**
    - Set up `firebase_messaging`, an APNs key, and a VAPID key for web.
    - Store device tokens in `users/{uid}/devices/{id}`, owner-only, and remove stale ones.
423. **Ask for push permission at a meaningful moment,** such as the first assignment, after an in-app pre-prompt explaining what they will get.
424. **Sign in with Apple and Google,** with account linking. Apple sign-in is required on iOS once Google is offered.
425. **Send push from a Function** when a notification doc is created. It respects preferences and quiet hours, and localizes in the *recipient's* stored language.
426. **Actions in notifications:**
    - Approve.
    - Reject (opens the app for the reason).
    - Mark done.
    - Inline reply to a comment.
427. **Group notifications by task,** and keep the app icon badge count in sync.
428. **In the foreground,** show an in-app banner instead of a system notification.
429. **Push deep links** open the exact task or comment through typed routes.
430. **Email digests:** a daily or weekly summary sent by a Function through the Trigger Email extension, with localized templates and one-click unsubscribe.
431. **Invite links:**
    - Stored at `invites/{token}` with a role, expiry, maximum uses, and revocation.
    - Signed-out users are taken through sign-up first.
432. **QR code invites** (`qr_flutter`) for joining in person.
433. **Optional domain auto-join:** users with a verified `@company.com` email join with a default role.
434. **Live presence:** show who is viewing a task (Realtime Database `onDisconnect`) as an avatar stack in task detail.
435. **Typing indicator** in comments, using Realtime Database and throttled.
436. **Workspace activity feed** built from the activity entries, with filters.
437. **Edit conflicts:** if the task changes while someone is editing it, show "Updated by X just now — review changes". Merge field by field rather than silently overwriting.
438. **Offline-first sync UI:**
    - A pending glyph on rows with `hasPendingWrites`.
    - A global "N changes waiting to sync".
    - A queue view under Settings → Data.
439. **Offline comments and checklist edits** work optimistically.
440. **Decide what to do with the unused `messages_*` permissions** (`docs/adr/0004-messages.md`). Either build workspace announcements (pinned messages) or remove the permission group from the model, the rules and the UI.
441. **If you build them, add a minimal workspace channel:** text only, mentions, paginated, with moderation by `messages_delete`.
442. **Guest role:** guests see only the tasks assigned to them, enforced in the rules and tested.
443. **Transfer workspace ownership,** with confirmation and an audit entry.
444. **Leave a workspace,** protected by the last-admin rule and the admin count.
445. **Language per person:** content stays in the author's language, the UI follows each person's setting, and pushes and emails are localized for each recipient.
446. **Calendar feed:** a per-user ICS URL (generated by a Function, revocable) for due dates.
447. **Optional outgoing webhooks** per workspace (Slack or Teams) for chosen events.
448. **Abuse protection:** rate limits on invite links, comments and mentions, and report or remove a comment.
449. **Rules and tests** for devices, invite links, presence, messages and guests.
450. **End-to-end test:** join through an invite link, get a push (through a fake FCM sender), open the deep link, reply to a comment.

## Phase 18: Platform extras and an AI assistant (steps 451–480)

451. **Write the spec and get approval** (brainstorming skill). Put every feature in this phase behind Remote Config flags (step 476).
452. **Home-screen widgets** with `home_widget`, using WidgetKit on iOS and Glance on Android:
    - A Today list (3 tasks) and a counter widget.
    - Light and dark.
    - Tapping opens the task.
    - Refreshed by FCM data messages.
453. **Interactive widgets:** check off a task from the widget (iOS App Intents and Android actions).
454. **App shortcuts** (`quick_actions`): New task, Today, Inbox.
455. **Share into TeamTasks** (`receive_sharing_intent`): shared text, a URL or an image becomes a new task draft.
456. **Universal and app links:** host `apple-app-site-association` and `assetlinks.json` on Firebase Hosting so web task URLs open in the app.
457. **Optional voice shortcuts:** "Add task" through Siri and App Intents, and Google Assistant App Actions.
458. **Desktop menu bar** (`PlatformMenuBar`): File, Edit, View, Go and Help with their shortcuts, and an in-sidebar equivalent on Windows and Linux.
459. **Optional desktop quick add:** a tray or menu-bar entry (`tray_manager`) and a global hotkey (`hotkey_manager`).
460. **Desktop windows** (`window_manager`): remember size and position, set a minimum size, and title the window per route.
461. **Desktop and web notifications** through local notifications and the Notifications API.
462. **Web PWA:** installable, an offline shell, and a "New version available — Reload" prompt.
463. **Right-click menus on rows** (`ContextMenuRegion`) for desktop and web, with keyboard equivalents.
464. **Tablets and foldables:** hinge-aware two-pane layouts (`MediaQuery.displayFeatures`), and correct behavior in iPad Split View and Stage Manager.
465. **Platform polish:**
    - The iOS swipe-back gesture still works.
    - Android predictive back (`enableOnBackInvokedCallback`).
    - Edge-to-edge drawing with correct insets.
    - The iOS large-title navigation behavior.
466. **AI assistant spec,** in `docs/adr/0005-ai-assistant.md` (read the `claude-api` skill first):
    - Claude is called **only from Cloud Functions**, so no API key ever ships in the client.
    - Use `claude-sonnet-5-5` for drafting and `claude-opus-5-5` for summaries.
    - Workspaces opt in.
    - Write a data-processing policy.
467. **`aiDraftTask`:** turn a rough sentence, in English or Arabic, into a title, description, checklist and suggested priority. The user reviews everything before saving.
468. **`aiSummarizeTask`:** summarize a long comment thread and its activity into 3 bullets, cached by `lastActivityAt`.
469. **`aiBreakdown`:** suggest checklist items for a task.
470. **AI section in the admin weekly digest:** what shipped, what's stuck, and who is overloaded. It summarizes only; it never ranks people.
471. **Rejection wording help:** suggest constructive phrasing for a rejection reason, which the user always edits and confirms.
472. **Assistant UI:**
    - One "Suggest" ghost button with a sparkle *icon* from the icon set.
    - Streamed output.
    - A permanent "AI-generated — review before saving" label.
    - The paragraph direction is detected automatically.
473. **Guardrails:**
    - Per-user and per-workspace rate limits and a token cap.
    - Task content goes in as clearly delimited data, never as instructions (injection-safe).
    - Task text is never logged.
    - A monthly budget cap with alerts.
474. **AI evals:** 20 English and 20 Arabic fixtures for drafting and breakdown, scored in CI whenever a prompt changes.
475. **Make the AI optional everywhere:** a per-user off switch, and no feature depends on it.
476. **Remote Config flags** for every feature in Phases 15–18, with staged rollout and a kill switch.
477. **"What's new" sheet** once per version: at most 3 items, dismissible, never blocking.
478. **In-app feedback:** a message plus optional screenshot and logs, sent only with consent.
479. **Privacy:**
    - A JSON export of a user's own data, generated by a Function.
    - Update the privacy policy for push, AI and analytics.
    - Update the iOS privacy labels and the Play data-safety form.
480. **Tests:** widget deep links, share-intent parsing, and the AI Functions against a mocked Claude client (including malformed and refused responses).

## Phase 19: Quality bar and launch (steps 481–500)

481. **Run the ui-ux-pro-max Pre-Delivery Checklist on every screen,** at 375 px, in landscape, with reduced motion and the largest text, in dark mode and with safe areas checked. Record results in `docs/design/QA.md`.
482. **Do a final pass on ui-ux-pro-max quick-reference sections 1–3** (accessibility, touch and interaction, performance).
483. **Audit to a high bar.** `/impeccable audit` should score **at least 18/20**, and each flagship screen gets `/impeccable critique`.
484. **Final polish review.** Run `/impeccable polish`, then the `impeccable-finish-reviewer` agent against `BRIEF.md`, and fix every material finding.
485. **Consistency sweep.** Outside `design_system/` there should be zero raw `Color(`, `TextStyle(fontSize:`, literal `EdgeInsets` numbers, or `Icons.` references. Enforce it with a test that scans the sources.
486. **Simplify.** Using flag and usage analytics, remove settings, options and screens nobody uses (`/impeccable distill`).
487. **Performance budgets, enforced in CI by performance tests:**
    - Cold start under 2 s on a mid-range Android phone.
    - 60 fps scrolling the list or board with 1,000 tasks.
    - Web LCP under 2.5 s.
    - APK under 25 MB.
488. **Cost budget:** Firestore and Functions cost per active user per day, with a dashboard and alerts.
489. **Security re-review** of the new Functions, Storage, push, invite links and AI, using `ecc:security-reviewer` and `/claude-security:scan`.
490. **Rules attack tests for every new collection** (comments, attachments, invites, devices, presence, stats, messages).
491. **Localization QA:** a native Arabic speaker reviews the copy, and a pseudo-locale run catches truncation and hard-coded strings.
492. **Accessibility testing with at least 2 screen-reader users.** Fix everything they find.
493. **Usability testing:** 5 users per language perform create, assign, review and find, measuring time on task and errors. Fix the top 5 problems.
494. **Beta:** TestFlight, a Play closed track and a web preview channel. The crash-free rate must be at least 99.5% before general release.
495. **Store listings:** minimal framed screenshots with one sentence each, in English and Arabic, a short preview video, privacy labels and data-safety forms, and the age rating.
496. **A one-page website** (`/impeccable new-work`, Persuade mode) on Firebase Hosting: product shots in the new identity and download links.
497. **Portfolio case study** in `docs/CASE_STUDY.md`: the problem, the before/after screenshots, the design system, an architecture diagram, and the metrics from `docs/BASELINE.md`.
498. **Launch checklist** (`engineering:deploy-checklist`): rules deployed, indexes built, Functions deployed, flags set, dashboards ready, a rollback plan, and on-call notes.
499. **Release v2.0.0** through release-please with a staged rollout (10%, then 50%, then 100%), watching crashes, cost and feedback at each step.
500. **Retro and roadmap.** Compare the results with the baseline, summarize user feedback, and list the next 10 candidates in `docs/ROADMAP.md`. Then go back to step 1's habit: a clean tree, a baseline, and small PRs.

---

## Critical files (most-touched)

- **Data:** `lib/data/repositories/{task,workspace,notification,auth}_repository.dart`
- **Providers:** `lib/data/providers/{task,workspace,repository,auth}_providers.dart`
- **Large screens:** `lib/screens/home/components/task_view.dart`, `lib/screens/tasks/task_detail_screen.dart`, `lib/screens/workspace/workspace_users_screen.dart`, `lib/screens/home/notifications_screen.dart`
- **App shell:** `lib/main.dart`, `lib/router/router.dart`, `lib/ui/core/theme/{app_theme,app_tokens}.dart`
- **New files:** `firestore.rules`, `firestore.indexes.json`, `functions/`, `.github/workflows/ci.yml`
- **Platform config:** `firebase.json`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, iOS and macOS `Runner` config
- **Part II, new:** `lib/ui/core/design_system/{tokens,components}/`, `design-system/teamtasks/{MASTER.md,tokens.json}`, `tool/gen_tokens.dart`, `docs/design/*`, `docs/adr/*`, `functions/src/{notifications,ai,rollups,invites}/`, `storage.rules`
- **Part II, reused:** `.agents/skills/ui-ux-pro-max/scripts/search.py` (design-system search, tokens and checklist), `FirestoreBatchHelper.runChunked` (bulk actions), `AppDurations`/reduced-motion handling (carried into `AppMotion`)

## Verification

- **Saving the guide:** after approval, `docs/IMPROVEMENT_GUIDE.md` exists with all 500 steps numbered in order. Check with `sed -n '/^## Phase 0/,$p' docs/IMPROVEMENT_GUIDE.md | grep -cE '^[0-9]+\. \*\*'`, which should print 500 (the numbered list in Context is excluded).
- **Part II gates:**
  - Phase 11: the `/_design` style guide passes the contrast checks in every theme.
  - Phase 12: the component goldens and the pre-delivery checklist are green.
  - Phase 13: no P0 or P1 from `/impeccable critique`.
  - Phases 15–18: rules tests, end-to-end flows and the AI evals pass.
  - Phase 19: `/impeccable audit` scores at least 18/20, the performance budgets hold, and the beta crash-free rate is at least 99.5%.
- **Each phase** is verified by its own steps:
  - CI is green: format, analyze, test, the generated-code check, and rules tests.
  - Phase 2 is the before/after behavior of each bug test.
  - Phase 7 is the read-count and frame-time comparison against steps 5–6.
  - Phase 8 is the `/impeccable audit` re-score (target ≥16/20).
  - Phase 10 is release builds installing on a real device and passing TestFlight and Play internal review.
