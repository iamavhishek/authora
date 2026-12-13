# Authora design language

Rules for every screen. UI-only: no change to storage, crypto, file formats or
l10n keys' meaning (the app is in Play Store closed testing).

The target foundation is the 8-point design system: every spacing value,
component size, and line height is a multiple of 8, with 12 and 14 as the only
smaller font sizes. Tokens live in `lib/design_system/tokens.dart`; the theme is
built by `buildAppTheme` and exposed through `AppTheme` for the accent picker.

## Principles
1. **Calm and quiet.** Codes are the hero; chrome stays muted. One accent color.
2. **One way to do each thing.** One tile, one section header, one dialog, one
   sheet. No screen builds its own variant.
3. **Grouped, never a flat list.** Related actions sit in a titled group.
   Destructive actions are last and separated.
4. **Readable first.** Body text is 16. Touch targets are 48 dp minimum.
5. **Honest states.** Loading, empty, error and disabled states look the same
   everywhere.

## Grid and tokens (`lib/design_system/tokens.dart`)

| Token | Values | Use |
|---|---|---|
| Spacing | 0 · 8 · 16 · 24 · 32 · 40 · 48 · 64 · 80 · 96 (`Space.s0…s12`) | Padding, margins, gaps |
| Radius | 8 · 16 · 24 · full (`Radii.sm/md/lg/full`) | Controls · cards · sheets · pills |
| Controls | 32 · 40 · 48 (`Sizes.controlSm/Md/Lg`) | Dense desktop · default · mobile |
| List row | 56 minimum (`Sizes.rowMin`) | One line; grows with content |
| Touch target | 48 (`Sizes.touchMin`) | Every interactive element |
| Icons | 16 · 24 · 32 (`Sizes.iconSm/icon/iconLg`) | Dense · default · large |
| Motion | 100 · 200 · 300 ms (`Motion.fast/base/slow`) | Feedback · small movement · sheets |
| Breakpoints | 600 · 840 (`Breakpoints.medium/expanded`) | Compact · medium · expanded |

- **Internal ≤ external.** Padding inside a component is never larger than the
  space around it.
- **Step up as grouping loosens.** Use one step inside a group and one or two
  steps between groups (e.g. 8 → 24, 16 → 32).
- **Same relationship, same value.** Every label-to-input gap uses one token.
- **Use `gap` / `spacing`**, not margins, between children. Avoid padding on
  individual children just to create a gap.

## Typography (theme text styles, font Clarity City)

| Use | Slot | Size / line height / weight |
|---|---|---|
| Display, marketing only | `displayLarge` | 64 / 72 / 800 |
| Large screen hero | `displayMedium` | 48 / 56 / 700 |
| Onboarding / empty-state hero | `displaySmall` | 40 / 48 / 700 |
| Screen title | `headlineLarge` | 32 / 40 / 700 |
| Section title | `headlineMedium` | 24 / 32 / 700 |
| App bar / sheet title | `headlineSmall`, `titleLarge` | 24 / 32 / 600 |
| Emphasized row title | `titleMedium` | 16 / 24 / 600 |
| Section header, single-line label | `titleSmall`, `labelLarge` | 14 / 16 / 500 |
| Body, row title, input text | `bodyLarge` | 16 / 24 / 400 |
| Row subtitle, description | `bodyMedium` | 14 / 24 / 400 |
| Metadata, helper text | `bodySmall` | 12 / 16 / 400 |
| Nav labels, badges | `labelMedium`, `labelSmall` | 12 / 16 / 500 |

- Every line height is a multiple of 8; `AppType` stores `height` as
  `lineHeight / fontSize` with `TextLeadingDistribution.even`.
- There is no 20 px size. Below 24, hierarchy comes from weight and color.
- `body` is 16 / 24; never set body copy below 16 on mobile.
- Section headers are sentence case in every language ("Security", not
  "SECURITY"). They use `titleSmall` at weight 600 in the secondary color.
- Code digits keep the existing monospace display (32 px current, 20 px next);
  it is a deliberate exception because the code is the product's hero.
- Use tabular figures (`FontFeature.tabularFigures()`) for anything that
  updates live.

## Color

`ColorScheme.fromSeed` starts from the selected accent, then `buildAppTheme`
replaces the neutral roles with Authora's palette. Components use semantic
roles (`scheme.primary`, `scheme.surfaceContainerLow`, `context.colors…`), never
raw values.

