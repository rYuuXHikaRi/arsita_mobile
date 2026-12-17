# R2 Platform and package feasibility

Question: Which package versions, Flutter 3.32.8 / Dart 3.8.1 APIs, bundled Inter font weights/glyphs, and bundled holiday data model work on fixed Android 5.0 (API 21) and Flutter 3.32.8 without breaking `tool/verify.sh`?

Method: Inspected repository configuration (`pubspec.yaml`, `pubspec.lock`, `android/app/build.gradle.kts`, `.agents/docs/compatibility.md`, `.agents/rules/*.md`, `.agents/Design/foundations.md`, `lib/ui/core/themes/app_theme.dart`, `lib/ui/core/widgets/arsita_select_field.dart`, `assets/fonts/*`, `../Web/client_web/scan.html`, `../Web/client_web/data/holidays-id.json`), the local Flutter 3.32.8 SDK source (`$HOME/develop/flutter-3.32.8/packages/flutter/lib/src/`), local `~/.pub-cache`, web search (`pub.dev`, `docs.flutter.dev`, GitHub), and `pub.dev` JSON API / package tarballs (`pubspec.yaml`, `android/build.gradle*`, `CHANGELOG.md`, `LICENSE`) on 2026-12-17. No builds or `pub` mutations were run.

## Findings

### 1. Packages a later track might want (API 21 + Flutter 3.32.8 / Dart 3.8.1)

- **`table_calendar` (`3.2.1` vs `3.3.0` / `4.0.0-dev.1`)**:
  - `3.2.1` (published 2026-08-09) is pure Dart (`environment: {sdk: '>=3.0.0 <4.0.0'}`, `dependencies: {intl: ^0.20.0, simple_gesture_detector: ^0.2.0}`) with no Android plugin directory (`example/` only), so it imposes no Android `minSdk` bump and matches `pubspec.lock`'s `intl: 0.20.2` (`pubspec.lock:272-279`).
  - `3.3.0` (published 2026-10-01) raises `intl` to `>=0.20.3 <0.21.0`; `4.0.0-dev.1` (2026-11-25) requires `sdk: '>=3.13.0 <4.0.0'` and `material_ui` (incompatible with Dart 3.8.1 / Flutter 3.32.8).
  - Source: `https://pub.dev/packages/table_calendar/versions/3.2.1`, `https://pub.dev/api/packages/table_calendar`, `pub.dev` `table_calendar-3.2.1.tar.gz` (`pubspec.yaml`, `CHANGELOG.md`), accessed 2026-12-17, licence Apache-2.0.
  - Note: `.agents/reboot/03-kit/README.md:50-51,72` and `.agents/reboot/04-tracks/F0-foundation.md:55` already specify building a generic `MonthCalendarGrid<T>` widget directly.

