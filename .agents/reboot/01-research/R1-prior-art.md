# R1 Prior art and patterns

Question: Which existing patterns, packages and official guidance should the reboot reuse for the calendar,
design tokens, the modal wrapper, per-feature wiring, QR/PIN references and architecture?

Method:
- Read the repo files named in `00-README.md`, `00-parallel-protocol.md`, `01-research/README.md` (R1 only) and the
  current code they point at (`lib/ui/core/**`, `lib/routing/router.dart`, `lib/config/dependencies.dart`,
  `lib/ui/login/widgets/login_screen.dart`, `lib/domain/use_cases/check_location_use_case.dart`).
- pub.dev JSON API (`/api/packages/<name>`, `/score`) for versions, SDK constraints and licences. Checked against
  Dart 3.8.1 / Flutter 3.32.8 and the SDK checkout `~/develop/flutter-3.32.8`.
- GitHub raw files and shallow clones (in the scratchpad only) of `aleksanderwozniak/table_calendar`,
  `SimformSolutionsPvtLtd/flutter_calendar_view`, `flutter/samples` (Compass app), `gskinnerTeam/flutter-wonderous-app`,
  `canopas/canopas_unity`, `Umerjamshaid/Attendance-app`.
- Official docs fetched as HTML (docs.flutter.dev, api.flutter.dev, pub.dev docs, developer.android.com).
- Web search was used to find candidates only. Every claim below comes from a page or file I then opened. Where
  I could only see a search snippet, it is under "Unverified".

All "accessed" dates are **2026-12-17**. "No build was run": I did not run `pub get` or a build (R1 is documents only).

Two things to keep in mind when reading the references:
- docs.flutter.dev says "documentation reflects Flutter 3.50" (page footer, last updated 2026-05-05) and the
  Compass sample imports `cupertino_ui` / `material_ui` (`flutter/samples` `router.dart:5`, `colors.dart:5`). Our
  SDK is 3.32.8 and must import `package:flutter/material.dart` (`.agents/rules/flutter-code.md`). Take ideas,
  never copy imports.
- Several newer packages now depend on `material_ui`, for example `go_router` 18.x, `pinput` 7.x,
  `calendar_date_picker2` 4.x (pub.dev API, 2026-12-17). Those are all rejects for this SDK.

---

## 1. One reusable month calendar

### Findings

- The web calendar is **hand-built**, Sunday-first, 7 columns: leading blanks are `firstDay.getDay()` and the number of
  rows is `ceil((firstDay.getDay() + daysInMonth) / 7)` — source: `../Web/client_web/scan.html:10386-10417`
  (Riwayat) and `scan.html:11435-11439` (Jadwal); grid `repeat(7, 1fr)` at `scan.html:1374`.
- A web cell is a rounded card (radius 14, `min-height: 46px`, border, shadow, gradient per status) with the day
  number centred and a status badge absolutely positioned at bottom-right — source: `scan.html:1387-1404`,
  `1440-1460`. The badge font is 9 px there, which `ui-design.md` forbids (min 11 sp), so the Flutter cell must
  not copy it. The Jadwal cell is the same shape with other classes (`scan.html:1117-1206`).
  So both calendars need: Sunday-first grid, per-cell custom content, tap callback, no built-in header
  (the web header is its own `‹ month-year-picker ›` row, `scan.html:8288-8294`, `8376-8382`).
