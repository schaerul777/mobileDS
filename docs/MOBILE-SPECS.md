# Mobile specs (deltas to the web specs)

`../../playlogDS/docs/brand/COMPONENT-SPECS.md` stays the main reference for colors, borders, radii and states. This file lists only what changes on a phone. Values marked **proposed** need team agreement before they ship.

## Shared rules

- Touch target: at least 48x48 dp. A visually smaller control (Checkbox 18, Switch 36x20) gets an invisible 48 dp hit area.
- Control heights: the web `lg` size (48) becomes the mobile `default`; the web `default` (40) becomes the mobile `sm`. There is no 32 dp control on mobile. (**proposed**)
- Press feedback: the web hover fill (`surface-hover` / `primary-hover`) is the pressed state, eased at `duration-fast`. No Material ripple: the flat fill change matches the web look and is the same in Flutter and Compose. (**proposed**)
- Focus ring: only when focus comes from a keyboard or D-pad (Flutter `FocusHighlightMode.traditional`). Exception: text fields show it on any focus, as browsers do for inputs, because it marks where typing goes.
- Motion: `duration-fast` 150ms, `duration-slow` 200ms, as web. Respect the system "remove animations" setting.
- Font scaling: test every component at text scale 1.0 and 2.0.

## Button

- `default` size: height 48, side padding 24, text 16/24 semibold (web `lg`). (**proposed**)
- `sm` size: height 40, side padding 16, text 14/20 semibold (web `default`).
- Icon-only: square 48 (sm 40).
- Variants and colors unchanged from web.

## Input (TextField)

- Height 48 (sm 40), padding 0 12, everything else as web.
- Label above, hint below, error as web. The keyboard type and `textInputAction` are props.

## Checkbox, Switch, Radio

- Visual size as web; hit area 48 dp; the label is part of the tap area.

## Badge, Card, Alert

- As web. Badge `ghost` and `link` are left out on mobile (interactive styles; a badge is not a button here).
- Alert action (for example a dismiss button) sits top right and keeps its 48 dp target, so an alert with an action is at least 72 high.

## Tabs

- Every tab is at least 48 high (touch target): line tabs keep the spec padding 10 0 12 and grow to 48; the segmented track is 48 with 40 dp segments. (**proposed**)
- Line tabs scroll sideways when they do not fit; segmented tabs share the width equally.
- Screen readers get a tab bar with tabs (selected state, tap action).

## Overlays (batch 3a)

Built on Material's routes (focus trap, back button, swipe, queueing, screen-reader announcements), restyled to the web overlay rules: popover fill, overlay shadow, no border, `scrim` without blur, ease-out, no zoom.

- **Dialog** (`showPlDialog`, `PlDialog`): as web. Full width minus 16 dp gutters up to 512; actions stack full width below 640 dp wide with the main action on top (web `flex-col-reverse`). Back button, Escape and the scrim close it.
- **Alert dialog** (`showPlAlertDialog`): as web, max 448, no close button, the scrim does not close it, Escape and the back button cancel. On phones Cancel and the action share the row in equal columns (web Alert Dialog `sm`). Focus starts on the action.
- **Bottom sheet** (`showPlBottomSheet`, `PlBottomSheet`): the web Drawer. Material caps the width at 640 on tablets. Respects the home-indicator area and moves up with the keyboard.
- **Snackbar** (`showPlSnackbar`): the web Toast, 6 s. On phones it spans the width with 16 dp gutters at the bottom instead of sitting bottom-right; from 600 dp wide it keeps the 360 toast width. (**proposed**) The action is Button `sm` primary.
- Dialogs open on the root navigator, as Material's do. Pass `useRootNavigator: false` when the Playlog theme only wraps a nested navigator.

## ListItem (batch 3b)

The web Item, unchanged: variants `plain` (web `default`) / `outline` / `muted`, padding 12 16 (`sm` 8 12), gap 12, radius 4, 20 dp muted icon or 40 dp media (32 for `sm`), title 14/20 semibold, description 12/16 muted at most two lines, trailing widgets 8 apart. `PlListGroup`: 8 apart or 1 dp border separators. Tappable rows: pressed `surface-hover`, selected `surface-selected` + `ink-heading`, at least 48 high. Optional `chevron-right` for rows that open a screen.

## TopAppBar and BottomNavBar (batch 3b, all values **proposed**)

No web spec. Based on the Sidebar and the navigation rules.

- **TopAppBar**: 56 high below the status bar, page-ground (`bg`) fill, 1 dp `border` underneath. Title `subheadline` (20/28 bold) `ink-heading`, one line, left-aligned on Android and iOS (one Playlog look; `centerTitle` available). Back button (`chevron-left`, ghost icon button) appears automatically on pushed routes. Actions are ghost icon buttons. Status bar icons follow the theme.
- **BottomNavBar**: 64 high above the home indicator, `card` (surface) fill, 1 dp `border` on top. 2 to 5 destinations sharing the width; 20 dp icon over a 12/16 label. Inactive `muted-foreground`; active `ink-heading` with a bold label and a 56x32 `surface-selected` tile (radius 4) behind the icon: the Sidebar's active fill, square-cut. The Sidebar's 3 px Green marker is not used. Count badge as the Sidebar's (12/16 bold, padding 0 6, radius 2, `primary` fill), shown at the icon's top right, read to screen readers as the tab's value.
- Both are tab bar / heading semantics for screen readers.

## Names in code

Dart (and Kotlin) reserve `default`, so two web names change. Figma and Code Connect map them back.

| Web / Figma | Flutter |
|---|---|
| Button `variant: default` | `PlButtonVariant.primary` (the Playlog name in COMPONENT-SPECS) |
| Button / Input `size: default` (48 on mobile) | `PlButtonSize.md`, `PlTextFieldSize.md`, `PlSwitchSize.md` |
| Badge `variant: default` (Playlog "Brand") | `PlBadgeVariant.brand` |
| Alert `variant: default` | `PlAlertVariant.neutral` |
| TabsList `variant: default` (segmented) | `PlTabsVariant.segmented` |
| Card `size: default` | `PlCardSize.md` |
| Item `variant: default` | `PlListItemVariant.plain` |

All other variant names (`secondary`, `outline`, `ghost`, `destructive`, `link`) and `sm` are the same as the web.

## Status (Flutter)

- Batch 1: `PlButton` (+ `PlButton.icon`), `PlTextField`, `PlCheckbox`, `PlSwitch`.
- Batch 2: `PlBadge`, `PlCard`, `PlTabs`, `PlAlert`.
- Batch 3a: `PlDialog` / `showPlDialog`, `showPlAlertDialog`, `PlBottomSheet` / `showPlBottomSheet`, `PlSnackbar` / `showPlSnackbar`.
- Batch 3b: `PlListItem` / `PlListGroup`, `PlTopAppBar`, `PlBottomNavBar`.
- Not built yet: checkbox indeterminate state, button loading state, snackbar loading state (needs a spinner), Select, Avatar.
