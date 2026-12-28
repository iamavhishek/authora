# Authora design language

Rules for every screen, with the reason for each. A rule without a reason is
decoration: change the rule or remove it. Design work never changes storage,
crypto, file formats or the meaning of l10n keys.

Tokens live in `lib/design_system/tokens.dart`, shared widgets in
`lib/ui/core/design/`. The theme is `AppTheme.light()` / `AppTheme.dark()`.

## Principles

1. **The code is the product.** People open Authora for ten seconds to copy one
   code. Everything else is quieter than the code.
2. **Colour means something.** Green is "act here" or "this is on". Red is
   failure or lost data. Everything else is neutral.
3. **Show it, don't hide it.** An action needs a visible control; long press is
   only a shortcut. A state is visible without opening another page.
4. **One way to do each thing.** Screens are assembled from the shared widgets
   and never build their own variant.
5. **Order by consequence.** Safest or most used first, destructive last and on
   its own.

## Colour

| Role | Light | Dark | Use |
|---|---|---|---|
| Primary | `#0B7F5A` | `#4CC79A` | Main button, switch on, current tab, links |
| Secondary | `#2F363D` | `#D5DADF` | Selected filters and tags |
| Canvas | `#F6F7F8` | `#0F1113` | Page |
| Panel | `#FFFFFF` | `#181B1E` | Groups, cards, sheets, fields |
| Subtle | `#ECEEF1` | `#262A2F` | Search, segmented track, labels, notices |

- **No accent picker.** A choice of 24 colours made the same button mean
  something different on each phone and could not guarantee contrast.
- **No success or warning colour.** An icon and clear words carry it. When red
  is rare, it is noticed.
- **Selected tags are slate, not green**, so a filter is not mistaken for the
  main action.
- Text is at least 4.5:1 on its surface (`tokens_test.dart` checks this).

## Type, spacing, size

- Font Clarity City. Sizes 12 · 14 · 16 · 20 · 24 · 28 and larger display sizes;
  line heights are multiples of 4. Body is 16.
- `AppType.code` (28/36, tabular figures): readable at arm's length, and digits
  do not shift when they change.
- Spacing `Space.s1…` in steps of 8: 8 inside a group, 16 between related
  blocks, 24 between sections. 12 and 4 only as optical corrections.
- Radius 8 for controls, 12 for groups, 16 for sheets: the larger the surface,
  the larger the corner.
- Icons are 20, single colour, without badges. A coloured badge on every row
  makes no row stand out.
- Every target is at least 48 × 48. Text scales and is never put in a box of
  fixed height.

## Navigation

Three destinations: **Codes**, **Backup**, **Settings**. A bar on phones, a rail
from 600 dp.

- Backup is a destination because losing the phone without one means losing
  every account.
- Tags is not: it is set up once. It opens from the end of the filter row and
  from Settings.

## Codes

- Two rows per card: who it is for, then the code. About five accounts fit on a
  phone.
- The next code, when turned on, gets a line of its own below. Beside the
  current code it competed with it and the countdown.
- Copying shows a tick for four seconds where the person tapped. A message
  would cover other codes; only a failed copy shows one.
- Each card has a visible ⋯ menu. There is no copy button: with tap to
  copy on, the whole card copies; with it off, codes are only for reading.
  It is on by default, except while codes are hidden.
- "Add" is in the app bar. A floating button covered the last card,
  and adding is rare compared with copying.
- Only HOTP and Steam carry a type label; time-based is the norm.
- Codes change without animation: a moving digit cannot be read.
- The countdown turns red for the last seconds: wait for the next code.
- Search and filters are hidden while there is nothing to search or filter.

## Settings

One page, no sub-pages: there are about a dozen rows and a switch shows its own
state. Order:

1. **Security & privacy**: a wrong value here costs the most.
2. **Codes**: daily behaviour.
3. **Accounts**: tags and trash.
4. **General**: theme and language, set once, so the row shows the value and the
   options open in a sheet.
5. **About**.

## Backup

Encrypted backup (the page's only filled button) → import → unencrypted exports,
with the warning *above* the list → sample files.

## Popups

| Need | Use | Why |
|---|---|---|
| Choose or type something you asked for | `showAdaptivePopup` + `AppSheet` | Bottom edge is in thumb reach; drag down to close. Centered card from 600 dp |
| Pick an action | `showAppActionSheet` | Groups keep destructive actions apart |
| Pick one value | `showAppChoiceSheet` | The current value is checked |
| Enter one short text | `showAppPromptSheet` | Keeps the text if saving fails |
| Confirm a risk the app raises | `showAppConfirmDialog` | Centered, so not under the thumb that is already tapping |
| Say something worked or failed | `ScaffoldMessenger…showMessage` | Replaces the previous message, never queues |

- Title, close button and main button stay in place; only the content scrolls.
  The main button stays above the keyboard.
- One main button at full width, named after the action, never "OK".
- Confirm buttons are stacked so long Nepali labels always fit.

## Forms

- **Label above the field** (`AppField`): readable while typing, can wrap, and
  the example is visible before the field is touched.
- **No icons inside fields**: the label already says it. The exception is the
  show/hide button on secrets.
- **Up to five options are segments, not a dropdown**: all visible, one tap.
  They stack when labels do not fit.
- **Values that cannot change are facts, not greyed-out inputs.**
- Required fields first, optional ones marked "(optional)", technical settings
  folded away.
- Errors appear next to the field; failures appear in the form, not behind it.
- The submit button shows its own progress and cannot be pressed twice.

## Onboarding

Three steps: what it is, language and theme (language first so the rest is
readable), protection. The splash and lock screens place the logo at the same
spot.

## Shared widgets

| Widget | Purpose |
|---|---|
| `AppPage`, `AppPageList`, `AppPageWidth` | Page frame, section gaps, width cap |
| `AppSection`, `AppGroup`, `AppSectionHeader` | Titled group of rows |
| `AppTile` | The only row: toggle, navigation, value, action, info |
| `AppSheet`, `AppSheetHeader` | Layout of every popup |
| `AppDialogScaffold` | Confirmation |
| `AppField`, `AppTextField`, `AppReactiveField`, `AppReactiveChoice` | Form inputs |
| `AppSegmented`, `TagPill`, `AppSearchField` | Choice, filter, search |
| `AppSubmitButton`, `AppSpinner` | Submit and progress |
| `AppBanner`, `AppStatusView`, `AppEmptyState` | Notice, one-message screen, empty list |
| `AppCountdown` | Time left for a code |

## Do not

- Hard-code colours, radii, spacing or font sizes in screens.
- Restyle a shared widget from a screen; change the widget or its token.
- Add a colour, popup style or row style without adding its reason here.