- **`table_calendar`** 3.3.0 (2026-10-01), 3,326 likes, licence Apache-2.0 — source: pub.dev API
  `https://pub.dev/api/packages/table_calendar` and `/score`, accessed 2026-12-17.
  - SDK constraint `>=3.0.0 <4.0.0`, no Flutter constraint; dependencies `intl`, `simple_gesture_detector` only, so no
    Android code and no `minSdk` issue (pubspec in the same API response).
  - **`3.3.0` needs `intl >=0.20.3 <0.21.0`**; `3.2.1` (2026-08-09) and `3.2.0` need `intl ^0.20.0` — same API,
    `versions[]`. Flutter 3.32.8's `flutter_localizations` pins `intl: 0.20.2` —
    `~/develop/flutter-3.32.8/packages/flutter_localizations/pubspec.yaml:14`. Our `pubspec.yaml` has `intl: any`
    and `flutter_localizations` from the SDK. So **3.3.0 should fail to resolve** and the newest candidate is
    **3.2.1** (not run, see Unverified). `4.0.0-dev.1` needs Dart `>=3.13` — reject.
  - Sunday-first is the default: `startingDayOfWeek = StartingDayOfWeek.sunday`
    (`lib/src/table_calendar.dart:246`, commit `514bbb87fb`, 2026-10-01).
  - Per-cell customisation is `CalendarBuilders` (`defaultBuilder`, `todayBuilder`, `outsideBuilder`, `markerBuilder`,
    `dowBuilder`, `headerTitleBuilder`, …) taking `(context, DateTime day, DateTime focusedDay)` —
    `lib/src/customization/calendar_builders.dart:37-88`. The only generic `T` is for events
    (`eventLoader`, `markerBuilder`). Data for the cell must be looked up by date outside the widget.
  - Fixed row height by default: `rowHeight = 52.0` (`table_calendar.dart:240`). We need rows that grow with text
    scale 1.3 at 320x568 (`ui-design.md`).
  - It has its own header, swipe paging, format button and focused/selected day state, all unused by the web design.
  - Cells carry `Semantics` (`lib/src/widgets/cell_content.dart:55,170`).
- **`calendar_view`** 2.0.0 (2026-03-17), MIT, 1,002 likes; SDK `>=2.15.0 <4.0.0`, Flutter `>=1.17.0`, depends on
  `flutter` only — pub.dev API. `MonthView` has `cellBuilder(date, events, isToday, isInMonth, isSelected, hide…)`
  (`lib/src/typedefs.dart:9-15`), `cellAspectRatio` (default 0.55) and configurable `startDay`
  (`month_view_style.dart:23-26`, **default Monday**). It needs a `CalendarControllerProvider` above it
  (`month_view.dart:157,180`) and wraps data in `CalendarEventData<T>`. Heavier than we need; the builder
  signature and the aspect-ratio approach are the useful ideas.
- **`calendar_date_picker2`** 4.0.0 and **`flutter_calendar_carousel`** 4.0.x depend on `material_ui`
  (pub.dev API) and `syncfusion_flutter_calendar` 35.x needs Flutter `>=3.44` and licence is not an OSI one
  (`license:unknown` in `/score`; commercial terms) — all unusable here.
- Real app using a package: **`canopas/canopas_unity`** (leave management, commit `baddb47`, 2026-01-06)
  uses `TableCalendar` with `startingDayOfWeek: sunday`, only a `headerTitleBuilder` override and a theme-level
  `calendarStyle` — `lib/ui/shared/who_is_out_card/who_is_out_card.dart:101-141`, `pubspec.yaml:49`
  (`table_calendar: ^3.1.3`). Its look is the package's default (day circles), i.e. the case where the package
  fits. **No licence file** in the repo root (listing via GitHub API) → ideas only.
- I found no open-source HR/attendance app with a hand-written `MonthCalendarGrid`-like widget. That absence is
  not evidence either way.

### Verdicts

- `table_calendar` as the base of Riwayat/Jadwal: **reject.** Reason: every visual part of the web cell (gradient
  card, badge, radius, per-status colours) would be replaced through builders, the header/paging/format code is
  unused, row height is fixed, and 3.3.0 conflicts with the SDK-pinned `intl`. Keep 3.2.1 as a documented fallback only
  if T2 cannot build the grid in reasonable time (it would then need human approval and `tool/verify.sh`).
- `calendar_view` as a package: **reject** (controller/event wrapper, default Monday). Its `cellBuilder`
  signature and aspect-ratio cell: **adapt** (idea only).
- Hand-written `MonthCalendarGrid<T>`: **adopt.** Proposed contract, matching `03-kit/README.md` reuse rule 3:
  `MonthCalendarGrid<T>({required int year, required int month, required T? Function(DateTime) dataFor,
  required Widget Function(BuildContext, DateTime date, T? data) cellBuilder, ValueChanged<DateTime>? onDayTap})`.
  Sunday-first by `date.weekday % 7` (Dart `DateTime.weekday` is 1=Mon…7=Sun, so Sunday → 0). Leading blanks
  and row count exactly as `scan.html:10393,10417`. A weekday header row whose seven labels come from the web via R3 (not decided here). Build with `Row`s of `Expanded` cells or `Table`, not a scrolling `GridView`
  (the dialog body already scrolls). Cell minimum height 46 dp from `scan.html:1389`, growing with text scale.
  The grid wraps each cell in `Semantics(button: onDayTap != null, label: <date text from a strings file>)`.
  Header stays a separate widget (`CalendarMonthBar`, already in the catalogue).
