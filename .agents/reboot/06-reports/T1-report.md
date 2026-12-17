# T1 report
Date: 2026-12-17   Branch: track/t1-home-scan   Base: kit-v1.1

Nothing is committed on top of the `kit-v1.1` rebase (`KIT-V1.1` changes are in the working tree). `tool/verify.sh` passed before the `kit-v1.1` swap and has not been re-run since.

## What changed

- **Audits**: filled `02-audit/home.md` (25 rows) and `02-audit/scan.md` (18 rows).
- **Home layout, buttons, status, and quotes**:
  - `lib/ui/home/home_strings.dart`: extracted all Indonesian Beranda strings and `HomeStrings.shiftNames` (`{1: 'Pagi', 2: 'Sore', 3: 'Malam'}` — **confirm with Rust team**).
  - `lib/ui/home/daily_quotes.dart`: added web V2 quote pools (`pagi`/`sore`/`malam` masuk & pulang, 12 each) plus national-holiday pools (`quotesHariLiburMasuk` / `quotesHariLiburPulang`, 10 each), greeting by WIB hour (`04–11`, `11–15`, `15–18`, `18–04`), check-in time shift fallback (`05:30–12:29`, `12:30–19:29`, `19:30–05:29`), and `isLateCheckIn`. Trailing Unicode >6.1 emojis removed so API 21 does not render tofu boxes.
  - `lib/ui/home/view_models/home_viewmodel.dart`: added `HomeStatusKind.processing`, `_jamMasukInstant`, `isHolidayLookup` hook (`CR-T1-2`), and migrated strings to `HomeStrings`.
  - `lib/ui/home/widgets/home_screen.dart`: `AppColors.pageBackground` behind white `.container` (`maxWidth: 420`), `90%` centered status card and info box below full-width scan CTA, solid gradient `46x46` status icon tiles with white Font Awesome glyphs, button shadow on `Mulai Scan` / `Scan Lagi`, `Presensi Lengkap` pill (`minWidth: 192`, `48 dp`), night-shift line and centered quote card nested inside `_AttendanceTilesBox` with curly `“` / `”` marks (`AppColors.quoteMark`) and serif italic body (`AppText.quote`).
- **Camera scanner & feedback overlay**:
  - `lib/ui/scan/scan_strings.dart`: extracted all scanner & feedback Indonesian strings.
  - `lib/ui/scan/view_models/scan_viewmodel.dart`: exposed `isDeviceError` / `isLocationError` and migrated strings to `ScanStrings`.
  - `lib/ui/scan/widgets/scan_screen.dart`: 4-stop vertical vignette, `920 ms` opening barcode transition (skipped when `disableAnimationsOf`), translucent `white(0.14)` top icon tile with `FontAwesomeIcons.qrcode`, even-odd cutout dim + `26 dp` rounded frame border + `42 dp` corners + `2000 ms` `easeInOut` laser sweep, bordered `Kembali` pill, camera-icon bottom hint pill, feedback overlay over dimmed HUD scrim (`useScrim`), circular spinner ring in processing icon tile, and 3 pulsing progress dots (`_PulsingDots`).
- **Audio & haptic feedback (Decision D3)**:
  - `android/app/src/main/kotlin/net/rsupdrsitanala/arsita/MainActivity.kt`: added `playScanTone` on existing `MethodChannel` (`net.rsupdrsitanala.arsita/device_signals`) using `android.media.ToneGenerator` + `android.media.AudioManager` ringer-mode check (respects `RINGER_MODE_SILENT` and `RINGER_MODE_VIBRATE`), keeping `getDeviceSignals` and `getAndroidId` unchanged (Decision D7).
  - `lib/data/services/scan_feedback_service.dart` + `testing/fakes/fake_scan_feedback_service.dart`: `ScanFeedbackService` (`onQrRecognized`, `onSuccess` with `TONE_PROP_ACK` + `mediumImpact`, `onError` with `TONE_PROP_NACK` + double `heavyImpact`).
  - `lib/config/feature_providers/home_providers.dart` & `lib/routing/feature_routes/home_routes.dart`: wired `ScanFeedbackService` into both dev and remote providers and `ScanScreen`.
- **Token & string migration**:
  - `lib/ui/location_check/location_check_strings.dart` & `location_check_screen.dart`
  - `lib/ui/location_gate/location_gate_strings.dart`, `checking_screen.dart`, `location_blocked_screen.dart`
