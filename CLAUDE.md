# Playlog Mobile UI Library (mobileDS)

The mobile version of the Playlog design system, for Android apps built with Flutter or Jetpack Compose. Same brand as the web library in `../playlogDS` (React + Vue).

## Stack

- **Flutter is the reference library** (`flutter/packages/playlog_ui`), built first. A Flutter app also runs on iOS, so there is no separate iOS library.
- **Jetpack Compose is the port** (`android/playlog-ui`), built after the Flutter components are approved, the same way Vue was ported from React in playlogDS.
- Both build on **Material 3** and re-theme it to Playlog. Do not pull in other UI kits (Cupertino-only widgets, GetWidget, Accompanist UI, and so on) without asking.
- Flutter: import Material from **`package:material_ui/material_ui.dart`**, never `package:flutter/material.dart` (deprecated since Flutter 3.47, and a separate copy: its `ThemeData`/`Theme` are different types, so a legacy widget will not see `PlaylogTheme`). Widgetbook's own shell still uses the legacy import; that is why the playground themes use cases with its own `ThemeAddon<ThemeData>` and `PlaylogUseCaseFrame`, not `MaterialThemeAddon`.
- Playground: Widgetbook (`flutter/apps/widgetbook`). Compose: catalog app (`android/catalog`), later.
- Package names: Dart `playlog_ui`, Kotlin `com.playlog.ui` (change before the first release if the company uses another prefix).

## Tokens

- **The source of truth is `../playlogDS/packages/tokens/tokens.json`.** `tokens/tokens.json` here is a synced copy. Never edit it. To change a brand value, change it in playlogDS first, then sync.
- `tokens/mobile.json` holds the few values that exist only on mobile (control heights, touch target). These are owned here.
- Generated files (never edit by hand):
  - Flutter: `flutter/packages/playlog_ui/lib/src/tokens/pl_tokens.g.dart`
  - Compose: `android/playlog-ui/src/main/kotlin/com/playlog/ui/tokens/PlTokens.kt`
- Commands (from the repo root, Node only, no install needed):
  - `npm run tokens:sync`: copy `tokens.json` and icon data from `../playlogDS` and record the commit in `tokens/SOURCE.json`.
  - `npm run tokens:build`: regenerate Dart and Kotlin.
  - `npm run tokens:check`: fail if the generated files are out of date (CI runs this).

- Icons: the generator also writes `flutter/packages/playlog_ui/lib/src/icons/pl_icons.g.dart` from `tokens/icon-data.ts` and `tokens/extra-icons.ts`. SVG paths are normalised to move/line/cubic/close by `tokens/svg-path.mjs` and drawn by `PlIcon` with a `CustomPainter` (no SVG package).

## Flutter commands

Flutter 3.50.1 (`brew install --cask flutter`). The `flutter/` folder is a pub workspace (library + playground).

- Install: `cd flutter && flutter pub get`
- Library checks: `cd flutter/packages/playlog_ui && flutter analyze && flutter test`
- Playground checks: `cd flutter/apps/widgetbook && flutter analyze && flutter test`
- Playground on the web (no Android SDK or Xcode needed): `cd flutter/apps/widgetbook && flutter build web`, then start the `widgetbook-web` preview (`.claude/launch.json`, port 5190). Link a use case directly: `/#/?path=foundations/icons/all-glyphs&theme={name:Dark}`.
- Playground on a device: `flutter run` from `flutter/apps/widgetbook` (needs Android Studio + SDK for Android, full Xcode for iOS).
- CI (`.github/workflows/ci.yml`) runs the token drift check, analyze and test for both packages, and the web build.

## Compose commands

Android Studio (its bundled JDK and the SDK) and the Gradle wrapper (`android/gradlew`, Gradle 9.9.2, checksum pinned). Versions live in `android/gradle/libs.versions.toml`.