- **Audio packages for success/error sound (D3)**:
  - **`audioplayers` `6.6.0` + `audioplayers_android` `5.2.1`**: Last release line supporting `flutter: >=3.27.0` (`sdk: ^3.6.0`). `audioplayers_android` `5.2.1` (`android/build.gradle`) sets `minSdkVersion 19`, `compileSdk 35`, `JavaVersion.VERSION_1_8`, using Android `MediaPlayer`. `audioplayers` `6.7.0+` requires `flutter: >=3.35.0`, `audioplayers_android` `5.3.0` requires `flutter: >=3.44.0`, and the opt-in ExoPlayer backend `audioplayers_android_exo` `0.1.3` sets `minSdkVersion 23` (breaks API 21). — source: `https://pub.dev/packages/audioplayers/versions/6.6.0`, `https://pub.dev/packages/audioplayers_android/versions/5.2.1`, `https://pub.dev/packages/audioplayers_android_exo/versions/0.1.3`, accessed 2026-12-17, licence MIT.
  - **`just_audio` `0.10.6`**: Declares `sdk: ^3.6.0`, `flutter: >=3.27.0`, and `minSdk = 16` in `android/build.gradle.kts`, **but** pulls `androidx.media3:media3-exoplayer:1.4.1` (Media3 1.4.0+ requires Android API 21+) and `audio_session: >=0.1.24 <0.3.0` (`0.2.2` declares `minSdk = 19`), and sets `agpVersion = "9.0.1"` in its plugin buildscript. Heavy for two short sound effects. — source: `https://pub.dev/packages/just_audio/versions/0.10.6`, `https://pub.dev/packages/audio_session/versions/0.2.2`, `https://developer.android.com/jetpack/androidx/releases/media3`, accessed 2026-12-17, licence MIT.
  - **`flutter_ringtone_player` `4.0.0+4`** (`sdk: '>=3.0.3 <4.0.0'`, `flutter: '>=3.3.0'`, `minSdkVersion 16`, licence MIT) targets legacy `compileSdkVersion 33` / `AGP 8.1.3`; `soundpool` is marked discontinued on `pub.dev`. — source: `https://pub.dev/packages/flutter_ringtone_player/versions/4.0.0+4`, `https://pub.dev/packages/soundpool`, accessed 2026-12-17, licence MIT.
  - Built-in Flutter SDK alternative (`HapticFeedback` + `SystemSound.play`) is already used in `lib/ui/scan/widgets/scan_screen.dart:56-59` and matches Decision D3 default (`.agents/reboot/00-README.md:78`, `.agents/reboot/04-tracks/T1-home-scan.md:44`).

- **`url_launcher`**:
  - `url_launcher` `6.3.2` (`sdk: ^3.6.0`, `flutter: >=3.27.0`) is listed in `.agents/docs/compatibility.md:20,33` as build-tested in the 2026-12-14 release APK (currently absent from `pubspec.yaml:10-23`). `6.3.3` requires `flutter: >=3.41.0`.
  - **Transitive API 21 trap**: `url_launcher` `6.3.2` depends on `url_launcher_android: ^6.3.0`. `url_launcher_android` `6.3.20` (`sdk: ^3.7.0`, `flutter: >=3.29.0`) is the **last** version with `minSdkVersion 21` (`~/.pub-cache/hosted/pub.dev/url_launcher_android-6.3.20/android/build.gradle`); `6.3.21` explicitly bumped minimum Flutter to `3.35` and removed Android SDK `<24` support (`CHANGELOG.md`; `6.3.33` in local pub-cache has `minSdk = 24`, `flutter: >=3.44.0`).
  - Source: `https://pub.dev/packages/url_launcher/versions/6.3.2`, `https://pub.dev/packages/url_launcher_android/versions/6.3.20`, `https://pub.dev/packages/url_launcher_android/changelog`, `.agents/docs/compatibility.md:20,33`, accessed 2026-12-17, licence BSD-3-Clause.