- `canopas_unity` code: **reject** copying (no licence); fact that a shipped leave app uses `table_calendar` default
  look: noted, no change.

---

## 2. Design tokens out of widgets

### Findings

- Official: `ThemeExtension` is "an interface that defines custom additions to a ThemeData … subclass, define fields
  (e.g. Colors), implement `copyWith` and `lerp`" — `https://api.flutter.dev/flutter/material/ThemeExtension-class.html`,
  accessed 2026-12-17.
- Our code already does this for gradients, radii, shadows, scrim: `lib/ui/core/themes/app_theme.dart:7-68`, installed
  at `:145`. `lerp` snaps (`:108-111`), acceptable because the app is light-only (D6).
- Still outside tokens, just in the two files I read: `arsita_dialog.dart:43` (margin 14/16), `:56` (padding),
  `:67-70,77-80` (font sizes 18, 12 and weights), `:38` (0.88 height factor), `:16` (maxWidth 420),
  `:89` tooltip `'Tutup'`; `app_theme.dart:192-203` re-states radius `12` that already exists as `fieldRadius`
  (`:53`); `login_screen.dart` has `fontSize: 20`, `BorderRadius.circular(10)`, `Colors.white`, `Colors.transparent`
  (≈ `:230-245`, `:395-430`). These match the leaks the kit README counts.
- **Compass** (`flutter/samples` `compass_app`, `router.dart` last commit `12a1916229`, 2026-11-11, BSD-style licence
  in the file header and `LICENSE`): `ui/core/themes/colors.dart` = `abstract final class AppColors` with `static const`
  colours **plus** `ColorScheme`s; `dimens.dart` = `abstract final class Dimens` with constants and `Dimens.of(context)`
  returning mobile/desktop sets by width (`dimens.dart`). No `ThemeExtension`, and the code still contains raw
  `Colors.white` / `Colors.red` inside `colors.dart` (the token file, so allowed).
- **Wonderous** (`gskinnerTeam/flutter-wonderous-app`, MIT, commit `90f5dc37cc`, 2026-12-15):
  `lib/styles/styles.dart` defines one `AppStyle` object with sub-objects `_Text` (`:53`), `_Times` (`:197`),
  `_Corners` (`:207`), `_Sizes` (`:214`), `_Insets` (`:222`, takes a scale), `_Shadows` (`:237`), colours in
  `lib/styles/colors.dart`. This is the most complete public example of "spacing, radii, durations, text, sizes all
  tokens".
