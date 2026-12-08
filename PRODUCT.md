# TeamTasks — Product Context

## Overview
**TeamTasks** is an Arabic-first (native RTL) collaborative workspace and task-management application built with Flutter and Firebase for mobile, web, and desktop teams.

## Target Audience & Core Jobs
- **Team Leads & Workspace Admins**: Create workspaces, define reporting hierarchies (`scheme`), manage granular RBAC permissions (`14` permission flags across workspace, tasks, messages, roles, and people), invite members by email, and review/approve or reject submitted work.
- **Team Members**: Track assigned work (`مهامي`), submit completed tasks up the reporting chain (`assigned -> submitted_for_review -> under_review -> completed / rejected`), follow rejection feedback, and switch seamlessly between multiple workspaces.

## Core UX & Quality Principles
- **Operate Mode Clarity**: Scanability, consistent status/priority coding, clear primary actions, and zero cluttered ornament.
- **Instant & Offline-Resilient**: Warm-start cached data, persistent Firestore snapshots, subtle offline/sync awareness, shimmer skeletons instead of abrupt blank spinners, and bounded timeouts with clear Arabic recovery actions.
- **Accessible & Adaptive**: Native RTL layout, Light & Dark Material 3 themes with WCAG AA contrast, clamped safe text scaling, reduced-motion awareness, keyboard/mouse scrollbars, and responsive layouts (`NavigationBar` `< 720dp` / `NavigationRail` `>= 720dp`, sheet vs popover pickers at `600dp`).