- Tests (Robolectric on the JVM): `cd android && ./gradlew :playlog-ui:testDebugUnitTest` (with Android Studio's JDK: `JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"`).
- Screenshots (Roborazzi): `./gradlew :playlog-ui:recordRoborazziDebug`, written to `playlog-ui/build/outputs/roborazzi/`.
- Catalog app: `./gradlew :catalog:assembleDebug`, then install `catalog/build/outputs/apk/debug/catalog-debug.apk` on an emulator or device.
- Pinned on purpose: the Compose BOM is **2026.09.00** because 2026.11.01 (Compose 1.13) needs `compileSdk` 37.1 or later and Android Studio installed 37.0; Robolectric runs at **API 36** (`src/test/resources/robolectric.properties`) because 4.18 does not support 37 yet. Raise both together when the SDK and Robolectric allow it.
- `java.time` is used by the calendar; `playlog-ui` and `catalog` turn on core library desugaring (`desugar_jdk_libs` in `libs.versions.toml`) because minSdk is 24. Any app consuming the library must enable it too.
- Compose accessibility rules learned the hard way: put `clickable` / `toggleable` **outermost**, then `minimumInteractiveComponentSize`, then the visual modifiers, so the 48 dp target is the semantics node and shows the pressed state; put names and states on the interactive node itself (never `mergeDescendants` over a text field, which loses its edit role and focus action).

## Core principles (same as playlogDS)

1. **Tokens first.** Never hardcode a color, radius, spacing, font size or shadow in a component. Use `PlColors.of(context)`, `PlSpacing`, `PlRadius`, `PlTypeStyles` (Flutter) and the matching Kotlin objects.
2. **Stable public API.** Component, variant and size names match the web library and Figma, except where Dart reserves the word: web `default` variant is `primary`, web `default` size is `md` (table in `docs/MOBILE-SPECS.md`).
5. **Shared interaction core.** Controls build on `PlPressable` (tap, keyboard, focus, hover, press), `PlFocusRing`, `PlTapTarget` (48 dp) and `PlChoiceRow` in `lib/src/foundation/`. Keep the widget tree stable across states (always wrap in `Opacity`/`Stack`, add or remove only leaf children), or a focused `TextField` loses its keyboard.
3. **Small, reviewable changes.** Batches of 3 to 4 components, then stop for review.
4. **Do not invent brand values.** Check `../playlogDS/docs/brand/BRAND.md`, `../playlogDS/docs/brand/COMPONENT-SPECS.md` and `docs/MOBILE-SPECS.md`. If a value is missing, ask.

## Mobile rules

- Touch target at least 48x48 dp on every interactive element. Control height 48 by default, 40 for `sm` (see `docs/MOBILE-SPECS.md`).
- Fonts: Reddit Sans for all UI, Reddit Mono for code, Funnel Display only in logos. Bundled as TTF in the package, never fetched at runtime (no `google_fonts` package).
- Support system font scaling up to 200%. Text never clips; controls grow in height.
- Radii as web: 2 (badges, checkboxes), 4 (buttons, inputs, menus), 8 (cards, dialogs, sheet top corners).
- Disabled: 40% opacity. Focus ring (2px `focus-ring`, 2px offset) for keyboard and D-pad focus only, not on touch.
- Dark mode follows the system by default; apps can force light or dark.
- Every component works with TalkBack and VoiceOver: a label, a role, and its state.
- Status is always color plus a word or icon. Never Green, Blue or secondary colors as text on light surfaces.
- Icons come from the Playlog icon set only (`PlIcon`). No Material Icons in components.

## Figma

Same rules as playlogDS: code is the source of truth until the team signs off; real components with auto layout, variants and variables; names match code. Mobile components live in the Playlog Figma library on their own page.

## Do not

- Do not edit `tokens/tokens.json` or any generated file.
- Do not hardcode brand values in components.
- Do not rename variants or props without updating Figma, the web library notes and the docs.
- Do not add a dependency without asking.
