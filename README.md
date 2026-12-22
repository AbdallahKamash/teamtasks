# TeamTasks

A task manager for small teams where every task is reviewed. Work is assigned,
done, submitted, and approved or sent back by the person the assignee reports
to. Arabic-first, equally at home in English. One Flutter codebase for Android,
iOS and the web, with Firebase Auth and Cloud Firestore behind it.

- [PRODUCT.md](PRODUCT.md) — who it is for and how it is organised
- [DESIGN.md](DESIGN.md) — the design system, in short
- [docs/design/IDENTITY.md](docs/design/IDENTITY.md) — the design identity, in full
- [docs/REDESIGN_PLAN.md](docs/REDESIGN_PLAN.md) — the 25-phase plan this version was built from

| Today | Tasks | A task | Inbox |
| --- | --- | --- | --- |
| ![Today](docs/screens/after/ios-02-today.png) | ![Tasks](docs/screens/after/ios-03-tasks.png) | ![A task](docs/screens/after/ios-04-task.png) | ![Inbox](docs/screens/after/ios-05-inbox.png) |

| Workspace | Settings | Today, Arabic and dark | A task, Arabic and dark |
| --- | --- | --- | --- |
| ![Workspace](docs/screens/after/ios-06-workspace.png) | ![Settings](docs/screens/after/ios-07-settings.png) | ![Today in Arabic, dark](docs/screens/after/ios-08-today-ar-dark.png) | ![A task in Arabic, dark](docs/screens/after/ios-09-task-ar-dark.png) |

Taken on an iPhone simulator against the local demo data. Android screenshots
and the screens before the redesign are in [docs/screens](docs/screens).

## What it does

- **Today** — what needs you now: reviews waiting, work returned to you,
  overdue, due today.
- **Tasks** — mine, assigned by me, done; Arabic-aware search, filters, sort,
  swipe actions, and list with detail side by side on wide screens.
- **A task** — status on its review path, assignee, reviewer, due date,
  priority, a checklist, and a timeline of events and comments. Submit,
  approve (with a ten-minute undo), or reject with a reason.
- **Quick add** — a task with an assignee, a due date and a priority in one
  sheet.
- **Inbox** — invitations answered in place, and notifications across all
  workspaces.
- **Workspaces** — create, switch, edit; members and invitations; custom
  roles, permissions, and who reports to whom.
- **Account** — profile, theme, language, password, and deleting the account.
  On Android also a light or dark home screen icon; iOS swaps its icon by
  itself.
- **Everywhere** — light and dark, right-to-left and left-to-right, text up to
  200%, screen readers, reduced motion, offline use with later sync, and
  phone, tablet and desktop layouts.

## Stack

| | |
| --- | --- |
| Framework | Flutter 3.50 (Dart 3.14) |
| State | Riverpod 3 with code generation |
| Navigation | go_router 18 |
| Backend | Firebase Auth, Cloud Firestore (offline persistence on) |
| Models | freezed, json_serializable |
| Languages | Arabic and English (`flutter gen-l10n`) |
| Fonts | Geist (Latin), IBM Plex Sans Arabic (Arabic) — bundled |

## Run it locally

The app runs against the local Firebase Emulator Suite, with demo data, and
never touches a real project that way.

Prerequisites: Flutter 3.50 or newer, Node 22, Java 21, and the Firebase CLI
(`npm install -g firebase-tools`).

```bash
flutter pub get
```

```bash
tool/emulators.sh
```

```bash
flutter run --dart-define=USE_EMULATORS=true
```

`tool/emulators.sh` starts Auth on 9099 and Firestore on 8080 with the data in
`emulator-seed/`. The demo accounts and their workspaces are defined in
`tool/seed/seed.mjs`; `tool/emulators.sh --seed` rebuilds the data, with due
dates relative to today.

On Android, `flutter run` and the device test open the app through its light
home screen icon. On a device where the dark icon is chosen in Settings, choose
the light one again first, or uninstall the app.

To run against your own Firebase project instead, run `flutterfire configure`,
enable the Email/Password provider and Firestore, and deploy `firestore.rules`
and `firestore.indexes.json`.

## Project layout

```
lib/
  main.dart                 start-up, the app widget
  router/                   routes, redirects, the auth transition
  domain/
    models/                 freezed models
    services/               pure logic: grouping, sorting, search, due dates,
                            permissions, validation
  data/
    converters/             Firestore <-> models
    repositories/           all Firestore and Auth access
    providers/              Riverpod providers over the repositories
    services/               offline cache, connectivity, errors
  ui/
    core/design_system/     tokens, theme, components, brand
    features/
      auth/  shell/  today/  tasks/  notifications/  workspace/  settings/
      design_gallery/       every component, debug builds only
  l10n/                     app_en.arb, app_ar.arb
test/                       unit and widget tests, mirroring lib/
test/rules/                 Firestore security rules tests
integration_test/           the end-to-end journey for a device
tool/                       scripts: emulators, seed, checks
```

Layers depend downwards only: `ui → data → domain`. Views reach data through
providers and view models. `test/architecture_test.dart` enforces this.

## Routes

| Path | Screen |
| --- | --- |
| `/welcome`, `/sign-in`, `/sign-up`, `/forgot-password`, `/verify` | Signed out |
| `/start` | First run: invitations, or create a workspace |
| `/today`, `/tasks?tab=mine\|assigned\|done`, `/inbox`, `/workspace` | The four destinations |
| `/tasks/new`, `/tasks/:id`, `/tasks/:id/edit` | Task form and detail |
| `/workspaces/new`, `/workspaces/:id/edit`, `/workspaces/:id/members`, `/workspaces/:id/roles` | Workspace pages |
| `/settings`, `/settings/profile`, `/settings/password`, `/settings/delete-account` | Account |

Deep links are kept across sign-in and email verification.

## Data and security

Firestore holds `users`, `workspaces` (with `members`), `tasks` (with
`activity`), `notifications`, `pending_assignments`, and two lookup
collections. The rules in `firestore.rules` enforce the product's rules on the
server: who may submit, approve, reject or undo; what each role may change;
that nobody raises their own permissions. `docs/firebase/` describes the
listeners the app opens and what a rules deploy changes.

## Checks

```bash
flutter analyze
```

```bash
flutter test
```

```bash
cd test/rules && npm ci && npm test
```

```bash
tool/check_generated.sh
```

```bash
tool/format_check.sh
```

The end-to-end journey runs on one emulator or simulator, with
`tool/emulators.sh` running:

```bash
tool/integration_test.sh emulator-5554
```

Golden images of every component and of the main screens are in
`test/goldens/images/`, in English light and Arabic dark. They are compared on
macOS only, because text is not drawn alike on every system. After an intended
change to how something looks, remake them and review the difference:

```bash
flutter test --update-goldens --tags golden
```

There is no CI: these checks are run locally before a change is merged.

## Code generation

After changing an annotated model or provider, or an `.arb` file:

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter gen-l10n
```

Generated files are committed.

## License

Copyright © 2025–2026 Abdallah Kamash. **All rights reserved.**

This code is not open source. You may not use, copy, modify or distribute any
part of it without written permission from me. See [LICENSE](LICENSE).

## Author

**Abdallah Kamash** — [@AbdallahKamash](https://github.com/AbdallahKamash)
