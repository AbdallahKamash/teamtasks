# TeamTasks — Baseline (Phase 0)

Measured on 2026-12-14 on branch `improve/phase-0-baseline` with Flutter 3.50.1 (stable), before any improvement work. Every later phase is compared against these numbers. Step 250 publishes the final before/after table here.

## Code quality (guide step 4)

| Metric | Value | How measured |
|---|---|---|
| Tests | **93 / 93 passing** (about 56 s) | `flutter test --coverage` |
| Line coverage | **52.5%** (3,604 / 6,870 lines) | `coverage/lcov.info`, excluding `*.g.dart`, `*.freezed.dart`, `app_localizations*` and `firebase_options` |
| Analyzer issues | **0** | `flutter analyze` (default `flutter_lints` only) |
| Issues under the stricter Phase 1 lint set | 165 | dry run with strict modes and the extra lints (see guide steps 19–23) |
| Unformatted files | **73 of 154** | `dart format --output=none lib test` |
| ARB key parity (en / ar) | 425 / 425 | `lib/l10n/app_en.arb`, `app_ar.arb` |
| Impeccable native audit | **11 / 20** ("Acceptable") | `/impeccable audit` |
| Packages behind their constraints | 11 | `flutter pub get` |

Untested or barely tested areas (under 35% coverage or never imported by a test): `task_repository` 0%, `home_shell_view_model` 0%, `auth_providers` 0%, `router.dart` 3%, `workspace_repository` 4.8%, `workspace_providers` 7.1%. The full list is in the guide, Phase 9.

## Build size (guide step 5)

Not built during Phase 0 (builds were skipped on request). Run both commands once and fill in the sizes before Phase 7 starts.

| Artifact | Size | Command |
|---|---|---|
| Web release (`build/web`) | _not measured yet_ | `flutter build web --release` |
| Android release APK | _not measured yet_ | `flutter build apk --release --analyze-size` |
| Font assets | about 3.3 MB (18 Poppins TTFs plus Alexandria) | `assets/fonts/` |

## Firestore reads per session (guide step 6): you fill this in

The Firebase console's usage numbers can only be read by the project owner, so this table needs you.

1. In the Firebase console, open project `team-tasks-203`, then **Firestore → Usage**. Note the current read count, or use a fresh hour.
2. Run this session on a phone build signed in with a test account:
   1. Cold start the app and wait for the task list.
   2. Switch workspace twice.
   3. Open 3 tasks.
   4. Open Notifications.
3. Wait for usage to update (it can take a few minutes) and note the difference.

| Session | Reads | Date | Notes |
|---|---|---|---|
| Scripted session above | _fill in_ | | |
| Cold start only | _fill in_ | | |

Phase 7 (steps 156–168) is measured against this.

## Screenshots (guide step 7)

Not captured during Phase 0, because builds were skipped. Capture every screen, signed-out and signed-in (Home tabs, Task detail, Add task, Notifications, Workspace users, Roles and scheme, Settings, Edit profile) in light and dark, English and Arabic, at phone and ≥900dp widths, into `docs/screens/before/`. Signed-in screens need a real account on the production Firebase project.