- **PDF viewers** (note: Decision D5 & `.agents/reboot/04-tracks/T4-account-payslip.md:36,59` keep payslip PDF viewing out of scope):
  - **`pdfx` `2.11.1`**: `sdk: '>=3.3.0 <4.0.0'`, `flutter: '>=3.29.0'`, `android/build.gradle` `minSdkVersion 16`, `compileSdk 35`. On Android it uses the framework `android.graphics.pdf.PdfRenderer` (`@RequiresApi(Build.VERSION_CODES.LOLLIPOP)`, i.e. API 21+), adding no third-party native PDFium AAR. — source: `https://pub.dev/packages/pdfx/versions/2.11.1`, `pdfx-2.11.1.tar.gz` (`android/src/main/kotlin/io/scer/pdfx/Messages.kt`), accessed 2026-12-17, licence MIT.
  - **`flutter_pdfview` `1.4.5`**: Last 1.x release (`sdk: '>=3.8.0 <4.0.0'`, `flutter: >=3.32.0`), `android/build.gradle` sets `minSdk = 21`, `compileSdk 36`, `JavaVersion.VERSION_17`, and pulls `com.github.marain87:AndroidPdfViewer:3.2.8` via JitPack (supports 16 KB page sizes and API 21+). `flutter_pdfview` `2.0.0` (2026-12-11) requires `flutter: >=3.44.0`, `material_ui`, and `minSdkVersion 28`. — source: `https://pub.dev/packages/flutter_pdfview/versions/1.4.5`, `https://pub.dev/packages/flutter_pdfview/versions/2.0.0`, `https://github.com/endigo/flutter_pdfview`, accessed 2026-12-17, licence MIT.
  - **`pdfrx` `2.1.5`**: Last release for Dart 3.8.1 (`sdk: '>=3.7.0 <4.0.0'`, `flutter: '>=3.29.0'`), `android/build.gradle` sets `minSdk = 21`, `compileSdk = 35`. `2.1.6+` bumps Dart `sdk: >=3.9.0`; `3.x` bumps `flutter: >=3.50.0`. — source: `https://pub.dev/packages/pdfrx/versions/2.1.5`, `https://pub.dev/api/packages/pdfrx`, accessed 2026-12-17, licence MIT.
  - **`syncfusion_flutter_pdfviewer` `31.1.19`**: Last release for Flutter 3.32 (`sdk: ^3.7.0`, `flutter: >=3.29.0`; `35.x` requires `flutter: >=3.35.1+`), but uses a proprietary/Syncfusion Community Licence requiring registration/revenue checks. — source: `https://pub.dev/packages/syncfusion_flutter_pdfviewer/versions/31.1.19`, `https://pub.dev/packages/syncfusion_flutter_pdfviewer/license`, accessed 2026-12-17, licence Syncfusion Commercial / Community.

- **`image_picker`**:
  - `image_picker` `1.2.1` (`sdk: ^3.7.0`, `flutter: >=3.29.0`) is listed in `.agents/docs/compatibility.md:20,32` as build-tested in the 2026-12-14 release APK (currently absent from `pubspec.yaml:10-23`). `1.2.2+` requires `flutter: >=3.35.0`.
  - **Transitive API 21 trap**: `image_picker` `1.2.1` declares `image_picker_android: ^0.8.13`. `image_picker_android` `0.8.13+1` (`sdk: ^3.7.0`, `flutter: >=3.29.0`) is the **last** version with `minSdkVersion 21` (`~/.pub-cache/hosted/pub.dev/image_picker_android-0.8.13+1/android/build.gradle`); `0.8.13+2` removed Android SDK `<24` support and bumped Flutter to `3.35` (`0.8.13+25` in local pub-cache has `minSdk = 24`, `flutter: ">=3.44.0"`).
  - Source: `https://pub.dev/packages/image_picker/versions/1.2.1`, `https://pub.dev/packages/image_picker_android/versions/0.8.13+1`, `https://pub.dev/packages/image_picker_android/changelog`, `.agents/docs/compatibility.md:20,32`, accessed 2026-12-17, licence BSD-3-Clause.
  - Note: Decision D4 and `.agents/reboot/04-tracks/T3-leave.md:54`, `T4-account-payslip.md:59` put profile photos and leave attachments out of scope.

- **`package_info_plus` (needed by T4.3 for Profil app version)**:
  - `package_info_plus` `9.0.1` (published 2026-03-30) declares `sdk: '>=3.3.0 <4.0.0'`, `flutter: '>=3.19.0'`, and `minSdk 19` in `android/build.gradle`. `10.0.0+` requires `flutter: >=3.38.1` / `3.41.0`.
  - Crucially, `package_info_plus: 9.0.1` (and `package_info_plus_platform_interface: 3.2.1`) is **already in `pubspec.lock:368-381`** as a transitive dependency (pulled by `geolocator_linux: 0.2.4`) and was already compiled into the 2026-12-14 release APK. Promoting `package_info_plus: 9.0.1` to a direct dependency adds zero new transitive packages to `pubspec.lock`.
  - Source: `pubspec.lock:368-381`, `~/.pub-cache/hosted/pub.dev/package_info_plus-9.0.1/pubspec.yaml`, `~/.pub-cache/hosted/pub.dev/package_info_plus-9.0.1/android/build.gradle`, `https://pub.dev/packages/package_info_plus/versions/9.0.1`, accessed 2026-12-17, licence BSD-3-Clause.