- Guards, all checked on pub.dev API:
  - `design_token_lints` 0.9.0 (MIT) and `flutter_design_guard` 0.1.3 (BSD-3): SDK `^3.11` / `>=3.11.0` and analyzer
    13–14 → cannot run on Dart 3.8.1.
  - `custom_lint` 0.8.1 (Apache-2.0): needs `analyzer ^8.0.0`; `0.7.5` needs `^7.0.0`. The SDK's own tooling uses
    `analyzer 7.3.0` (`~/develop/flutter-3.32.8/packages/flutter_tools/pubspec.yaml:72`). Last release 2025-09-09.
    `prism_lints` 0.1.0 (MIT, 0 likes, 2026-11-03) builds on it. A search snippet of its pub.dev page says `dart analyze` does not run
    custom_lint plugins, so a separate command is needed (page not opened; Unverified #11).
  - `very_good_analysis` newest usable on this SDK is 9.0.0; it has no colour/size rule either.
  - `flutter_lints` has no hardcoded-colour rule (I found none in its docs; see Unverified).
- Important for the protocol: **agents may not run `tool/verify.sh`** (`00-parallel-protocol.md`, Rules while running
  §5). A shell guard that lives only in `verify.sh` is therefore seen by a track agent only at the human gate.

### Verdicts

- Colours, gradients, radii, shadows in `ArsitaTheme` (+ `AppColors`): **adopt** (exists; move the remaining literals).
- Spacing, sizes, durations, text styles as `abstract final class` constants (`AppSpacing`, `AppSizes`, `AppMotion`,
  `AppText`): **adapt** the Wonderous/Compass layout (own code, ideas only). Not as ThemeExtension: they do not vary
  by theme, and const access is simpler and testable.
- Compass `Dimens.of(context)` width switching: **reject** — `ui-design.md` says 1 dp = 1 CSS px, no scaling by width.
- `design_token_lints`, `flutter_design_guard`: **reject** (Dart 3.11+).
- `custom_lint` / `prism_lints`: **reject** for now: new dev dependency, analyzer-plugin churn, separate command,
  and it would need the human's package approval.
- Own guard: **adopt** `tool/check_tokens.sh` from `03-kit/README.md` **and adapt it by also adding a Dart test**
  (for example `test/tool/token_guard_test.dart`) that reads `lib/ui/**` with `dart:io` and applies the same patterns
  and the same `tool/token_allowlist.txt`. Reason: `tool/flutterw test` is run by every track (protocol §5); the shell
  script is not. Patterns to cover beyond the README list: `Color.fromARGB(`, `Color.fromRGBO(`, `Color(` with a
  decimal argument, `EdgeInsets.`(`all|symmetric|only|fromLTRB`) with numeric literals, `SizedBox(width|height: <n>`,
  `fontSize:`, `BorderRadius.circular(`, `Duration(milliseconds`, and `Text('…')` with an Indonesian sentence. Each
  allowlist line carries a reason. F0 decides the exact regexes; the README's heuristic for strings stays a heuristic.

---

## 3. One modal wrapper, and overlay routes inside `go_router`

### Findings

- Today: `ArsitaDialog` is a **body widget**, not a route (`arsita_dialog.dart:8-27`): gradient header, scrollable
  body, footer slot, optional close. The footer is already **outside** the scroll area
  (`:99-116`), so the "sticky footer" gap listed in `03-kit/README.md` is already met. A full-screen variant does not
  exist (`maxWidth` 420, max height `0.88 × screen`, `:16,38`).
- Two ways it is shown today:
  1. As a router page: `buildArsitaOverlayPage` (`router.dart:29-46`) returns a `CustomTransitionPage` with
     `opaque: false`, `barrierDismissible: true`, scrim colour, label, fade. Fields exist in go_router 17.0.0:
     `~/.pub-cache/hosted/pub.dev/go_router-17.0.0/lib/src/pages/custom_transition_page.dart:23-26`
     (`opaque = true`, `barrierDismissible = false`, `barrierColor`, `barrierLabel`); doc comment on `opaque` at `:68-70`
     ("routes behind will not be built" when opaque).
  2. As an imperative dialog via `showDialog`: `arsita_confirm_dialog.dart:41`, `account_overlay.dart:56`.
- The comment at `router.dart:27-30` states the reason for 1: "so router redirects (such as the location integrity
  gate) automatically cover it".
- go_router docs: custom transitions are made by giving `GoRoute` a `pageBuilder` that returns a `CustomTransitionPage`
  — `https://pub.dev/documentation/go_router/latest/topics/Transition%20animations-topic.html`, accessed 2026-12-17.
  Child routes in `routes:` are shown on top of the parent — Configuration topic, same site.
- `barrierDismissible` on `CustomTransitionPage` was a known no-op until go_router 6.0.3 fixed it
  (search result for the commit "Make barrierDismissible work (#3026)" on `flutter.googlesource.com`; page not
  re-opened → see Unverified for details). We are on 17.0.0, which has the fields.
- A flutter/flutter issue reports that routes beneath a dialog-like `CustomTransitionPage` are not animated as one
  might expect (`https://github.com/flutter/flutter/issues/131157`, seen as a search result; I did not read the
  thread → Unverified).
- Semantics: Flutter's own dialogs mark the title with `namesRoute` and the dialog scope
  (`~/develop/flutter-3.32.8/packages/flutter/lib/src/material/dialog.dart:822` and `:914-916` for `AlertDialog`/
  `Dialog` content). `ArsitaDialog` has **no** `Semantics` at all (`rg Semantics lib/ui/core/widgets` returns nothing),
  so TalkBack is not told a dialog opened or what it is called.
