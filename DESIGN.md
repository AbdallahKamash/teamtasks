# TeamTasks — Design

The design identity is called **Mistara** (مسطرة, "ruler"). Its full
statement, with the reasoning behind each decision, is in
[docs/design/IDENTITY.md](docs/design/IDENTITY.md). This page is the short
reference for people writing screens.

## The idea in one paragraph

Paper and ink, a ruler, and one red hand. Surfaces are near-white or
near-black, content sits flush with the start edge on hairline rules instead of
cards, and primary actions are ink. A single vermilion signal marks what needs
a person now — overdue, rejected, very urgent, unread, an error, a destructive
action — and nothing else is red.

## Where things live

| What | Where |
| --- | --- |
| Tokens (colour, type, space, shape, motion, icons, breakpoints) | `lib/ui/core/design_system/tokens/` |
| Theme built from the tokens | `lib/ui/core/design_system/theme/app_theme.dart` |
| Components (`TT*`, glyphs, chips, layout) | `lib/ui/core/design_system/components/` |
| Mark and wordmark | `lib/ui/core/design_system/brand/` |
| Live gallery of every component (debug builds) | `/_design`, from Settings › About |

Screens use tokens and `TT*` components only. `test/architecture_test.dart`
fails the build for a literal colour, a literal font size, an untranslated
string or a direct `DateTime.now()` in feature code.

## Tokens

**Colour** — read through `context.colors`.

| Role | Light | Dark |
| --- | --- | --- |
| `canvas` | `#FBFBF9` | `#0E0E0D` |
| `surface` | `#FFFFFF` | `#181817` |
| `surfaceSunken` | `#F2F2EE` | `#212120` |
| `line` (dividers) | `#E3E3DE` | `#2B2B28` |
| `lineStrong` (control borders, 3:1) | `#92928A` | `#5F5F59` |
| `textPrimary` | `#111110` | `#F4F4F0` |
| `textSecondary` | `#55554F` | `#B8B8B0` |
| `textTertiary` | `#6F6F68` | `#93938B` |
| `signal` / `signalText` | `#D7331A` / `#C22D16` | `#FF6A4D` / `#FF7D63` |
| `positive` | `#1E7A46` | `#5BD08A` |
| `caution` | `#8A5200` | `#F2B84B` |

A workspace's own colour appears in one place only: its square plate.

**Type** — read through `context.type`: `display`, `title`, `heading`, `body`,
`bodyStrong`, `label`, `caption`, and `.tabular` for figures. Geist for Latin
text, IBM Plex Sans Arabic for Arabic (set one point larger). Text scales with the system
setting up to 200%.

**Space** — `AppSpace.x1` to `x14`: 4, 8, 12, 16, 20, 24, 32, 40, 56.

**Shape** — `AppShape`: controls 6, containers 10, sheets 16, pills.

**Motion** — `AppMotion`: `fast` 120 ms, `base` 200 ms, `slow` 320 ms; exits
are faster than enters; `AppMotion.resolve` collapses everything to a short
fade when the system asks for less motion.

**Layout** — `AppBreakpoints`: compact below 600 dp (bottom bar), medium from
600 (rail), expanded from 840 (sidebar, list and detail side by side when both
fit), large from 1200. Content is capped at 1200 dp, reading pages at 720 dp.

**Icons** — Material outlined, through `AppIcons` only.

## Signature elements

- **Dial glyph** (`StatusGlyph`) — a task's status as a filling dial: empty,
  quarter, half, full with a check; a struck circle in the signal colour for
  rejected.
- **Review chain** (`ReviewChain`) — the path a task takes from assignee to
  reviewer to done, drawn as stops on a line. The same drawing shows who
  reports to whom in Roles.
- **Tick mark** (`PriorityMark`) — priority as one to four ticks; only "very
  urgent" uses the signal colour.
- **Index numerals** — large tabular figures, zero-padded, flush start
  (Today, Workspace).
- **Workspace plate** (`WorkspacePlate`) — a square with the workspace's
  initial on its colour.

## Rules for a new screen

1. Start from `ShellScreen` (a tab) or `TTTopBar.small` + `TTPage` (a pushed
   page). Use `TTPage(reading: true)` for forms and documents.
2. Align to the start edge. Separate with space and hairlines, not boxes.
3. One primary action per screen, in ink. Destructive actions are the only red
   buttons and always confirm.
4. Give every async surface its four states: skeleton, content, empty, error
   with retry. An error must never look like "nothing here".
5. Use `start`/`end`, never `left`/`right`. Isolate emails, numbers and times
   as left-to-right inside Arabic text.
6. Every string goes in both `lib/l10n/app_en.arb` and `app_ar.arb`.
7. Check Arabic at 200% text on a 360 dp phone, and both themes.
8. Targets are at least 48 dp; nothing is conveyed by colour alone.