- **Required human verification commands** (not run by R2; human must run whenever `pubspec.yaml` changes):
  - `tool/verify.sh` (runs `pub get`, `dart format`, `analyze`, `test`, release APK build, and `aapt dump badging` asserting `sdkVersion:'21'` and `android.permission.INTERNET` — `tool/verify.sh:23-54`).
  - Install and smoke-test the resulting APK on the available physical test phone (`adb` target Android 13 / API 33) to verify real-device install, camera QR scanning, GPS/anti-fake-GPS, secure storage, HTTPS to the API, Inter typography, and haptic/system sound.
  - Because Android 13 (API 33) cannot catch API 21-only runtime failures (KeyStore `<23`, Camera2 on 5.0, TLS/CA trust, API 21 emoji coverage, or unguarded framework calls), also smoke-test on an Android 5.0 (API 21) emulator (`system-images;android-21;google_apis;x86_64`) or physical Android 5.x device before declaring API 21 runtime verified (`.agents/docs/compatibility.md:38-39`, `.agents/rules/android-compatibility.md:14`).

### 2. Flutter 3.32.8 / Dart 3.8.1 APIs for planned widgets (and post-3.32 traps)

- **Verified present in local Flutter 3.32.8 SDK (`$HOME/develop/flutter-3.32.8/packages/flutter/lib/src/`)**:
  - Layout & scrolling: `SliverGrid`, `GridView`, `SliverGridDelegateWithFixedCrossAxisCount`, `ScrollController` (`widgets/sliver.dart:702`, `widgets/scroll_view.dart:1872`, `widgets/scroll_delegate.dart:24`, `widgets/scroll_controller.dart:72`).
  - Lifecycle & navigation: `AppLifecycleListener` (`widgets/app_lifecycle_listener.dart:64`, already used in `lib/app.dart:40,72`), `PopScope` (`widgets/pop_scope.dart:83`), `CustomTransitionPage` via `go_router: 17.0.0` (already used in `lib/routing/router.dart:33`).
  - State, overlays & pickers: `ListenableBuilder` (`widgets/transitions.dart:1106`), `OverlayPortal` (`widgets/overlay.dart:1786`), `Dialog` (`material/dialog.dart:53`), `DatePickerDialog` / `showDatePicker` (`material/date_picker.dart:310`), `SegmentedButton` (`material/segmented_button.dart:118`).
  - Accessibility, motion & feedback: `MediaQuery.textScalerOf` / `TextScaler` (`widgets/media_query.dart:1393`), `MediaQuery.disableAnimationsOf` (`widgets/media_query.dart:1634`, already used in `lib/ui/scan/widgets/scan_screen.dart:280,297`), `HapticFeedback` & `SystemSound` (`services.dart`, already used in `lib/ui/scan/widgets/scan_screen.dart:56-59`).
  - Source: local Flutter `3.32.8` SDK (`$HOME/develop/flutter-3.32.8/version`), accessed 2026-12-17, licence BSD-3-Clause.

- **APIs added AFTER Flutter 3.32.8 / Dart 3.8.1 (must NOT be used)**:
  - `package:flutter/material_ui.dart` / `material_ui` package (absent in 3.32.8; `.agents/rules/flutter-code.md:19`).
  - `RadioGroup<T>` (added in **Flutter 3.35**; absent from `$HOME/develop/flutter-3.32.8/packages/flutter/lib/src/`). Use `Radio<T>(value: ..., groupValue: ..., onChanged: ...)` if radios are ever needed.
  - `DropdownButtonFormField(initialValue: ...)` (added in **Flutter 3.35**; `lib/ui/core/widgets/arsita_select_field.dart:39` uses `value:`, which is the valid 3.32.8 parameter).
  - Dart dot-shorthand enum/constructor syntax such as `.start` or `.all(8)` (added in **Dart 3.10 / Flutter 3.38**; fails to compile on `sdk: ^3.8.1`).
  - Source: `https://docs.flutter.dev/release/breaking-changes/radio-group`, `https://docs.flutter.dev/release/release-notes`, `https://dart.dev/language/dot-shorthands`, and grep over `$HOME/develop/flutter-3.32.8/packages/flutter/lib/src/`, accessed 2026-12-17.

