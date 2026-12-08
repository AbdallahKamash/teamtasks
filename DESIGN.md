# TeamTasks — Design System

## Mode & Visual Direction
- **Impeccable Surface Mode**: **Operate** (task lists, workspace switching, forms, notifications, RBAC configuration, settings).
- **Directionality & Typography**: Native RTL (`TextDirection.rtl`) using the **Alexandria** variable font family across all Material text roles.

## Color & Semantic Tokens
- **Brand Primary**: `#7C3AED` (Light) / `#A78BFA` (Dark)
- **Surfaces**:
  - Light: Canvas `#F5F5F7`, Elevated Card `#FFFFFF`, Subtle Container `#EEEEF2`, Border `#E0E2E7`
  - Dark: Canvas `#111217`, Elevated Card `#1B1D24`, Subtle Container `#252832`, Border `#313543`
- **Muted Copy**: `#565961` (Light) / `#B3B7C4` (Dark) — WCAG AA `>= 4.5:1` contrast.
- **Semantic Accents (`AppSemanticColors`)**:
  - `success`, `warning`, `info`, `danger`
  - Priority hues: `priorityNormal`, `prioritySuggestion`, `priorityUrgent`, `priorityVeryUrgent`

## Shape, Spacing & Elevation
- **Spacing Rhythm (`AppSpacing`)**: `4, 8, 12, 16, 24, 32, 48` dp (`xxs` through `xxl`).
- **Corner Radii (`AppRadii`)**: `8` (`sm`), `12` (`md`), `16` (`lg`), `24` (`xl`), `999` (`pill`).
- **Elevation Discipline**: Cards use crisp `1px` `borderSubtle` outlines with `elevation: 0` (avoid stacking border + wide shadow). Overlays (sheets, popovers, dialogs) use distinct surface elevation + subtle soft shadow.

## Interactive & Motion Contracts
- **Motion Durations (`AppDurations`)**: `150ms` (`fast`), `250ms` (`medium`), `360ms` (`slow`), always bypassing or snapping cleanly when `MediaQuery.disableAnimationsOf(context)` is true.
- **Browser & System Surfaces**: Theme-matched `textSelectionTheme`, app-wide vertical `Scrollbar` styling, rounded bottom sheets with drag handles, clamped `textScaler` (`0.85`–`1.35`), and friendly Arabic `ErrorWidget.builder` fallback.
