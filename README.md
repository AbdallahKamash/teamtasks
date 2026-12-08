<p align="center">
  <h1 align="center">🚀 TeamTasks</h1>
  <p align="center">
    <strong>A collaborative workspace & task management app built with Flutter and Firebase</strong>
  </p>
  <p align="center">
    <a href="#features">Features</a> •
    <a href="#tech-stack">Tech Stack</a> •
    <a href="#architecture">Architecture</a> •
    <a href="#getting-started">Getting Started</a> •
    <a href="#project-structure">Project Structure</a> •
    <a href="#data-models">Data Models</a>
  </p>
</p>

---

## 📋 Overview

**TeamTasks** is a cross-platform mobile application that empowers teams to collaborate efficiently through shared workspaces, task assignment workflows, role-based permissions, and real-time notifications. Designed with an Arabic-first UI (RTL layout), it provides a seamless experience for creating workspaces, managing team members, assigning and reviewing tasks, and tracking progress — all in real-time.

> **Status:** 🟡 Active Development — Core features are fully implemented. Additional polish and features are being added.

---

## ✨ Features

### 🔐 Authentication
- **Email & Password** sign-up and sign-in via Firebase Auth
- **Email Verification** — users must verify their email before accessing the app
- **Forgot Password** — password reset flow via email
- **User Profiles** — display name, profile picture, and date of birth
- **Profile Editing** — update display name, avatar, and personal info

### 🏢 Workspaces
- **Create Workspaces** — custom name, description, color, and logo
- **Edit & Delete Workspaces** — full CRUD with cascading cleanup
- **Workspace Swapper** — animated overlay dropdown to quickly switch between workspaces
- **Workspace Color Coding** — each workspace has a unique color identifier
- **Workspace Scheme** — customizable workspace configuration and role structure

### 👥 Team & Member Management
- **Invite by Email** — send pending assignment invitations to users
- **Accept / Reject Invitations** — users receive and act on workspace invitations
- **Pending Assignment Tracking** — real-time stream of pending invitations
- **Remove Members** — workspace admins can remove team members
- **Role Assignment** — assign and change roles for workspace members

### 🛡️ Role-Based Access Control (RBAC)
- **Granular Permissions** — 14 individual permissions across 5 categories:
  - **Workspace** — edit, delete
  - **Tasks** — add, edit, delete
  - **Messages** — add, edit, delete
  - **Roles** — add, edit, delete
  - **People** — add, edit, delete
- **Custom Roles** — create unlimited roles with any permission combination
- **Default Admin Role** — auto-created with full permissions on workspace creation
- **Admin Detection** — `isAdmin` computed property checks for all-permissions
- **Permission-Gated UI** — UI elements conditionally render based on user permissions

### ✅ Task Management
- **Create Tasks** — title, description, type (normal / suggestion / urgent / very urgent), and assignee
- **Task Types** with priority color coding:
  - 🟢 Normal
  - 🔵 Suggestion
  - 🟠 Urgent
  - 🔴 Very Urgent
- **Task Lifecycle** — full workflow with status tracking:
  - `assigned` → `submitted_for_review` → `under_review` → `completed` / `rejected`
- **Submit for Review** — workers submit completed tasks to a reviewer
- **Approve / Reject Tasks** — reviewers approve or reject with reasons
- **Reassign Tasks** — reassign tasks to different team members
- **Delete Tasks** — remove tasks with confirmation dialog
- **Task Metadata** — tracks submission timestamps, rejection reasons, reviewer info, and completion dates

### 📬 Notifications
- **Real-Time Notifications** — powered by Firestore real-time streams
- **Notification Types:**
  - `task_assigned` — when a new task is assigned
  - `task_submitted` — when a task is submitted for review
  - `task_approved` — when a task is completed
  - `task_rejected` — when a submitted task is rejected
- **Notification Badge** — animated icon with unread indicator on the app bar
- **Notification Detail Screen** — drill into individual notifications and pending assignments

### 📊 Dashboard Views
- **My Tasks** — tasks where the current user is the worker
- **Assigned Tasks** — tasks created by / assigned to the current user
- **Task History** — completed tasks (deduplicated across created & assigned)
- **Workspace Settings** — workspace configuration panel (permission-gated)

