# Mistara — the TeamTasks design identity

Mistara (مسطرة, "ruler") is the visual and interaction system of TeamTasks. This file is the source of truth for it. `DESIGN.md` summarises it; the tokens in `lib/ui/core/design_system/tokens/` implement it.

## The idea: the red hand

A Swiss railway clock is a white dial, black ticks and one red second hand. Nothing on it is decorative, and the only colour on it is the thing that moves.

TeamTasks is built the same way. The app is **paper and ink**. There is **one signal colour, vermilion, and it only ever points at something that needs you**: an overdue task, a rejected submission, an unread item, a destructive action, an error. If nothing needs you, the screen has no red on it.

Everything else follows from that:

- **Type carries hierarchy.** Size and weight separate levels. Colour never does.
- **Rules, not boxes.** Content sits on the page separated by hairlines, as on a ruled sheet. Cards are rare.
- **Flush to the start edge.** Titles, rows and actions align to one start margin (right in Arabic, left in English). Nothing is centred except a truly empty screen.
- **Shape means state.** Status and priority are drawn as geometry, so they read without colour and in any language.
- **One accent per row.** A row may contain at most one signal-coloured element.

## Signature elements

These five things make a screenshot recognisable as TeamTasks. Use them consistently and do not invent a sixth.

1. **Dial glyph (status).** A 16 dp ring that fills like a clock face.

   | Status | Glyph | Colour |
   |---|---|---|
   | assigned | empty ring | ink |
   | submitted for review | quarter filled | ink |
   | under review | half filled | ink |
   | completed | fully filled, with a paper tick | ink |
   | rejected | ring with a diagonal stroke | signal |

   The fill sweeps clockwise from 12 o'clock in both LTR and RTL: a clock does not mirror.

   **The chain.** On task detail, the dial glyphs for the task's stops (assigned to the worker, submitted, reviewed by the manager role, completed) sit on one hairline in reading order, with the current stop filled and the person responsible named under it. This is the product's reporting line, drawn. It is the only place the glyphs appear in a sequence.

2. **Tick mark (priority).** One to four vertical ticks of rising height, like the marks on a ruler. `normal` 1, `suggestion` 2, `urgent` 3, `veryUrgent` 4. Unfilled ticks are drawn in the line colour so the mark keeps a constant width. Only `veryUrgent` is drawn in signal.

3. **The signal.** Vermilion. Reserved for: overdue, rejected, very urgent, unread, error, destructive. Never used for a primary button, a selected tab, a link or decoration.

4. **Index numerals.** Counts and dates are set in tabular figures and aligned to the end edge of their row. The Today screen opens with large numerals ("03 overdue").

5. **Workspace plate.** A workspace is identified by a square monogram plate in the colour its admin chose. It is the only other saturated colour allowed on screen, and it is confined to the plate (28–40 dp) and never tints text or surfaces.

## Colour

Primary actions are **ink on paper** (a solid ink button with paper text), and paper on ink in the dark theme. There is no brand-coloured button.

### Light

| Token | Hex | Use |
|---|---|---|
| `canvas` | `#FBFBF9` | Screen background |
| `surface` | `#FFFFFF` | Sheets, dialogs, menus, the rare card |
| `surfaceSunken` | `#F2F2EE` | Fields, chips, skeleton base, pressed rows |
| `line` | `#E3E3DE` | Hairline rules and resting borders |
| `lineStrong` | `#92928A` | Control borders, unfilled ticks |
| `textPrimary` (ink) | `#111110` | Titles, body, icons that act |
| `textSecondary` | `#55554F` | Supporting text |
| `textTertiary` | `#6F6F68` | Metadata, placeholders |
| `signal` | `#D7331A` | Signal fills and strokes |
| `signalText` | `#C22D16` | Signal-coloured text on canvas |
| `signalSubtle` | `#FCECE8` | Signal banner background |
| `onSignal` | `#FFFFFF` | Text on a signal fill |
| `positive` | `#1E7A46` | "Approved", "saved", online |
| `positiveSubtle` | `#E7F4EC` | Positive banner background |
| `caution` | `#8A5200` | "Due soon", offline, warnings (text) |
| `cautionSubtle` | `#FBF1DC` | Caution banner background |
| `focus` | `#111110` | 2 dp focus ring, offset 2 dp |
| `scrim` | `#111110` at 40% | Behind sheets and dialogs |

### Dark

Designed on its own, not inverted: depth comes from lighter surfaces, never from shadow.