- Route constants in `lib/routing/routes.dart:3-22` hold both a `…Relative` and an absolute path per screen. Overlay
  screens are children of `Routes.home` (`router.dart:176-241`).

### Verdicts

- Keep **one** `ArsitaDialog` as the visual wrapper for every web popup: **adopt** (matches `03-kit/README.md` reuse
  rule 5).
- Screens that are popups in the web (Riwayat, Jadwal, Pengajuan, Slip Gaji, Akun) stay **routes** built by a single
  `buildArsitaOverlayPage`: **adopt**. Reason: the gate redirect covers them (`router.dart:98-126`) and the system back
  button closes them through go_router.
- Transient confirms (logout, "hubungi SDM") with `showDialog`: **adapt** — keep `showDialog` but only through one
  helper (for example `showArsitaDialog`) so scrim, barrier label and semantics are set in one place. Whether an open
  `showDialog` survives a gate redirect is **not verified** (Unverified #3); until a test shows it is covered, avoid
  `showDialog` for anything that can be open while the gate may flip.
- Add to `ArsitaDialog` (F0): `Semantics(scopesRoute: true, explicitChildNodes: true)` plus `namesRoute` on the title,
  a `fullScreen` flag (no max width/height, SafeArea), and tokens for the literals above. **adapt** (Flutter's own
  dialog is the model, not the code).
- Move `buildArsitaOverlayPage` and `_RouteViewModelHost` out of `router.dart` into a public file under `lib/routing/`
  (see section 4). **adopt** (needed so feature route files can import them without a circular import).
- go_router package alternatives or dialog packages: **reject** (nothing needed).

---

## 4. Routes and providers per feature, without merge conflicts

### Findings

- Compass: **one** central `router.dart` with all routes (`flutter/samples` `compass_app/app/lib/routing/router.dart`);
  view models are created in the route builder, as in our `router.dart:127-241`. Its docs say the `ui/` folder is by
  feature and `data/` by type — `https://docs.flutter.dev/app-architecture/case-study` (Package structure).
- `canopas_unity`: one `lib/app_router.dart` of **491 lines** with admin and user routes (GitHub clone, commit `baddb47`),
  no per-feature split. This is the file that would conflict across five parallel tracks.
- go_router accepts a plain list: `GoRouter(routes: [ … ])` and `GoRoute(routes: [ … ])` take `List<RouteBase>` (Configuration
  topic, go_router docs). Spreading `...homeRoutes` into the list is therefore ordinary Dart. `provider` accepts a
  `List<SingleChildWidget>`; ours is already assembled that way (`lib/config/dependencies.dart:34,65,93`).
- Packages that do it for you (pub.dev API, accessed 2026-12-17):
  `app_features` 1.2.1 (MIT, 11 likes, depends on `go_router`, class `Feature` with `routes`),
  `go_router_modular` 5.6.0 (BSD-3, 35 likes, brings its own DI and depends on `web`, `go_transitions`, `event_bus`),
  `go_router_aggregator` (build_runner generator; seen only in search results).
- In our code the overlay routes are **children of `/`** (`router.dart:176-241`) and use two private/shared helpers
  in `router.dart`: `_RouteViewModelHost<T>` (`:48-79`, private) and `buildArsitaOverlayPage` (`:29`).
  `Routes` constants are in F0's `routes.dart`, so a track cannot add a path without a change request.

### Verdicts

- Hand-written per-feature functions: **adopt**. Concretely (F0 stubs, tracks fill):
  `List<RouteBase> recordsRoutes()` in `lib/routing/feature_routes/records_routes.dart` returning **relative** child routes
  of `Routes.home` (`riwayat`, `jadwal`, …), and `List<SingleChildWidget> recordsProviders()` in
  `lib/config/feature_providers/records_providers.dart`. `router.dart` spreads them into `GoRoute(path: home).routes`;
  `dependencies.dart` spreads providers into `_sharedProviders`' sibling list. Login/gate routes stay top-level in
  `router.dart` (T5 owns the screens, F0 owns the route). No redirect logic in feature files.
- F0 must, before `kit-v1`: (a) make `_RouteViewModelHost` and `buildArsitaOverlayPage` public in
  `lib/routing/route_helpers.dart`; (b) predeclare **every** path constant the five tracks need in `routes.dart`
  (otherwise each new screen is a change request); (c) keep `enableDebugRoutes` handling in `router.dart`.
- `app_features`, `go_router_modular`, `go_router_aggregator`: **reject.** A new dependency (needs G1 approval),
  its own DI/lifecycle, or code generation, to solve a problem two spread operators solve.
- Provider ordering: `ChangeNotifierProvider`/`Provider` create lazily by default, so a feature list can read
  providers declared elsewhere with `context.read` inside `create`. (Documented behaviour of `provider`; I did not re-open
  the page — see Unverified #6.) A feature provider must still not be read by another feature (ownership).

---

## 5. Reference apps: QR attendance with anti-spoofing, and PIN keypads

### Findings: anti-spoofing

- Android: `Location.isMock()` (API 31) replaces `isFromMockProvider()` (API 18, deprecated in 31); the page adds
  that "the user may have a good reason for mocking" so reject only when essential —
  `https://developer.android.com/reference/android/location/Location`, accessed 2026-12-17.
- Public Flutter attendance apps I could open are small and unlicensed. **`Umerjamshaid/Attendance-app`** (no licence,
  commit `0b69293`, 2026-12-16, 3 stars) rejects a fix when `position.isMocked` and checks accuracy —
  `attendance/lib/services/location_service.dart:81-82`, `attendance/test/services/location_service_test.dart:61`.
  That is the whole defence. **`mrezkys/flutter_presence`** (197 stars, no licence, last push 2022-05-15) is GetX +
  Firebase geolocation, not anti-spoofing. `FlutterX88/attendance_system` is GPL-3.0 → do not read for reuse.
- Our app already does more: mock flag (`check_location_use_case.dart:74`), fix age on a monotonic clock
  (`:97`), developer-option/ADB signals through a `MethodChannel` (`CLAUDE.md`, Architecture).
- A DEV Community article argues `isMock` alone is "security theater" because rooted devices with Magisk modules,
  smali patching or emulators can hide it, and recommends server-checked Google Play Integrity with a nonce —
  `https://dev.to/alex_g_aeeb05ba69eee8a4fd/flutter-security-why-ismocklocation-is-dead-in-2026-and-how-to-fix-it-2odn`
  (opinion piece, one author, no measurements; accessed 2026-12-17).
- `safe_device` 1.4.1 (MIT, 388 likes, pub.dev API) is a mock-location/root check plugin. I did not read its source or
  Android `minSdk`.

### Findings: PIN keypads

- Our current keypad (`lib/ui/login/widgets/login_screen.dart`): `_PinKeypad` (`:319`), `_KeypadKey` (`:376-440`) with
  `Semantics(button: true, enabled:, label:)`, `HapticFeedback.selectionClick()` (`:175-186`), `minHeight: 54`, dots
  field with `Semantics(label: 'PIN n dari 6 digit')` (`:214`). Weak points I can see by reading:
  the key's meaning is decided by comparing the glyph string (`'⌫'`, `'C'`) to pick the label (`:384-392`), the
  `InkWell` inside a `Semantics(button)` may create a second node, and colours/sizes are literals. Whether TalkBack
  reads it twice is not tested.
- `pin_code_fields` 9.5.2 is the newest line that fits the SDK (10.x uses `material_ui`); MIT, 2,393 likes. It is a **text
  field**-style input. Its changelog lists `semanticHintBuilder` (9.3/9.4) and "hide the invisible input from screen
  readers" (10.1.1) — `https://pub.dev/packages/pin_code_fields/changelog`. `pinput` 6.0.2 is the newest fitting (MIT).
- `onscreen_keypad` 1.1.0 (MIT, 4 likes): on-screen keypad with controller, `PinIndicator` dots, per-key haptics,
  `KeypadTheme`, **shuffled keys** against shoulder-surfing — `https://pub.dev/packages/onscreen_keypad`. `pin_plus_keyboard`
  3.0.2 has `license:unknown` in `/score` → cannot be used.
- Flutter: `HapticFeedback` is "intentionally terse … not suitable for precise control" —
  `https://api.flutter.dev/flutter/services/HapticFeedback-class.html`. Flutter's accessibility tests include
  `androidTapTargetGuideline` (48x48), `iOSTapTargetGuideline` (44x44), `labeledTapTargetGuideline` and
  `textContrastGuideline` — `https://docs.flutter.dev/ui/accessibility/accessibility-testing`.

### Verdicts

- Keep our own **local defences**, no new plugin: **adopt** (D7 says unchanged). `safe_device`: **reject** (unread,
  duplicates our channel). Play Integrity: **reject for the prototype**, and **adapt as a note for the API team**:
  server-side attestation and nonce is the only layer an on-device check cannot give. Put it in
  `api-requirements.md` only via a change request; R1 does not edit it.
- `Umerjamshaid/Attendance-app`: **reject** as a model (weaker than ours, no licence). Nothing to adopt.
- PIN keypad: **adapt** the current widget into the kit's `PinKeypad` + `PinDots`: key type as an enum (digit, backspace,
  clear) so labels do not depend on glyph strings; `ExcludeSemantics` on the dots with one summary label; semantic
  labels from the strings file; haptic call behind a small callback so tests can intercept; 48 dp minimum from tokens.
  Tests: `meetsGuideline(androidTapTargetGuideline)` and `labeledTapTargetGuideline` at 320x568 / text scale 1.3.
- `pin_code_fields`, `pinput`: **reject** (text-input components, not a keypad; the web has no system keyboard).
  `pin_plus_keyboard`: **reject** (no licence). `onscreen_keypad`: **reject** the package; **reject** key shuffling
  for now (not in the web, `00-README.md`: copy first, redesign later) but note it as a future hardening idea.

---

## 6. Official Flutter guidance behind these choices

| Choice | Page (accessed 2026-12-17) | What it says |
| --- | --- | --- |
| UI/data layers, MVVM, views without logic | `https://docs.flutter.dev/app-architecture/guide` and `…/recommendations` | UI layer = views + view models, data layer = repositories + services; "Do not put logic in widgets" is "Strongly recommend" |
| Repository pattern, DI with `provider` | `…/recommendations` | both "Strongly recommend"; `go_router` "Recommend" ("preferred way to write 90% of Flutter applications") |
| `Command` objects | `…/recommendations`, `…/design-patterns/command` | "Recommend"; a command wraps a method and tracks running/complete/error |
| Immutable models | `…/recommendations` | "Strongly recommend" (it also suggests `freezed`; we do not add it) |
| Domain layer / use cases | `…/recommendations` | "Conditional": only for complex logic. We already have three use cases; keep, do not add more without need |
| Folder layout: `ui/<feature>/{view_models,widgets}`, `ui/core`, `data/` by type, `testing/` | `…/case-study` (Package structure) | Matches our tree, including `testing/fakes` |
| Testing each layer with fakes | `…/case-study/testing` | view-model tests use fake repositories, no Flutter test framework needed |
| `ThemeExtension` | `https://api.flutter.dev/flutter/material/ThemeExtension-class.html` | see section 2 |
| Custom page transitions | go_router `Transition animations` topic | see section 3 |
| Accessibility checks in tests | `https://docs.flutter.dev/ui/accessibility/accessibility-testing` | see section 5 |

Notes:
- The docs say "Do not put logic in widgets" but allow "simple if-statements", animation, layout by screen size and "simple
  routing logic". The kit rule "views hold no logic" is stricter and fine.
- The guide's "Use go_router" and "provider" match `flutter-code.md`. Nothing in these pages conflicts with the
  project rules.

---

## Verdict summary

| Item | Verdict |
| --- | --- |
| `table_calendar` as calendar base | reject (fallback 3.2.1 only with approval) |
| `calendar_view`, other calendar packages | reject; builder + aspect-ratio idea: adapt |
| Hand-written `MonthCalendarGrid<T>` | **adopt** |
| `ArsitaTheme` for colours/radii/shadows | adopt |
| `AppSpacing` / `AppSizes` / `AppMotion` / `AppText` const classes | adapt (Wonderous/Compass layout) |
| Token lint packages (`design_token_lints`, `flutter_design_guard`, `custom_lint`, `prism_lints`) | reject |
| Shell guard + Dart test guard with allowlist | adopt / adapt |
| One `ArsitaDialog`, overlay routes via one `buildArsitaOverlayPage` | adopt |
| `showArsitaDialog` helper around `showDialog` | adapt |
| `ArsitaDialog` semantics + `fullScreen` + tokens | adapt |
| Per-feature `List<RouteBase>` / `List<SingleChildWidget>` functions | adopt |
| `app_features`, `go_router_modular`, `go_router_aggregator` | reject |
| On-device checks as they are; Play Integrity as an API-team note | adopt / reject for prototype |
| `safe_device`, `Umerjamshaid/Attendance-app` | reject |
| `PinKeypad` extracted from login with enum keys and tests | adapt |
| `pin_code_fields`, `pinput`, `pin_plus_keyboard`, `onscreen_keypad` (and key shuffling) | reject |

## Impact on this project

- **F0** (`lib/ui/core/**`, `routing/`, `dependencies.dart`, `tool/`, `test/ui/core/**`):
  1. Add `MonthCalendarGrid<T>`, `CalendarMonthBar`, `PinKeypad`, `PinDots` as in sections 1 and 5.
  2. Add `AppSpacing`, `AppSizes`, `AppMotion`, `AppText`; move the literals in `arsita_dialog.dart` and the login keypad.
  3. Give `ArsitaDialog` semantics and a `fullScreen` option; correct `03-kit/README.md`: the sticky footer already exists.
  4. Create `lib/routing/route_helpers.dart` (public `buildArsitaOverlayPage`, `RouteViewModelHost`), declare all path
     constants, create the feature route/provider stubs as list-returning functions.
  5. Write the token guard both as `tool/check_tokens.sh` and as a Dart test.
  6. Do **not** add `table_calendar` or any lint package to `pubspec.yaml`.
- **T2:** builds both calendars on `MonthCalendarGrid<T>` and does not import any calendar package.
- **T5:** owns the visual of login; the keypad moves to the kit, so T5 consumes `PinKeypad`.
- **T4:** consumes `PinKeypad` for the payslip PIN.
- **Human at G1:** nothing to approve from R1 (no new package recommended). If you prefer a package for the calendar,
  the only candidate is `table_calendar` **3.2.1**, pinned exactly, and you must run
  `tool/flutterw pub get` and `tool/verify.sh` yourself.

## Unverified

1. That `table_calendar` 3.3.0 fails to resolve and 3.2.1 resolves in this project. Inferred from constraints
   (`intl >=0.20.3` vs SDK `intl 0.20.2`); no `pub get` was run. The human can check with
   `tool/flutterw pub add table_calendar:3.2.1 --dry-run` in a scratch copy.
2. Whether `table_calendar` cells can be made to meet the 320x568 / text scale 1.3 rule with builders alone. I did not
   build one; the objection is the fixed `rowHeight` default and the amount of overriding, not a failed test.
3. Behaviour of an open `showDialog` when the integrity gate redirects, and whether tapping the barrier on a
   `CustomTransitionPage` pops the go_router page cleanly in 17.0.0. Needs a widget test in F0 (`router_test`).
4. Details of go_router 6.0.3's `barrierDismissible` fix, flutter/flutter issue 131157, and whether
   `educate-app/Attendo-Mobile` really invalidates a per-student QR after use: only seen as search snippets.
5. `msaiflanwr/flutter-presensi-app` (GitLab, "Attendance App with Fake GPS Detector"): the project page redirected
   and the API returned 404 for the path, and my clone hung and was stopped. Not evaluated.
6. `provider` lazy-creation behaviour (I rely on the package's documented default; page not re-opened). The existing
   `dependencies.dart` already depends on it.
7. `safe_device` and Google Play Integrity: Android `minSdk`, behaviour on API 21–22 and licence terms of Play
   Integrity were not checked.
8. Whether `flutter_lints` 6.0.0 or Dart's built-in lints include any rule for literal colours or sizes: I saw none in
   the rule lists I read but did not search the full list.
9. Whether the existing login keys are announced twice by TalkBack (`Semantics(button)` around `InkWell`). Needs
   `meetsGuideline` tests or a device.
11. The `prism_lints` / `custom_lint` command detail above (search snippet only).
10. Exact pixel values of any web style beyond the three CSS blocks quoted here; that is R3's job.
