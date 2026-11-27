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

## Batch 4: Spinner, Radio group, Select, Avatar

- **Spinner** (`PlSpinner`): as web. The `loader` arc, 20 dp, turns once a second, announced as a status "Loading". It keeps turning under "remove animations" because it is the only loading signal (agreed on the web).
- **Button loading** (`loading: true`): the spinner replaces the content, centred over the hidden label so the button keeps its size. It is busy, not disabled: full opacity, presses ignored, and screen readers still hear the label as unavailable. Icon-only buttons swap the icon for the spinner. (**proposed**)
- **Snackbar loading** (`PlSnackbarStatus.loading`): spinner in place of the status icon; it stays until you `close()` the controller `showPlSnackbar` returns, then show the result in a new snackbar. (**proposed**: the web toast does the same with its built-in spinner.)
- **Radio group** (`PlRadioGroup`): as web (18 dp circle, 1.5 dp edge, 6 dp dot, 12 dp between options, 10 dp to the label). Options are at least 48 high. Like a native group, Tab reaches only the selected option and the arrow keys move and select (wrapping, skipping disabled). Screen readers get a radio group of mutually exclusive items.
- **Select** (`PlSelect`): looks like the text field with the chevron 10 dp from the right edge and 36 dp of right padding. On a phone the options open in a **bottom sheet** of list items (selected option highlighted with a check) instead of the web's anchored popup. (**proposed**) Tapping an option chooses it and closes; dismissing leaves the value alone. Needs a Navigator under the Playlog theme.
- **Avatar** (`PlAvatar`, `PlAvatarGroup`): as web. Sizes 24 / 32 / 40; initials on `surface-hover` (the web `accent`) in `ink-heading`; status dot 8 / 10 / 12 at the bottom right ringed in the page background, and it **requires** screen-reader words (`statusLabel`). Groups overlap by 8 dp with a background ring and a "+N" count. At size `sm` the overlap hides part of the previous avatar's initials, as on the web.
- **ListItem `leading`**: any widget shown as it is (use it for an avatar); `media` stays the 40 dp rounded square for images.


## Batch 5: StatCard, Progress, Skeleton, Empty

All four follow the web spec; only the mobile behaviours below are new.