| Token | Hex |
|---|---|
| `canvas` | `#0E0E0D` |
| `surface` | `#181817` |
| `surfaceSunken` | `#212120` |
| `line` | `#2B2B28` |
| `lineStrong` | `#5F5F59` |
| `textPrimary` | `#F4F4F0` |
| `textSecondary` | `#B8B8B0` |
| `textTertiary` | `#93938B` |
| `signal` | `#FF6A4D` |
| `signalText` | `#FF7D63` |
| `signalSubtle` | `#34140D` |
| `onSignal` | `#1A0703` |
| `positive` | `#5BD08A` |
| `positiveSubtle` | `#10281A` |
| `caution` | `#F2B84B` |
| `cautionSubtle` | `#2D2208` |
| `focus` | `#F4F4F0` |
| `scrim` | `#000000` at 60% |

### Contrast rules (enforced by a unit test)

- Every text token on `canvas`, `surface` and `surfaceSunken`: at least 4.5:1.
- `signalText`, `positive` and `caution` on their own `*Subtle` background: at least 4.5:1.
- `lineStrong` and every glyph stroke on `canvas`: at least 3:1.
- `onSignal` on `signal`: at least 4.5:1.

If a value above fails the test, darken (light theme) or lighten (dark theme) it in the smallest step that passes, and update this table.

## Type

| Script | Family | Notes |
|---|---|---|
| Latin | Geist (variable) | Bundled |
| Arabic | IBM Plex Sans Arabic (four weights) | Bundled |

Seven roles. Arabic is set one point larger with a line height of 1.6, because Arabic letterforms need the room.

| Role | Size / line | Weight | Use |
|---|---|---|---|
| `display` | 32 / 40 | 700 | Screen titles when expanded, Today numerals |
| `title` | 22 / 28 | 600 | Sheet and dialog titles, collapsed screen titles |
| `heading` | 17 / 24 | 600 | Section headings, task titles in detail |
| `body` | 15 / 22 | 400 | Running text, row titles |
| `bodyStrong` | 15 / 22 | 600 | Emphasis, button labels |
| `label` | 13 / 18 | 500 | Field labels, chips, metadata |
| `caption` | 12 / 16 | 500 | Timestamps, counters, helper text |

- Counts, dates and times use tabular figures (`FontFeature.tabularFigures()`).
- Latin display and title use −0.4 letter spacing. Arabic never uses letter spacing.
- No all-caps anywhere: it has no Arabic equivalent, so the two languages would diverge.
- System text scaling is honoured up to 200%. Layouts reflow; nothing is clamped below 2.0.

## Space, grid and shape

- **Spacing:** 4, 8, 12, 16, 20, 24, 32, 40, 56.
- **Margins:** 20 dp start and end on compact widths, 24 on medium, 32 on expanded and wider.
- **Breakpoints:** compact `< 600`, medium `600–839`, expanded `840–1199`, large `≥ 1200` (content capped at 1200; reading surfaces capped at 720).
- **Radius:** 6 for controls, 10 for containers, 16 for the top of sheets and for dialogs. Pills only for avatars, counters and the switch.
- **Elevation:** none at rest. Overlays get a single soft shadow plus the scrim.
- **Rows:** 56 dp (one line) and 72 dp (two lines). Touch targets are at least 48 × 48 dp.

## Icons

Material outlined icons, reached only through the `AppIcons` class so the family can be swapped in one file, at 16, 20 and 24 dp. The filled variant is used only for the selected navigation destination. Icons that imply direction (arrows, chevrons) mirror in RTL; checks, clocks and the dial glyph do not.

## Motion

Motion is allowed for three reasons only: a state changed, something moved from one place to another, or the app is acknowledging a touch.

| Token | Value | Use |
|---|---|---|
| `fast` | 120 ms | Press, toggle |
| `base` | 200 ms | Enter, list insert, sheet, status glyph change |
| `slow` | 320 ms | Screen-level transition |

Exits run at `fast`. Curves: `standard` (easeInOutCubicEmphasized), `enter` (easeOutCubic), `exit` (easeInCubic). When the system asks for reduced motion, every transition becomes a 120 ms fade or an instant change.

## Voice

Short and verb-first. No exclamation marks, no "please", no "oops". An error says what happened and what to do next. Arabic and English are written separately, not translated word for word.

## What Mistara never does

Gradients, glows, resting shadows, glass, tinted icon tiles, decorative illustrations, emoji as icons, coloured side-stripes on cards, centred app-bar titles, and more than one signal element in a row.