| Role | Light | Dark |
|---|---|---|
| Page / canvas | `#F4F6F8` | `#11151B` |
| Panel / surface | `#FFFFFF` | `#1A2028` |
| Text primary | `#171B20` | `#F2F4F6` |
| Text secondary | `#606A76` | `#A0A7AF` |
| Border | `#E2E6EB` | `#30363D` |
| Control border | `#606A76` | `#A0A7AF` |
| Brand / accent | `#0B7F5A` (default; 5.0:1 with white, `#0B8F64` was 4.1:1) | same seed (kept exact so the accent picker stays truthful) |
| Success | `#15803D` | `#4ADE80` |
| Warning | `#B45309` | `#FBBF24` |
| Danger | `#BA2636` | `#FF7C85` |

- The accent picker can replace the brand seed; `onPrimary` is chosen from the
  seed's estimated brightness so text keeps its contrast.
- Contrast: 4.5:1 for body text, 3:1 for large text and UI graphics.
- Never rely on color alone; pair status colors with an icon or label.
- Dark mode remaps the semantic roles; it does not invert the palette.

## Layout and accessibility

- Screen edge margins: 16 on phones, 24 on tablets and large screens.
- Safe areas: never hard-code status bar, notch, home indicator or gesture bar
  insets; use `SafeArea` or `MediaQuery.paddingOf`.
- Touch targets are at least 48 × 48. A small visual control may keep its size
  if its hit area is padded out.
- Text scales with the system setting; never put text in a fixed-height box.
- Every interactive element has a screen-reader label. Headings use
  `Semantics(header: true)`; list rows use `MergeSemantics` where appropriate.
- Respect reduced motion (`MediaQuery.disableAnimationsOf`); replace movement
  with an instant change or a fade.
- Widget tests should cover the 48 dp tap target, labels, and contrast.
  `test/design_system/accessibility_test.dart` checks `AppTile` against the
  Android/iOS tap-target, label, and text-contrast guidelines.

## Components (`lib/ui/core/design/`)

- `AppSectionHeader(text)` — muted sentence-case header above a group.
- `AppGroup(children, footer?)` — rounded card (radius 16, hairline border),
  rows separated by an inset hairline (inset past the icon badge). Optional
  footer caption under the card.
- `AppTile` — the only row. Variants through constructors:
  - `AppTile.toggle` — title, subtitle, Material 3 `Switch` (themed: check
    thumb, outlined off-track).
  - `AppTile.navigation` — chevron, optional trailing value text.
  - `AppTile.value` — trailing value (e.g. current language).
  - `AppTile.action` — plain tappable row; `destructive: true` uses `error`.
  - `AppTile.info` — non-interactive.
  When a row has a subtitle, the title takes the full width and the trailing
  control sits on the subtitle line; without a subtitle, the control shares the
  title line. The icon badge is top-aligned with the title. Icon badge optional
  (40 × 40, radius 8). Disabled = 38 % opacity + no tap.
- `AppActionSheet` — bottom sheet (dialog ≥ 600 dp) with a title and grouped
  actions (`AppGroup`s of `AppTile.action`). Uses `showAdaptivePopup`.
- `AppDialogScaffold` — shared title / message / actions layout for
  confirmations. Primary action right, cancel left, destructive uses `error`.
- `TagPill` — the only selectable chip; radius full, 48 minimum touch height.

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

## Recorded deviations and migration notes
- **Typeface:** Clarity City is bundled; the system's `Inter` fallback is not
  used. All `AppType` styles carry the family so previews and tests match.
- **Accent palette:** the product lets people choose an accent, so the brand is
  a seed rather than a single fixed color. The default is emerald. The seed is
  kept exact in dark mode so the swatch and the applied accent match.
- **Inputs:** forms keep a filled surface (white / `surfaceContainerHigh`) in
  addition to the outline, matching the existing form language.
- **Popup style:** `showAdaptivePopup` is a dialog-style card with no drag
  handle, so `BottomSheetThemeData.showDragHandle` stays false.
- **Legacy aliases:** `AppSpace` / `AppRadius` in
  `lib/ui/core/design/design_tokens.dart` map the old names onto the new grid
  for one release cycle. New code uses `Space` / `Radii` directly.
- **Screen migration:** the theme and shared components are on the new tokens.
  Feature screens still contain legacy literals; move them to `Space`, `Radii`,
  `Sizes` and `context.text` as each screen is touched. Mark any remaining
  off-grid optical value with a comment.

## Do not
- Wrap a subtree in a different `ThemeData` to restyle it.
- Hard-code colors, radii, spacing or font sizes in screens; use tokens, theme
  slots, and `context.text` / `context.colors`.
- Use arbitrary `z-index` equivalents, durations, or breakpoints.
- Put a destructive action next to a safe one without a group break.
