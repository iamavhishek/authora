# Authora design language

Rules for every screen. UI-only: no change to storage, crypto, file formats or
l10n keys' meaning (the app is in Play Store closed testing).

## Principles
1. **Calm and quiet.** Codes are the hero; chrome stays muted. One accent color.
2. **One way to do each thing.** One tile, one section header, one dialog, one
   sheet. No screen builds its own variant.
3. **Grouped, never a flat list.** Related actions sit in a titled group.
   Destructive actions are last and separated.
4. **Readable first.** Body 14 px minimum, titles never wrap on a 360 dp phone
   unless the text is long. Touch targets 48 dp minimum.
5. **Honest states.** Loading, empty, error and disabled states look the same
   everywhere.

## Tokens (`lib/ui/core/design/design_tokens.dart`)
| Token | Value |
|---|---|
| Spacing | 4 · 8 · 12 · 16 · 24 · 32 (`AppSpace.xs…xxl`) |
| Screen gutter | 16 |
| Group gap (between sections) | 24 |
| Radius | control 12 · card 16 · sheet 24 · pill 999 (`AppRadius`) |
| Icon badge | 40×40, radius 12, tint = accent at 12 % |
| Row padding | 16 on all four sides (min height 56) |
| Hairline | `outlineVariant`, 1 px |

## Typography (theme text styles, font ClarityCity)
| Use | Style |
|---|---|
| Screen title | `titleLarge` (20/700) |
| Section header | 13 / 600, sentence case, muted, no letter-spacing, no ALL CAPS |
| Row title | 15 / 600 |
| Row subtitle | 13 / 400, muted, wraps fully (never truncated: some carry security guidance) |
| Body | `bodyMedium` 14 |
| Caption / footer note | 12, muted |
| Code digits | existing code style (unchanged) |

Section headers are sentence case in every language ("Security", not
"SECURITY").

## Components (`lib/ui/core/design/`)
- `AppSectionHeader(text)` — header above a group.
- `AppGroup(children, footer?)` — rounded card (radius 16, hairline border),
  rows separated by an inset hairline (inset past the icon badge). Optional
  footer caption under the card.
- `AppTile` — the only row. Variants through constructors:
  - `AppTile.toggle` — title, subtitle, Material 3 `Switch` (themed: check thumb, outlined off-track).
  - `AppTile.navigation` — chevron, optional trailing value text.
  - `AppTile.value` — trailing value (e.g. current language).
  - `AppTile.action` — plain tappable row; `destructive: true` uses `error`.
  - `AppTile.info` — non-interactive.
  Icon badge optional. Disabled = 38 % opacity + no tap.
- `AppActionSheet` — bottom sheet (dialog >= 600 dp) with a title and grouped
  actions (`AppGroup`s of `AppTile.action`). Uses `showAdaptivePopup`.
- `AppDialogScaffold` — shared title / message / actions layout for
  confirmations. Primary action right, cancel left, destructive uses `error`.

## Navigation structure
Settings, in this order:
1. **Security** — Screen lock or biometrics, vault password
2. **Privacy** — Screen privacy, Online service icons
3. **Codes & display** — Hide codes, Show next code, Tap to copy, Show account name
4. **Appearance** — Theme, Accent color
5. **Language**
6. **Data** — Manage tags, Import & export, Trash
7. **About** — Privacy policy, Licenses, Version

Account action sheet:
1. **Manage** — Edit account, Add tag, (HOTP) Re-sync counter
2. **Share** — Show QR code
3. **Danger** — Move to trash (last, `error` color)

## Do not
- Wrap a subtree in a different `ThemeData` to restyle it.
- Hard-code colors, radii or font sizes in screens; use tokens / theme.
- Put a destructive action next to a safe one without a group break.