### 3. Fonts: bundled Inter weights, serif quotes, and glyphs

- **Bundled Inter weights**: `pubspec.yaml:35-45` bundles `Inter-Regular.ttf` (400), `Inter-SemiBold.ttf` (600), `Inter-Bold.ttf` (700), and `Inter-Black.ttf` (900), all verified via TTF `OS/2` `usWeightClass` (`400`, `600`, `700`, `900`) and `name` table (`Version 4.001;git-9221beed3`, 2,852 mapped codepoints each). Licence: SIL OFL 1.1 (`assets/fonts/LICENSE.txt:1-92`).
- **Web weight mismatches**: While `.agents/Design/foundations.md:56` summarizes the scale as `700–900`, `../Web/client_web/scan.html` also uses `font-weight: 800` (27 occurrences; plus 2 in `css/account.css`, 1 in `index.html`), `950` (5x), `750` (2x), `850` (1x), and `500` (1x in `css/account.css`). Inter static weights cap at `900` (Black), and `500`/`800` are not bundled; Flutter snaps `FontWeight.w800` to `w700` or `w900` and `w500` to `w400` or `w600`.
- **Missing italic & quote serif**: No `Inter-*Italic.ttf` is bundled (`pubspec.yaml:37-44`). `../Web/client_web/scan.html:1598-1599` styles the daily quote with `font-style: italic; font-family: Georgia, "Times New Roman", Inter, sans-serif;` (and lines `2348`, `10212` use `font-style: italic`). Android does not ship Georgia, so `AppText` quote style needs `fontFamily: 'serif'` (falling back to system Noto/Droid Serif) with `FontStyle.italic`.
- **Glyph checks**:
  - Present in bundled `Inter-*.ttf`: ASCII, Indonesian text, `·` (`U+00B7`), `×` (`U+00D7`), `–` (`U+2013`), `—` (`U+2014`), `•` (`U+2022`), `−` (`U+2212`), `⌫` (`U+232B`, used by login keypad `lib/ui/login/widgets/login_screen.dart:338`), and `✓` (`U+2713`).
  - **Missing** from `Inter-*.ttf`: `✔` (`U+2714`) and `✕` (`U+2715`).
  - **API 21 emoji gap**: `../Web/client_web/scan.html` uses Unicode 7.0–14.0 emojis in daily quotes (`scan.html:12894-12896`, e.g. `🤍`, `🧡`, `🪷`, `🫰`, `🫶`) and holiday icons (`scan.html:9076-9095`, e.g. `🕌`, `🦅`, `🧳`, `🛠️`). Inter contains no emoji glyphs; on Android 5.0 (API 21), system `NotoColorEmoji` predates Unicode 8.0–14.0, so newer emojis render as missing-glyph boxes (`□`).
  - Source: `pubspec.yaml:35-45`, `assets/fonts/LICENSE.txt`, TTF binary inspection of `assets/fonts/*.ttf`, `../Web/client_web/scan.html` (grep `font-weight`, `1598-1599`, `9076-9095`, `12894-12896`), `.agents/Design/foundations.md:48-56`.

### 4. Holidays (Decision D2)

- **Source data structure**: `../Web/client_web/data/holidays-id.json` (63 lines, public Indonesian calendar data) has root key `"holidays"` containing **57** objects `{ "date": "YYYY-MM-DD", "name": String, "is_joint": bool }` spanning `2025-01-01` to `2027-12-25`:
  - **2025**: 27 entries (17 national `is_joint: false`, 10 joint leave `is_joint: true`).
  - **2026**: 25 entries (17 national `is_joint: false`, 8 joint leave `is_joint: true`).
  - **2027**: 5 entries (5 fixed national dates `is_joint: false`, 0 joint leave — SKB 3 Menteri 2027 religious/joint dates not yet included).
  - Source: `../Web/client_web/data/holidays-id.json:1-63`.