- **Tests**:
  - Added `test/data/services/scan_feedback_service_test.dart`.
  - Extended `test/ui/home/home_viewmodel_test.dart`, `test/ui/home/home_screen_test.dart` (`360x640` at `1.3x` text scale, `Presensi Lengkap`, nested quote, `DailyQuotes`), and `test/ui/scan/scan_screen_test.dart` (`360x640` at `1.3x` text scale, `FakeScanFeedbackService` success/error assertions).

## Evidence list

- Home layout order & container (`#btnScan` -> `.scan-status-card` -> `.info-box` -> `#quoteHariIni`) — `scan.html:L26, L46-52, L8134-8282`, `css/style.css:L6-12`, `home-ready.png`, `home-checked-in.png`
- Scan button states, colours, icons, shadows, `Presensi Lengkap` — `scan.html:L180-286, L7685-7715, L8081-8115`, `js/scan.js:L780-818, L984-1058`, `.agents/plan/04-attendance.md:L19-24`
- Status card variants, solid gradient icon boxes, and copy — `scan.html:L68-144, L310-333, L7853-7935, L14082-14383`, `js/scan.js:L765, L793`, `home-location-error.png`
- Info box, tiles, and night-shift label — `scan.html:L885-1014`, `js/scan.js:L1015-1044`
- Daily quote card, greeting, V2 & holiday quote pools, shift/late logic — `scan.html:L1587-1621, L2297-2363, L13553-14008`, `R2-feasibility.md:L74, L99, L109`, `.agents/docs/api-contract.md:L167`
- Fullscreen scanner HUD, opening transition, vignette, viewfinder, laser, `Kembali`, bottom hint — `scan.html:L6238-6626, L7257-7384, L8156-8233`, `home-camera.png`
- Feedback overlay scrim, card, spinner ring, 3 pulsing dots, timings (`1150 ms` / `1700 ms`) — `scan.html:L7473-7839, L16053-16245`, `home-camera-sending.png`, `.agents/plan/04-attendance.md:L40-53`
- Android API 21 `ToneGenerator` and `AudioManager` constants (all API level 1+, `developer.android.com` reference):
  - `android.media.ToneGenerator.TONE_PROP_ACK` (constant `25`, API 1+: 1200 Hz, 100 ms ON / 100 ms OFF, 2 bursts)
  - `android.media.ToneGenerator.TONE_PROP_NACK` (constant `26`, API 1+: 300+400+500 Hz, 400 ms ON)
  - `android.media.ToneGenerator.MAX_VOLUME` (constant `100`, API 1+)
  - `android.media.AudioManager.STREAM_NOTIFICATION` (constant `5`, API 1+)
  - `android.media.AudioManager.getRingerMode()` / `RINGER_MODE_NORMAL` (`2`) / `RINGER_MODE_SILENT` (`0`) / `RINGER_MODE_VIBRATE` (`1`) (all API 1+)

## Reuse statement

- **Reused**: `ArsitaButton`, `ArsitaCard`, `InfoTile`, `LoadingView`, `ErrorView`, `AppColors`, `AppText`, `AppSpacing`, `AppRadii`, `AppSizes`, `AppMotion`, `ArsitaTheme`, `ArsitaShell`.
- **Created in feature/service folders**:
  - `lib/ui/home/home_strings.dart`, `lib/ui/scan/scan_strings.dart`, `lib/ui/location_check/location_check_strings.dart`, `lib/ui/location_gate/location_gate_strings.dart` — feature-only copy (`*_strings.dart`, exempt from token guard).
  - `lib/data/services/scan_feedback_service.dart` & `testing/fakes/fake_scan_feedback_service.dart` — T1-owned platform feedback service (Task T1.6).
- **Kit requests filed**:
  - `CR-T1-1` (`done (kit-v1.1)`): swapped all 6 `AppMotion.scan*` durations (`scanCompleteHide`, `scanSuccessClose`, `scanErrorClose`, `scanLaserSweep`, `scanOpenTransition`, `scanFeedbackPulse`) and `AppColors.statusSuccessStart` in `home_viewmodel.dart`, `home_screen.dart`, `scan_viewmodel.dart`, and `scan_screen.dart`, removing all `TODO(kit-request CR-T1-1)` stand-ins (the pulsing dot cycle was also normalized from `value * 2.5` over `2500 ms` to `value` over `1000 ms`, matching `scan.html:7794`).
  - `CR-T1-2` (`open`, deferred to `INT` per `NOTICE-1`): wire T2's `HolidayRepository` into `HomeViewModel.isHolidayLookup` in `home_routes.dart` at `INT`.