### 🎨 UI / UX
- **Arabic-First RTL Layout** — native right-to-left typography and card layout without directional overrides
- **Light & Dark Material 3 Themes** — accessible WCAG AA color contrast tokens with system, light, and dark theme switching
- **Adaptive Navigation** — `StatefulShellRoute` tabs switching automatically between `NavigationBar` (< 720dp) and `NavigationRail` (>= 720dp)
- **Custom Typography** — Alexandria variable font family
- **Smooth Page Transitions & Motion Safety** — platform-aware GoRouter transitions honoring `MediaQuery.disableAnimationsOf`
- **Workspace Swapper Animation** — keyboard- and back-safe overlay dropdown
- **Marquee Text** — ambient-direction, text-scaler-aware scrolling text for long workspace names
- **Deep-Link Safe Routes** — parameterized ID routes (`/tasks/:taskId`, `/workspace/:workspaceId/members`, etc.) backed by stream loaders

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | [Flutter](https://flutter.dev) (Dart SDK ^3.10.4) |
| **State Management** | [Riverpod](https://riverpod.dev) v3 (`flutter_riverpod`, `hooks_riverpod`, `riverpod_annotation`) |
| **Code Generation** | [Freezed](https://pub.dev/packages/freezed) + [JSON Serializable](https://pub.dev/packages/json_serializable) + [Riverpod Generator](https://pub.dev/packages/riverpod_generator) |
| **Routing** | [GoRouter](https://pub.dev/packages/go_router) v17 with custom slide transitions |
| **Backend** | [Firebase](https://firebase.google.com) (Auth, Cloud Firestore) |
| **Reactive Streams** | [RxDart](https://pub.dev/packages/rxdart) (`switchMap`, `combineLatest`) |
| **Local Storage** | [SharedPreferences](https://pub.dev/packages/shared_preferences) |
| **UI Utilities** | [flutter_colorpicker](https://pub.dev/packages/flutter_colorpicker), [intl](https://pub.dev/packages/intl) |
| **Platforms** | Android, iOS, macOS, Web |

---

## 🏗️ Architecture

TeamTasks follows a **clean MVVM** architecture organized across `data/`, `domain/`, and `ui/` layers:

```
┌───────────────────────────────────────────┐
│                 UI Layer                  │
│  (Screens, Core Widgets, Theme Tokens)    │
├───────────────────────────────────────────┤
│              ViewModel Layer              │
│  (Riverpod Feature Notifiers & UI State)  │
├───────────────────────────────────────────┤
│               Domain Layer                │
│  (Enums, HierarchyService, Validation)    │
├───────────────────────────────────────────┤
│                Data Layer                 │
│  (Repositories, Riverpod Stream Providers)│
├───────────────────────────────────────────┤
│          Firebase Services                │
│  (Firebase Auth, Cloud Firestore)         │
└───────────────────────────────────────────┘
```

### Key Patterns
- **MVVM Separation** — screens stay lean and declarative while Riverpod `@riverpod` ViewModels own validation, busy flags, and mutations
- **Split Repositories & Batching** — `AuthRepository`, `WorkspaceRepository`, `TaskRepository`, and `NotificationRepository` with atomic multi-collection commits
- **Cycle-Safe Hierarchy** — `HierarchyService` handles arbitrary N-node role graphs with visited-set loop prevention
- **GoRouter + `StatefulShellRoute`** — persistent multi-tab shell with parameterized deep links and unsaved-changes route guards
- **Permission-Gated UI** — widgets observe `currentUserPermissionsProvider` to enforce workspace/role/member RBAC dynamically

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** — ^3.10.4 ([Installation Guide](https://docs.flutter.dev/get-started/install))
- **Dart SDK** — Included with Flutter
- **Firebase CLI** — For project configuration ([Install Firebase CLI](https://firebase.google.com/docs/cli))
- **A Firebase Project** — With Authentication and Cloud Firestore enabled

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/AbdallahKamash/teamtasks.git
   cd teamtasks
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**

   This project uses the FlutterFire CLI for Firebase configuration. You need to set up your own Firebase project:

   ```bash
   # Install FlutterFire CLI (if not already installed)
   dart pub global activate flutterfire_cli

   # Configure Firebase for your project
   flutterfire configure
   ```

   > **Note:** The `firebase_options.dart` file is gitignored. You must generate your own by running the command above.

4. **Enable Firebase Services:**
   - Go to the [Firebase Console](https://console.firebase.google.com)
   - Enable **Authentication** → Email/Password provider
   - Enable **Cloud Firestore** and set up security rules

5. **Run code generation:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

6. **Run the app:**
   ```bash
   flutter run
   ```

### Firestore Data Structure

```
├── users/
│   └── {uid}
│       ├── email: String
│       ├── displayName: String
│       ├── pfp: String
│       ├── dob: Timestamp
│       └── createdAt: Timestamp
│
├── workspaces/
│   └── {workspaceId}
│       ├── name: String
│       ├── color: String (hex)
│       ├── description: String?
│       ├── logoUrl: String?
│       ├── roles: Map<roleId, roleName>
│       ├── scheme: Map?
│       ├── rolePermissions: Map<roleId, Map<permKey, bool>>
│       ├── createdAt: DateTime
│       └── members/ (subcollection)
│           └── {uid}
│               ├── uid: String
│               ├── email: String
│               ├── displayName: String
│               ├── roleId: String?
│               ├── pfp: String?
│               └── joinedAt: DateTime
│
├── users_workspaces/
│   └── {uid}
│       └── workspaces: [{ workspaceId: String }]
│
├── tasks/
│   └── {taskId}
│       ├── workspaceId: String
│       ├── title: String
│       ├── description: String
│       ├── type: "normal" | "suggestion" | "urgent" | "very_urgent"
│       ├── assigneeId: String?
│       ├── workerId: String?
│       ├── creatorId: String
│       ├── status: "assigned" | "submitted_for_review" | "under_review" | "completed" | "rejected"
│       ├── meta: Map? (comments, reasons, timestamps)
│       └── createdAt: DateTime
│
├── pending_assignments/
│   └── {assignmentId}
│       ├── workspaceId: String
│       ├── inviterName: String
│       ├── inviterId: String
│       ├── roleId: String
│       ├── email: String
│       ├── inviteeId: String?
│       └── createdAt: DateTime
│
└── notifications/
    └── {notificationId}
        ├── userId: String
        ├── workspaceId: String
        ├── title: String
        ├── body: String
        ├── type: "task_assigned" | "task_submitted" | "task_approved" | "task_rejected"
        ├── relatedId: String?
        ├── createdAt: Timestamp
        └── isRead: bool
```

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point, Firebase init, Light/Dark M3 theme
├── firebase_options.dart              # Auto-generated Firebase config (gitignored)
│
├── auth/
│   └── auth_errors.dart               # Localized Firebase Auth & Firestore error mapping
│
├── data/
│   ├── repositories/                  # Auth, Workspace, Task, Notification repositories
│   ├── providers/                     # Riverpod repository & reactive stream providers
│   └── services/                      # Chunked Firestore batch commit helper
│
├── domain/
│   ├── models/                        # Typed TaskPriority, TaskStatus, NotificationType enums
│   └── services/                      # HierarchyService & ValidationService
│
├── models/                            # Freezed & Firestore data models
│
├── router/                            # Navigation (`AppRoutes`, `StatefulShellRoute`, loaders)
│
├── ui/
│   ├── core/                          # Design tokens, Light/Dark AppTheme, shared widgets
│   └── features/                      # Feature MVVM ViewModels & shared feature widgets
│
├── components/                        # Shared navigation/shell & form/toast/dialog widgets
└── screens/                           # Feature Views wired to MVVM ViewModels
```

---

## 📦 Data Models

| Model | Type | Description |
|---|---|---|
| `UserModel` | Freezed | Firebase Auth user with profile fields (uid, email, displayName, pfp, dob) |
| `WorkspaceModel` | Freezed | Workspace with name, color, description, logo, roles, and scheme |
| `WorkspaceMemberModel` | Freezed | User within a workspace context (uid, email, displayName, roleId, joinedAt) |
| `TaskModel` | Manual | Task with full lifecycle (type, status, assignee, creator, meta) |
| `AppNotificationModel` | Manual | In-app notification with type, read status, and related entity |
| `PendingAssignmentModel` | Freezed | Workspace invitation (inviter, invitee email, roleId) |
| `Permissions` | Manual | Nested RBAC model with 5 permission categories and 14 individual permissions |

---

## 🗺️ Routes

| Path | Screen | Auth Required | Description |
|---|---|---|---|
| `/` | `LaunchScreen` | ❌ | Splash screen |
| `/auth` | `AuthScreen` | ❌ | Login / Sign-up |
| `/verify` | `VerifyEmailScreen` | ✅ | Email verification |
| `/forgot-password` | `ForgotPasswordScreen` | ❌ | Password reset |
| `/home` | `MainPage` | ✅ | Main dashboard with tab navigation |
| `/settings` | `SettingsScreen` | ✅ | App settings |
| `/edit-profile` | `EditProfileScreen` | ✅ | Edit user profile |
| `/add-workspace` | `AddWorkspaceScreen` | ✅ | Create workspace |
| `/edit-workspace` | `EditWorkspaceScreen` | ✅ | Edit workspace (extra: WorkspaceModel) |
| `/edit-workspace-scheme` | `EditWorkspaceSchemeScreen` | ✅ | Configure roles & permissions |
| `/workspace-users` | `WorkspaceUsersScreen` | ✅ | Manage members (extra: workspaceId) |
| `/notifications` | `NotificationsScreen` | ✅ | Notifications & invitations |
| `/notification-detail` | `NotificationDetailScreen` | ✅ | Invitation detail (extra: PendingAssignmentModel) |
| `/add-task` | `AddTaskScreen` | ✅ | Create / edit task (extra: TaskModel?) |
| `/task-detail` | `TaskDetailScreen` | ✅ | Task detail & actions (extra: TaskModel) |

---

## 🔧 Development

### Code Generation

This project uses `build_runner` for code generation (Freezed, JSON Serializable, Riverpod Generator). After modifying any annotated file, run:

```bash
# One-time build
dart run build_runner build --delete-conflicting-outputs

# Watch mode (auto-rebuild on save)
dart run build_runner watch --delete-conflicting-outputs
```

### Static Analysis

```bash
flutter analyze
```

### Running on Specific Platforms

```bash
# iOS Simulator
flutter run -d ios

# Android Emulator
flutter run -d android

# macOS Desktop
flutter run -d macos

# Web (Chrome)
flutter run -d chrome
```

---

## 📄 License

This project is currently unlicensed and is part of a personal portfolio. All rights reserved.

---

## 👤 Author

**Abdallah Kamash**

- GitHub: [@AbdallahKamash](https://github.com/AbdallahKamash)

---

<p align="center">
  Built with ❤️ using Flutter & Firebase
</p>