- **Web behaviour**: `scan.html:9224-9253, 9300-9343` fetches `data/holidays-id.json` locally (no external API), filters `date.startsWith("YYYY-MM-")`, caches per month in `localStorage` for 24h, and when no rows exist for that month (`!cleanRows.length`, lines `9309-9312`) hides the `#liburNasionalRiwayat` summary button without showing an error.
- **Proposed bundled-asset model**:
  - Copy `../Web/client_web/data/holidays-id.json` unchanged to `assets/data/holidays-id.json` (registered in `pubspec.yaml` after G1 confirms D2).
  - Immutable domain model `NationalHoliday({required DateTime date, required String name, required bool isJoint})` loaded once from `AssetBundle.loadString('assets/data/holidays-id.json')` behind `HolidayRepository` (`AssetHolidayRepository` + `FakeHolidayRepository`), indexed by `YYYY-MM` / `YYYY-MM-DD`.
  - **After the last year (2027+) or months with zero entries**: `holidaysForMonth(year, month)` returns an empty list `const []`, matching `scan.html:9309-9312` (hide the national-holiday chip/summary and draw no holiday markers on calendar days, without throwing or showing an error). Updating past 2027 is done by refreshing the bundled JSON asset in a routine app update when SKB 3 Menteri publishes future years.

## Verdicts

- `table_calendar` (`3.2.1`): **reject** — technically works on Dart 3.8.1 / `intl 0.20.2` / API 21, but unnecessary because `03-kit/README.md` specifies a generic `MonthCalendarGrid<T>` tailored to ARSITA's non-scrolling grid and cell builders.
- Audio packages (`audioplayers: 6.6.0` + `audioplayers_android: 5.2.1`, `just_audio: 0.10.6`, `flutter_ringtone_player: 4.0.0+4`): **reject** for default D3 — keep SDK `HapticFeedback` + `SystemSound.play` (`scan_screen.dart:56-59`). If human overrides D3 to require MP3 playback, **adapt** by pinning both `audioplayers: 6.6.0` and `audioplayers_android: 5.2.1` (avoid `audioplayers_android_exo` which requires API 23).
- `url_launcher` (`6.3.2` + `url_launcher_android: 6.3.20`): **adopt** only if a track needs external URL launching (currently none does); must pin `url_launcher_android: 6.3.20` (not `6.3.21+`) in `pubspec.lock`.
- PDF viewers (`pdfx: 2.11.1`, `flutter_pdfview: 1.4.5`, `pdfrx: 2.1.5`, `syncfusion_flutter_pdfviewer: 31.1.19`): **reject** — out of scope per Decision D5 (`POST /v1/payslip` returns 501 `PAYROLL_PENDING`). If added later on Flutter 3.32.8 / API 21, `pdfx: 2.11.1` or `flutter_pdfview: 1.4.5` are the MIT-licensed candidates.
- `image_picker` (`1.2.1` + `image_picker_android: 0.8.13+1`): **reject** — out of scope per Decision D4 and T3/T4 (no photo/attachment endpoints).
- `package_info_plus` (`9.0.1`): **adopt** — already in `pubspec.lock:368-381` and build-tested in the 2026-12-14 APK; promote to a direct pinned dependency (`package_info_plus: 9.0.1`) after G1 approval so T4.3 can display real app version on Profil.
- Flutter 3.32.8 APIs (`SliverGrid`, `GridView`, `ScrollController`, `AppLifecycleListener`, `PopScope`, `ListenableBuilder`, `MediaQuery.textScalerOf`, `MediaQuery.disableAnimationsOf`, `HapticFeedback`, `SystemSound`, `CustomTransitionPage`): **adopt**; post-3.32 APIs (`material_ui`, `RadioGroup`, `DropdownButtonFormField.initialValue`, Dart 3.10 dot shorthands): **reject**.
- Bundled Inter fonts (`400/600/700/900`): **adopt** as-is (`AppText` maps web `800`/`850`/`950` to `w700` or `w900`); **adapt** daily quote serif/italic via system `'serif'` + `FontStyle.italic`; **reject** raw `✔`/`✕` and Unicode >7.0 emojis (use `Icons.*` / `FontAwesomeIcons.*` or bundled PNGs as in `scan.html` `assets/icon/`).
- Bundled `holidays-id.json` model (D2): **adopt** — copy `../Web/client_web/data/holidays-id.json` to `assets/data/holidays-id.json`, model via `HolidayRepository`, and return `[]` silently for months/years with no entries (`2028+`).