## Parity

- `02-audit/home.md`: **21 ok**, **4 approved deviations** (`H-08` 48 dp touch target, `H-14` & `H-17` 11 sp minimum text per `.agents/rules/ui-design.md:18`, `H-20` API 21 emoji replacement per `R2-feasibility.md:74,99`), **0 gaps**.
- `02-audit/scan.md`: **14 ok**, **4 approved deviations** (`S-03` no blur + 11 sp subtitle, `S-07` 48 dp back button, `S-08` 11 sp bottom hint, `S-12` >= 11 sp feedback text per `.agents/rules/ui-design.md:18,23`), **0 gaps**.

## Verified

- `tool/flutterw analyze` (after `kit-v1.1` swap): `No issues found! (ran in 3.3s)`
- `tool/flutterw test test/ui/home/ test/ui/scan/ test/ui/location_check/ test/ui/location_gate/ test/domain/ test/data/services/scan_feedback_service_test.dart test/data/services/device_signals_service_test.dart` (after `kit-v1.1` swap): `00:09 +79: All tests passed!`
- `tool/flutterw test` (full 412-test suite, pre-`kit-v1.1` swap): `00:39 +412: All tests passed!`
- `bash tool/check_tokens.sh --list` (after `kit-v1.1` swap):
  - `lib/ui/home/widgets/home_screen.dart`: **0** (was 40)
  - `lib/ui/home/view_models/home_viewmodel.dart`: **0** (was 21)
  - `lib/ui/scan/widgets/scan_screen.dart`: **0** (was 81)
  - `lib/ui/scan/view_models/scan_viewmodel.dart`: **0** (was 20)
  - `lib/ui/location_check/widgets/location_check_screen.dart`: **0** (was 49)
  - `lib/ui/location_gate/widgets/checking_screen.dart`: **0** (was 9)
  - `lib/ui/location_gate/widgets/location_blocked_screen.dart`: **0** (was 14)
  - Summary: `OK: token guard passed (5 files with baseline violations).` (0 remaining violations across all T1 files; down from 234)
- `tool/verify.sh` (run by human before `kit-v1.1` swap): `OK: /home/ryuumasuta/arsita-wt/s3/build/app/outputs/flutter-apk/app-release.apk supports Android API 21+, declares INTERNET, and passed all checks`

## Not verified / needs a human

- **Sound not tested on a phone**: `MainActivity.kt` `ToneGenerator` (`TONE_PROP_ACK` vs `TONE_PROP_NACK`, `STREAM_NOTIFICATION`, `AudioManager.getRingerMode()`) was not run on a physical Android phone or Android 5.0 (API 21) emulator; verify audible distinction and silent/vibrate respect on device during G3/G4.
- `tool/verify.sh` and the full 412-test run were not re-run after the `kit-v1.1` token swap (only `tool/flutterw analyze`, `tool/check_tokens.sh --list`, and the 79 T1 tests ran after the swap).
- Side-by-side phone comparison against `../Web/client_web/scan.html` (G3) and live API check of `HomeStrings.shiftNames` (`1: Pagi, 2: Sore, 3: Malam` — **confirm with Rust team**).
- `CR-T1-2` (`HolidayRepository` wiring at `INT`).

## Decisions defaulted (D1–D8) and open questions

- D1: Kept Flutter 3.32.8 / minSdk 21.
- D2: Kept national-holiday quote pools ready via `isHolidayLookup` (`CR-T1-2` wires T2's `HolidayRepository` at `INT`).
- D3: Implemented `ToneGenerator` on existing `MethodChannel` + distinct haptic patterns (`mediumImpact` vs double `heavyImpact`); **sound not tested on a phone**.
- D7: Location integrity gate, `CheckLocationUseCase.evaluate` policy, monotonic fix age, single 15 s resend, cancel safety, and `getDeviceSignals` unchanged.
- Open question: **Confirm with Rust team** whether `schedule/today` shift numbers `1/2/3` always map to `Pagi/Sore/Malam` (`api-contract.md:167`).