- **StatCard** (`PlStatCard`): card chrome as web (padding 16 24, rows 8 apart); label 14/20 semibold muted with an optional 32 dp icon tile; value in `kpi` 36/40 extra-bold ink-heading with tabular figures; footer with a bold delta (`PlTrend.good` green text, `bad` red, `neutral` muted) and a muted note. The value **scales down** instead of overflowing on narrow cards and at large text sizes. `loading: true` swaps value and footer for skeletons of the same row height. Screen readers hear one item: label, value, delta, note; give `deltaSemanticLabel` ("up 8.2 percent") because a bare "+8.2%" does not say the direction. (the loading state and the screen-reader label are **proposed**)
- **Progress** (`PlProgress`): as web (8 dp square track, Playlog Green fill easing at duration-fast, label left and value right, value always shown). `value` is a fraction 0 to 1; `valueLabel` replaces the percentage ("3 of 12"). Screen readers get the name and the percentage. Unknown progress uses `PlSpinner`. In dark mode the surface-sunken track sits very close to the page ground, as on the web.
- **Skeleton** (`PlSkeleton`, `PlSkeleton.circle`, `PlSkeletonGroup`): surface-sunken, radius 4, pulse 2 s between 100% and 50% opacity (still under "remove animations"). Skeletons are decorative: wrap a loading region in `PlSkeletonGroup`, which keeps every pulse in step and announces "Loading" once (the mobile form of the web's `aria-busy`). (**proposed**)
- **Empty** (`PlEmpty`): as web (padding 48 24, 40 dp media tile, 24 dp icon, 16 to the title, title 16/24 bold, description 14/20 muted at most 384 wide, centred actions 8 apart that wrap). Like the web `flex-1`, in a bounded area it centres itself vertically; in a scroll view or card it hugs its content.

## Batch 6: Slider, Toggle group, Accordion, Separator, Checkbox indeterminate, Textarea

- **Slider** (`PlSlider`, `PlRangeSlider`): as web (8 dp square track in `muted`, primary range, 20 dp radius-4 thumb with a 2 dp primary edge, thumb stays inside the track, range eases at duration-fast and follows the thumb exactly while dragging). Mobile changes: the thumb's touch target is **48 dp** (web 40); touching a thumb off-centre does not make it jump; a tap on the track moves the nearest thumb. Keyboard as web (arrows, Page Up/Down, Home/End). Each thumb is its own slider for screen readers with increase and decrease actions; range thumbs are named by `thumbLabels` ("Minimum price", "Maximum price"). The optional label and value row sit above the track. Vertical sliders are not ported. (touch target **proposed**)
- **Toggle group** (`PlToggleGroup`): the web Toggle Group, variants `plain` (web `default`) and `outline`, joined by default (outer radius 4, 1 dp dividers) or separated with `spacing`; selected is `surface-selected` with `ink-heading`. **One size: 48 dp**, the web `lg` (it is also the touch target), with side padding 16 so three or four items fit a phone. Single mode lets you turn the chosen item off again, as on the web. Hugging groups shrink and ellipsize rather than overflow; `expand` shares the width. Left/right arrows move focus. Items are buttons that are selected or not for screen readers. (the single size is **proposed**)
- **Accordion** (`PlAccordion`): as web (1 dp dividers between items only, trigger padding 16 0, chevron turns 180°, panel animates its height at duration-fast, one open at a time unless `multiple`). Closed content is removed from the tree, so it cannot be focused or read. Triggers announce expanded or collapsed. `PlSeparator` is the 1 dp border line.
- **Checkbox indeterminate** (`PlCheckbox(indeterminate: true)`): filled like checked, with a 10 x 2 dp dash instead of the check (no dash glyph in the icon set); tapping reports `true`; screen readers hear it as partially checked. (**proposed**: the web checkbox spec has no indeterminate state.)
- **Textarea** (`PlTextField(multiline: true)`): as web (at least 80 high, grows with its content, padding 8 12, text starts at the top); the keyboard shows a new-line key.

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
| Avatar `size: default` | `PlAvatarSize.md` |
| Select / Input `size: default` | `PlSelectSize.md` (an alias of `PlTextFieldSize`) |
| Toggle `variant: default` | `PlToggleVariant.plain` |

All other variant names (`secondary`, `outline`, `ghost`, `destructive`, `link`) and `sm` are the same as the web.

## Batch 7: Calendar, Date picker, Date range picker

Follows the web spec ("Date (Batch F)") for the calendar itself; the mobile changes are below. No date library: dates are plain `DateTime` values at local midnight, month names and weekday letters come from `MaterialLocalizations`.

- **Calendar** (`PlCalendar.single`, `PlCalendar.range`): header with month and year (14/20 semibold) and ghost arrows (`chevron-left`, `chevron-right`, flipped in right-to-left); weekday row of narrow letters, week starting on Monday (`weekStartsOn`). The day is a 40 dp square (radius 4) inside a **48 dp high touch cell that shares the width equally**, so cells are at least 48 dp wide when the calendar has at most 8 dp of side padding on a 360 dp phone. Selected is `primary` with `primary-foreground` (Green with Dark Blue in dark mode); today is a 1 dp primary edge with 600 weight (just filled when also selected); hover and press `surface-hover`; outside days are muted and tappable (they also move to their month); disabled days (`minDate`, `maxDate`, `isDateDisabled`) are at 40%. Range: start and end `primary`, middle `surface-selected` with `ink-heading`, one continuous band (range days fill their whole cell, radius 4 only at the ends and at the row edges); a start with no end yet looks like a single selected day. Taps: first sets the start, second the end, an earlier second tap swaps, a tap on a finished range starts again. `fixedWeeks` keeps six rows so a sheet does not change height between months. (cell shape, swap rule and `fixedWeeks` **proposed**)
- **Keyboard and screen readers:** one day is the Tab stop (focused, else selected, else today); arrows move by day and week and across months, Page Up and Page Down by month (Shift: year), Home and End to the start and end of the week, Enter and Space select. Every day is a button named with its full date ("Thursday, November 19, 2026"), selected, and "Today"; the month title is a live region so a change is announced; the arrows use the localized "Previous month" and "Next month".
- **Date picker** (`PlDatePicker`) and **date range picker** (`PlDateRangePicker`): look like the text field (48 dp, `sm` 40, card fill, 1 dp border, calendar icon 16 muted at the end, placeholder "Select date" / "Select dates", hint or error below, 40% disabled). On a phone the calendar opens in a **bottom sheet** (the web uses a popover; the web's own "Drawer recipe"): tapping a day closes it and picks it; the range sheet closes when both ends are set, and closing it earlier keeps the old value. `clearable` adds a ghost close button before the calendar icon while a value is set. The value reads `19 Nov 2026` (English short month; pass `formatDate` for other languages) and `19 Nov 2026 – 26 Nov 2026`. The field is one button for screen readers (label, value, hint or error); the clear button is its own item. Range presets (`PlDateRangePreset.defaults()`: Today, Last 7 days, Last 30 days, This month) show as outline `sm` buttons above the calendar and apply at once. (**proposed**: sheet instead of popover, the presets row)
- Not built: week numbers, month and year dropdowns, booked-day strikethrough, two months side by side, swiping between months (no motion between months, as on the web).
- `PlBottomSheet` gained `bodyPadding` (default 0 24) so a calendar can use 8 dp sides.

## Status (Compose)

Ported and tested: batch 1 (`PlButton`, `PlIconButton`, `PlTextField`, `PlCheckbox`, `PlSwitch`), batch 2 (`PlBadge`, `PlCard`, `PlTabs`, `PlAlert`) batch 3 (`PlDialog`, `PlAlertDialog`, `PlBottomSheet`, `PlSnackbarHost` with `showPlSnackbar`, `PlListItem` / `PlListGroup` / `PlListDivider`, `PlTopAppBar` with `PlBackButton`, `PlBottomNavBar`) batch 4 (`PlSpinner`, the `loading` state of buttons and snackbars, `PlRadioGroup`, `PlSelect`, `PlAvatar` / `PlAvatarGroup`) batch 5 (`PlStatCard`, `PlProgress`, `PlSkeleton` / `PlSkeletonCircle` / `PlSkeletonGroup`, `PlEmpty`) batch 6 (`PlSlider` / `PlRangeSlider`, `PlToggleGroup`, `PlAccordion`, `PlSeparator`, checkbox `indeterminate`, textarea via `multiline`) and batch 7 (`PlCalendar`, `PlRangeCalendar`, `PlDatePicker`, `PlDateRangePicker`). The same variants, sizes and tokens as Flutter; Kotlin names drop the `default` workaround differently: enum entries are PascalCase (`PlButtonVariant.Primary`, `PlBadgeVariant.Brand`, `PlTabsVariant.Segmented`). Compose-specific notes:

- Borders **take up space** (`plBorderBox`), so a 24 dp padded card is 25 dp from its outer edge, as on the web and in Flutter.
- `PlaylogTheme` also sets the default `Text` color (ink) and style (body-sm), so a plain `Text("...")` inside it looks right.
- Overlays differ from Flutter in how they are driven, as is idiomatic: dialogs and sheets are composables you show while a state is true (`PlDialog(onDismissRequest = ...)`), snackbars go through `SnackbarHostState.showPlSnackbar(...)` with `PlSnackbarHost` in the Scaffold. Footer `actions` are `List<@Composable (Modifier) -> Unit>` so each button gets the `weight` or `fillMaxWidth` it needs.
- Dialog: the window's own dim is switched off and the Playlog scrim is drawn instead; a tap on the panel does not reach the scrim. No autofocus on the alert dialog's action (a programmatic focus would draw the keyboard focus ring on touch).
- The overlay shadow is an approximation (12 dp elevation tinted with the token color); Compose draws shadows from an elevation, not from `0 8px 24px`.
- Snackbar: our own 6 s timer, stretched by the system's accessibility timeout. `PlSnackbarStatus.Loading` stays until `hostState.currentSnackbarData?.dismiss()`.
- Spinner: driven by frame time, not Compose's animation APIs, so it keeps turning when the user removes animations (the system animator scale would stop those). An endless animation never goes idle: tests with a spinner on screen set `mainClock.autoAdvance = false`.
- Radio group: arrow keys select and focus the next enabled option (wrapping), but every option stays a Tab stop; Compose has no per-item skip-traversal flag, so the Flutter "only the selected option is a Tab stop" is not reproduced. A row only takes focus in keyboard input mode, as for any button-like control.
- Select: closing after a pick slides the sheet away through `LocalPlBottomSheetClose`, available to any content of a `PlBottomSheet`.
- Skeleton: the pulse uses Compose's animation APIs, so it stays still at full strength when the user removes animations (unlike the spinner, which must keep turning). Skeletons draw themselves and have no semantics; a `PlSkeletonGroup` shares one pulse and announces "Loading" once. Pass `contentDescription = null` for a silent group, for example around a card that already describes itself.
- StatCard: the figure is scaled down to fit (Compose has no `FittedBox` for text) by measuring it, so large figures and large text sizes never overflow. Give `deltaContentDescription` ("up 8.2 percent"): a bare "+8.2%" does not say the direction. Cards are one spoken item; `loading = true` says "<label>, loading".
- Progress: `value` is a fraction; screen readers get the name, a progress range and the percentage as state.
- Empty: give it `Modifier.fillMaxSize()` to centre it vertically in a bounded area; otherwise it hugs its content.
- Slider: values are `Float`; `PlSlider(value, onValueChange, valueRange, step)` and `PlRangeSlider(values: ClosedFloatingPointRange, onValuesChange, ...)`, disabled with `enabled = false` (Flutter uses a null callback). Only a sideways drag moves a thumb, so a vertical swipe still scrolls the page. Each thumb is its own focusable slider node (a range slider has two Tab stops) with a value range, `stateDescription` and a set-progress action; `steps` is derived from `step` so TalkBack adjusts by one step. Mirrors in right-to-left layouts.
- ToggleGroup: items are `PlToggleItem(value, label, icon, contentDescription, enabled)`; arrow keys move focus with Compose's own directional focus. In a joined group the keyboard focus ring is drawn inside each item (the group's rounded clip would cut an outside ring); the outline is drawn over the items, so the group stays 48 dp high.
- Accordion: items take a composable `content`; open state is saved across rotation. Triggers expose expand or collapse actions rather than an "expanded" flag, which Compose semantics does not have; closed content is out of the tree.
- Checkbox `indeterminate` wins over `checked`; a tap reports `true`. Textarea: `PlTextField(multiline = true)` is at least 80 dp high and overrides `singleLine` and `maxLines`.
- Calendar and date pickers: dates are `java.time.LocalDate` (and `YearMonth`, `DayOfWeek`); the library and the catalog enable **core library desugaring** (`desugar_jdk_libs`) so this works on Android 7 (minSdk 24), and apps that use the library need it on too. Single and range are two composables (`PlCalendar`, `PlRangeCalendar`), as with the slider. Disabled is a null callback for the calendar and pickers (`onSelectedChange`, `onRangeChange`, `onValueChange`). Month title, weekday letters and the full date used as each day's name follow the device locale; "Today", "Previous month", "Next month" and the preset labels are English parameters. Only one day is a Tab stop (focus modifiers keep the others out of the Tab order, and arrow keys hand the stop on); the day name is the cell's `contentDescription`, so the number is not read twice. The field of a picker is one button for screen readers (its `contentDescription` is "label, value, hint"). The sheet reuses `PlBottomSheet` with `bodyPadding`.
- Avatar: the photo is a `Painter` (no image loader dependency); to fall back to initials when a photo fails, switch between photo and no photo from your loader's state.
- Top app bar: status bar icon colors are the app's job (`enableEdgeToEdge` with a `SystemBarStyle`), the bar only reserves the status bar inset.
- Geometry tests that depend on text sizes run in Robolectric's native graphics mode (the legacy mode measures every glyph as 1 px wide).

## Status (Flutter)

- Batch 1: `PlButton` (+ `PlButton.icon`), `PlTextField`, `PlCheckbox`, `PlSwitch`.
- Batch 2: `PlBadge`, `PlCard`, `PlTabs`, `PlAlert`.
- Batch 3a: `PlDialog` / `showPlDialog`, `showPlAlertDialog`, `PlBottomSheet` / `showPlBottomSheet`, `PlSnackbar` / `showPlSnackbar`.
- Batch 3b: `PlListItem` / `PlListGroup`, `PlTopAppBar`, `PlBottomNavBar`.
- Batch 4: `PlSpinner` (+ button and snackbar loading states), `PlRadioGroup`, `PlSelect`, `PlAvatar` / `PlAvatarGroup`.
- Batch 5: `PlStatCard`, `PlProgress`, `PlSkeleton` / `PlSkeletonGroup`, `PlEmpty`.
- Batch 6: `PlSlider` / `PlRangeSlider`, `PlToggleGroup`, `PlAccordion`, `PlSeparator`, checkbox indeterminate, textarea.
- Batch 7: `PlCalendar`, `PlDatePicker`, `PlDateRangePicker`.
- Not built yet: BarChart, Collapsible, Pagination, Breadcrumb, Command, menus. DataTable and Sidebar are intentionally not ported (list rows and the bottom nav replace them).