## Impact on this project

- **F0 (`pubspec.yaml`, `.agents/docs/compatibility.md`, `lib/ui/core/themes/`)**:
  - After G1 confirms D2 and `package_info_plus: 9.0.1`, add `assets/data/holidays-id.json` to `pubspec.yaml` and optionally promote `package_info_plus: 9.0.1` (pinned, no `^`) for T4.3.
  - Note in `.agents/docs/compatibility.md` that `url_launcher: 6.3.2` and `image_picker: 1.2.1` require transitive Android pins (`url_launcher_android: 6.3.20`, `image_picker_android: 0.8.13+1`) if ever re-added.
  - In `AppText` (`F0.3`), map web `800`/`850`/`950` to bundled `w700`/`w900`, configure quote style with `fontFamily: 'serif'` + `FontStyle.italic`, and avoid `material_ui`, `RadioGroup`, `DropdownButtonFormField.initialValue`, and Dart 3.10 dot shorthands across F0 and T1–T5.
- **T1 (`lib/ui/scan/`, `lib/ui/home/`)**:
  - Keep `HapticFeedback` + `SystemSound.play` (no audio package); replace web emojis in quotes (`scan.html:12894-12896`) with plain text or `FontAwesomeIcons` / `Icons` so Android 5.0 does not show tofu boxes.
- **T2 (`lib/ui/records/`, `lib/data/repositories/`)**:
  - Use F0's `MonthCalendarGrid<T>` (no `table_calendar`), implement `HolidayRepository` reading `assets/data/holidays-id.json` returning `[]` silently past 2027, and render holiday/special-day icons via `FontAwesomeIcons` / bundled PNGs (`natal`, `yesus`, `pancasila`) rather than post-Unicode-6.1 emojis.
- **T4 (`lib/ui/account/`)**:
  - Read app version from `PackageInfo.fromPlatform()` if `package_info_plus: 9.0.1` is approved in G1; otherwise omit version row as specified in `T4-account-payslip.md:45`. Keep PDF viewer out of scope (D5).

## Unverified

- **Runtime execution on Android 5.0 (API 21)**: The available physical test device connected via `adb` runs **Android 13 (API 33)**, and no API 21 AVD/emulator is installed locally. None of the listed packages (including existing `pubspec.lock` dependencies and `package_info_plus: 9.0.1`) has been run on a physical Android 5.0 device or API 21 emulator (`.agents/docs/compatibility.md:21,38-39`). Android 13 testing covers general app behaviour, not API 21-specific KeyStore, Camera2, TLS, or framework-API edges.
- **APK build with promoted `package_info_plus: 9.0.1` or optional packages**: `tool/verify.sh` was not run during R2 per parallel protocol; `audioplayers: 6.6.0 + audioplayers_android: 5.2.1`, `just_audio: 0.10.6`, `pdfx: 2.11.1`, `flutter_pdfview: 1.4.5`, and `pdfrx: 2.1.5` have not been release-APK-built in this repository (`tool/verify.sh` checks `aapt dump badging` for `sdkVersion:'21'`).
- **Android 5.0 system `NotoColorEmoji` coverage**: Exact per-codepoint emoji glyph list on the target hospital fleet's Android 5.0 ROMs was not inspected on-device; avoiding Unicode >6.1 emojis in favour of vector icons/PNGs removes the dependency.
