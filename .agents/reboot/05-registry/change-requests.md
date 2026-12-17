# Change requests

Append-only. This is how a track asks for something in a file it does not own. Add one block at the **end**
of the file; never edit another track's block. The integrator (human or the INT session) sets `Status`.

Statuses: `open`, `accepted`, `done (<commit or tag>)`, `rejected (<reason>)`.

## Template

    ### CR-<track>-<n>: <short title>
    - Track: T<n>   Date: YYYY-MM-DD
    - Need: <what is missing, one or two sentences>
    - Evidence: <scan.html:L…, audit row id, or API contract line>
    - Wanted change: <file and the smallest change, or "new component X with these parameters">
    - Workaround meanwhile: <local stand-in path marked TODO(kit-request CR-<track>-<n>), or "none, blocked">
    - Status: open

## Requests

### CR-T4-1: Tokens and a barrier colour for the Akun dialogs
- Track: T4   Date: 2026-12-17
- Need: `css/account.css` styles the Akun dialogs on their own (scrim `rgba(39,24,15,.48)`, border `#a87954`, radius 20,
  title 19 sp, 440 wide, close button fill and border, 19 px header padding). The kit had none of these values, and
  `ArsitaOverlayPage` could not take another scrim colour.
- Evidence: `02-audit/akun.md` rows A-06 to A-20
- Wanted change: `AppColors.accountScrim`, `accountDialogBorder`, `accountCloseFill`, `accountCloseBorder`,
  `accountDialogShadow`; `AppRadii.r20`; `AppSpacing.s19`; `AppSizes.accountDialogMaxWidth`, `accountOverlayPadding`,
  `accountActionIconColumn`, `accountActionIcon`; `AppText.accountTitle`, `accountDescription`, `accountName`,
  `accountActionTitle`, `accountActionDescription`, `accountCloseGlyph`; optional `barrierColor` on
  `ArsitaOverlayPage.build`. All additive, each with a web citation.
- Workaround meanwhile: none needed.
- Status: done (added by the F0 session before `kit-v1`, uncommitted, because the kit is not frozen yet and the same
  worktree is used; please review with the kit at G2)

### CR-T4-2: The Rust API moved; contract and error codes updated (notice for T1 to T3)
- Track: T4   Date: 2026-12-17
- Need: `api-contract.md` was written against an older API. The Rust team's README and `src/main.rs` now have profile
  edit, photo, PIN change, partial SIMRS, a signed-link payslip and more.
- Evidence: `Rust_REST-API/source/README.md` §Kontrak HTTP and `src/main.rs` routes; summary in
  `06-reports/T4-handoff-backend-findings.md`
- Wanted change (all done in the docs): `api-contract.md` revised with a citation per row and "unverified" marks;
  `api-requirements.md` revised and questions 10 to 15 added. **Other tracks please check these** before relying on the old
  contract: `GET /v1/me` has more fields (T1 header, T2); `POST /v1/leave/{id}/cancel` now **deletes** the request, so the
  row disappears from `GET /v1/leave` instead of showing `Dibatalkan` (T3); `GET /v1/attendance/monthly?month=YYYY-MM`
  exists, and `/v1/attendance/today` and `/v1/attendance/daily` are the new names of `schedule/today` and
  `attendance/summary` (T1, T2); `POST /v1/login` also returns `profile_missing_fields` (T5).
- Workaround meanwhile: none needed. Nothing was changed in other tracks' files.
- Status: done (docs only, uncommitted)

### CR-T4-3: New API error codes in F0-owned files
- Track: T4   Date: 2026-12-17
- Need: the profile, photo, PIN and payslip answers carry codes the app did not know.
- Evidence: `api-contract.md` error table; `lib/data/services/api/api_exception.dart`, `lib/ui/core/strings/error_messages.dart`
- Wanted change (done): 18 new `ApiErrorCode` constants and their Indonesian sentences, `READ_ONLY` now has its own
  sentence. **Every new sentence is "pending approval" by the human**; the two photo sentences come from `js/account.js:563`
  and `:630`. Test `error_messages_test.dart` covers all codes.
- Workaround meanwhile: none needed. Nothing was changed in other tracks' files.
- Status: done (uncommitted); wording open for the human

### CR-T4-4: Add `image_picker: 1.2.1` to `pubspec.yaml` (and confirm default avatar assets)
- Track: T4   Date: 2026-12-17
- Need: Decision D4 (`00-README.md:79`) approved `image_picker` 1.2.1 for the Foto Profil tab (T4.3), but `pubspec.yaml` does not declare it yet (`compatibility.md:32` notes `image_picker: 1.2.1` + API 21 constraint). Also `api-contract.md:34,159` expects the app's own default avatar assets (`icon_cewe.png` / `icon_cowo.png`, present in `../Web/assets/image/`), while `assets/images/` currently only holds `bg-arsita.jpg` and `logo-arsita.png`.
- Evidence: `00-README.md:79`, `.agents/docs/compatibility.md:32`, `02-audit/akun.md` rows A-39 to A-40, `api-contract.md:159`.
- Wanted change: Main session adds `image_picker: 1.2.1` (and checks transitive `image_picker_android` API 21 compatibility via `tool/verify.sh`), and decides whether to bundle `assets/images/icon_cewe.png` and `assets/images/icon_cowo.png` in `pubspec.yaml` (or accept a themed `Icons.person` fallback).
- Workaround meanwhile: Edit Profil Data Diri tab, Reset PIN, and Slip Gaji period/PIN steps do not depend on `image_picker` and can be built first; Foto Profil avatar preview can use an `Icons.person` fallback until assets are decided.
- Status: partly done: `image_picker` 1.2.1 added to `pubspec.yaml` (2026-12-17, needs the human's `tool/verify.sh` API 21 check); default avatar: the human chose the themed person icon (FontAwesome user, as in the header), no new assets

### CR-T4-5: Ownership / lease for `SimrsRepository` and `simrs_dto.dart` (Akses SIMRS `GET /v1/simrs/access/me`)
- Track: T4   Date: 2026-12-17
- Need: `05-registry/ownership.md` grants T4 `lib/data/repositories/payslip/**` and `lib/data/services/api/models/payslip_dto.dart`, while `api-contract.md:40` documents `GET /v1/simrs/access/me` for Akses SIMRS (T4.4). No `SimrsRepository` or `simrs_dto.dart` exists yet, and `lib/data/services/api/**` and unlisted `lib/data/repositories/**` paths are frozen/F0-owned.
- Evidence: `05-registry/ownership.md:48-56, 78-82`, `api-contract.md:40`, `02-audit/akun.md` rows A-45 to A-48.
- Wanted change: Grant T4 a lease in `05-registry/ownership.md` for `lib/data/repositories/simrs/**`, `lib/data/services/api/models/simrs_dto.dart`, `test/data/repositories/simrs/**`, and `testing/fakes/fake_simrs_repository.dart` (plus `lib/domain/models/simrs_access.dart`), OR confirm that T4 should keep `simrs` data models inside `lib/ui/account/` until INT.
- Workaround meanwhile: none for the remote `GET /v1/simrs/access/me` call; T4 can proceed with T4.3 (Data Diri), T4.4 (Reset PIN), T4.5 (Logout), and T4.6 (Slip Gaji).
- Status: done (lease in `ownership.md`, 2026-12-17)

### CR-T4-6: Update `test/ui/shell/arsita_shell_test.dart` for real Slip Gaji overlay
- Track: T4   Date: 2026-12-17
- Need: Replacing `PlaceholderOverlayScreen('Slip Gaji')` in `account_routes.dart` (T4.7) causes `test/ui/shell/arsita_shell_test.dart` (`T5`-owned per `05-registry/ownership.md:65`) to fail on `'each bottom nav item opens and closes its overlay'` because `_buildShellApp` lacks `Provider<PayslipRepository>` and still expects `'Segera hadir'` for Slip Gaji (`arsita_shell_test.dart:123`).
- Evidence: `test/ui/shell/arsita_shell_test.dart:43-70, 123`, `lib/routing/feature_routes/account_routes.dart:20-32`.
- Wanted change: During T5 or INT (`00-four-session-protocol.md:92`), add `Provider<PayslipRepository>(create: (_) => FakePayslipRepository())` to `_buildShellApp` in `test/ui/shell/arsita_shell_test.dart` and update the `'Slip Gaji'` row expectation from `'Segera hadir'` to `'Pilih periode slip gaji yang ingin diunduh'` / `'Tutup'`.
- Workaround meanwhile: Human approved (2026-12-17) updating `test/ui/shell/arsita_shell_test.dart` in S1 so `tool/verify.sh` passes for G3; rebase against T5 carefully when merging.
- Status: done (in `track/t4-account`, human-approved 2026-12-17; coordinate at T4 rebase/INT)

### CR-T5-1: Login and shell tokens missing from the frozen kit
- Track: T5   Date: 2026-12-17
- Need: `index.html` and `scan.html` define exact login and shell values that are not yet in `AppColors`, `AppText`,
  `AppRadii`, `AppSpacing`, `AppSizes`, or `ArsitaTheme` (`border-radius: 30px`, `padding: 22px`, logo `100px`, card max
  width `366px`, loader `30px`, header avatar icon `12px`, badge `36px/700` `letter-spacing: 2.5px`, prompt `16px/700`,
  login/header translucent colours and header/bottom-nav shadows).
- Evidence: `02-audit/login.md` rows L-02, L-03, L-04, L-06, L-08, L-11; `02-audit/shell.md` rows S-02, S-03, S-05, S-06
- Wanted change: add `AppRadii.r30`; `AppSpacing.s22`; `AppSizes.loginLogo` (`100`), `loginCardMaxWidth` (`366`),
  `loginLoader` (`30`), `headerAvatarIcon` (`12`); `AppText.loginBadge` (`36/w700`, `letterSpacing: 2.5`),
  `loginPrompt` (`16/w700`); `AppColors.loginScrim`, `loginCardBg`, `loginCardBorder`, `headerMetaBg`,
  `headerAvatarBg`; `ArsitaTheme.headerShadow`, `bottomNavShadow`. All additive, each with a web citation.
- Workaround meanwhile: `lib/ui/login/widgets/login_screen.dart` and `lib/ui/shell/arsita_shell.dart` used closest
  existing kit tokens marked `TODO(kit-request CR-T5-1)`; swapped to `kit-v1.1` tokens in follow-up.
- Status: done (kit-v1.1)


### CR-T1-1: Scan & home duration constants in AppMotion (and optional status-success card start tint)
- Track: T1   Date: 2026-12-17
- Need: `tool/check_tokens.sh` flags `Duration(milliseconds: ...)` literals in `home_viewmodel.dart` (`1800 ms`), `scan_viewmodel.dart` (`1150 ms`, `1700 ms`), and `scan_screen.dart` (`2000 ms`, `920 ms`), because `AppMotion` currently only holds `quick`, `cellPress`, `toastSlide`, `toastVisible`, `overlayIn`, `overlayOut`. Also `.scan-status-card.status-success` uses `#f0fdf4` (`scan.html:317`) which is close to `AppColors.masukTileBg` (`#ecfdf5`).
- Evidence: `scan.html:14114` (`1800 ms`), `scan.html:16139` (`1150 ms`), `scan.html:16244` (`1700 ms`), `scan.html:6453` (`2000 ms`), `scan.html:7314` (`0.92 s`), `scan.html:7794` (`1000 ms`), `scan.html:317` (`#f0fdf4`), `02-audit/home.md`, `02-audit/scan.md`
- Wanted change: Add `AppMotion.scanCompleteHide` (`1800 ms`), `scanSuccessClose` (`1150 ms`), `scanErrorClose` (`1700 ms`), `scanLaserSweep` (`2000 ms`), `scanOpenTransition` (`920 ms`), `scanFeedbackPulse` (`1000 ms`); optionally add `AppColors.statusSuccessStart` (`0xFFF0FDF4`).
- Workaround meanwhile: `const Duration(milliseconds: ...)` kept with `TODO(kit-request CR-T1-1)` comments in `home_viewmodel.dart`, `scan_viewmodel.dart`, and `scan_screen.dart` (within baseline), and `AppColors.masukTileBg` used for the success status card gradient.
- Status: done (kit-v1.1)

### CR-T1-2: Wire T2's HolidayRepository into HomeViewModel for national-holiday quotes
- Track: T1   Date: 2026-12-17
- Need: `DailyQuotes` now includes `quotesHariLiburMasuk` and `quotesHariLiburPulang` (`scan.html:13827-13851`) and `HomeViewModel` accepts an optional `isHolidayLookup` callback, but `HolidayRepository` is owned by T2 (`05-registry/ownership.md:34`) and does not exist in `kit-v1` yet.
- Evidence: `scan.html:13853-13971`, `02-audit/home.md` placeholder table
- Wanted change: At integration (`INT`), after T2 merges `HolidayRepository`, pass `isHolidayLookup` from `HolidayRepository` into `HomeViewModel` inside `lib/routing/feature_routes/home_routes.dart`.
- Workaround meanwhile: `HomeViewModel` defaults `isHolidayLookup` to `null` (`false`).
- Status: done (main session, commit 456e83f: HolidayDayLookup in home_routes.dart)

### CR-T2-1: Missing AppColors tokens for Riwayat holiday, Sitanala, dashed border, and leave status pills
- Track: T2   Date: 2026-12-17
- Need: Riwayat and Jadwal calendar cells, holiday summary/detail cards, HUT Sitanala notes, and day-detail leave status pills use web colours from `scan.html` that are not yet in `AppColors` (`tool/check_tokens.sh` forbids `Color(0x...)` in feature code).
- Evidence: `02-audit/riwayat.md` rows R-08, R-10, R-11, R-12, R-13; `02-audit/jadwal.md` row J-06; `scan.html:L1429, L1831, L2608, L2711-2722, L3322-3369, L3477-3518, L3580-3582, L3766-3795, L3804-3812, L3907-3908, L3966-3968`.
- Wanted change: Add tokens to `lib/ui/core/themes/app_colors.dart` with web citations:
  - `holidayCellStart` (`0xFFFFF1F2`), `holidayCellEnd` (`0xFFFFE4E6`), `holidayCellBorder` (`0x57E11D48`), `holidayBannerEnd` (`0xFFFFF7F7`), `holidayBannerBorder` (`0x26BE185D`), `holidayTitleDark` (`0xFF7F1D1D`), `holidayNoteEnd` (`0xFFFFF8F5`), `holidayNoteAttendanceEnd` (`0xFFFFFDF8`), `holidayJointBg` (`0xFFFFFAF3`), `holidayJointDate` (`0xFFB45309`), and holiday theme icon bgs (`0xFFECFDF5`, `0xFFEFF6FF`, `0xFFFEF2F2`, `0xFFFAF5FF`, `0xFFF8FAFC`).
  - `sitanalaBannerEnd` (`0xFFFFF8EE`), `sitanalaBorder` (`0x2BEA580C`).
  - `calendarGrayBorder` (`0xFFD5C5B6`) for `.gray` / `.no-jadwal` dashed border.
  - `statusLeavePendingBg` (`0xFFFEF3C7`), `statusLeavePendingText` (`0xFF92400E`), `statusLeaveCancelledBg` (`0xFFE2E8F0`), `statusLeaveCancelledText` (`0xFF475569`).
- Workaround meanwhile: Map to closest existing `AppColors` tokens (`softFillAlt`, `calendarEmptyBorder`, `summaryStart`, `surfaceWarm`, `chipPendingBg`, `chipPendingText`, `stoppedEnd`, `holidayRose`, `destructiveStart`) marked `TODO(kit-request CR-T2-1)`.
- Status: done (kit-v1.1)

### CR-T2-2: Update StatusBadge.attendance(incomplete) colours to match final web CSS override
- Track: T2   Date: 2026-12-17
- Need: `AppColors.statusIncompleteBg` (`0xFFFEE2E2`) and `statusIncompleteText` (`0xFF991B1B`) come from `scan.html:L1500-1503`, which was later overridden to blue (`#dbeafe` / `#1e40af`) at `scan.html:L3751-3754` to match the blue `incomplete` calendar cell.
- Evidence: `02-audit/riwayat.md` row R-13; `scan.html:L3751-3754` (`".status-belum { background: #dbeafe !important; color: #1e40af !important; }"`).
- Wanted change: Update `AppColors.statusIncompleteBg` to `0xFFDBEAFE` and `AppColors.statusIncompleteText` to `0xFF1E40AF` (citing `scan.html:L3751-3754`) in `lib/ui/core/themes/app_colors.dart`.
- Workaround meanwhile: Use `StatusBadge` custom constructor with `AppColors.pulangTileBg` / `AppColors.incompleteStart` marked `TODO(kit-request CR-T2-2)`.
- Status: done (kit-v1.1)

### CR-T2-3: Optional leading blank cell builder on MonthCalendarGrid
- Track: T2   Date: 2026-12-17
- Need: `MonthCalendarGrid` renders `SizedBox.shrink()` for leading blank slots before day 1 (`month_calendar_grid.dart:L96`), whereas the web renders `.calendar-day.gray` dashed placeholder boxes (`history.png`, `schedule.png`).
- Evidence: `02-audit/riwayat.md` row R-08; `02-audit/jadwal.md` row J-06; `scan.html:L10417-10421`, `L11439-11443`.
- Wanted change: Add an optional `WidgetBuilder? leadingBlankBuilder` parameter to `MonthCalendarGrid` in `lib/ui/core/widgets/month_calendar_grid.dart` (defaulting to `SizedBox.shrink()` so existing callers do not change).
- Workaround meanwhile: Use `MonthCalendarGrid<T>` as-is with `SizedBox.shrink()` leading blanks marked `TODO(kit-request CR-T2-3)`.
- Status: done (kit-v1.1)

### CR-T2-4: Update arsita_shell_test.dart after T2 replaces Riwayat/Jadwal placeholders
- Track: T2   Date: 2026-12-17
- Need: `test/ui/shell/arsita_shell_test.dart` (owned by T5) builds a partial `MultiProvider` without `ScheduleRepository`, `HolidayRepository`, `BuildAttendanceMonthUseCase`, or `LeaveRepository`, and lines 118–119 assert `'Segera hadir'` for `'Riwayat'` and `'Jadwal'`. Now that T2 replaces those placeholders with the real screens, those 3 tests fail in `track/t2-records`.
- Evidence: `test/ui/shell/arsita_shell_test.dart:L30-72, L117-136`; full `tool/flutterw test` output (437 passed, 3 failed in `arsita_shell_test.dart`).
- Wanted change: In `test/ui/shell/arsita_shell_test.dart` (T5 or INT): include `...recordsProvidersDevelopment()` and a `FakeLeaveRepository` in `_buildShellApp`, and update the `Riwayat`/`Jadwal` assertions away from `'Segera hadir'`.
- Workaround meanwhile: None needed in T2 files (`lib/routing/feature_routes/records_routes.dart` is verified by `test/ui/records/records_wiring_test.dart`); reported in `06-reports/T2-report.md`.
- Status: done (main session, commit 456e83f)

### CR-T3-1: Update arsita_shell_test.dart after T3 replaces Pengajuan placeholder
- Track: T3   Date: 2026-12-17
- Need: `test/ui/shell/arsita_shell_test.dart` (owned by T5 per `05-registry/ownership.md:65`) lacks `Provider<LeaveRepository>` in `_buildShellApp` and asserts `'Segera hadir'` when tapping `'Pengajuan'` (`arsita_shell_test.dart:L30-72, L121`). Replacing `PlaceholderOverlayScreen('Pengajuan')` in `leave_routes.dart` (T3.8) causes those shell overlay tests to fail without updating `arsita_shell_test.dart`.
- Evidence: `test/ui/shell/arsita_shell_test.dart:L30-72, L121`; `lib/routing/feature_routes/leave_routes.dart`; `02-audit/pengajuan.md` row P-01.
- Wanted change: At integration (`INT`), add `...leaveProvidersDevelopment()` (or `Provider<LeaveRepository>(create: (_) => FakeLeaveRepository())`) to `_buildShellApp` in `test/ui/shell/arsita_shell_test.dart` and update the `'Pengajuan'` row expectation from `'Segera hadir'` to `'Pilih Pengajuan'`.
- Workaround meanwhile: Keep `test/ui/shell/arsita_shell_test.dart` untouched in T3 (human-approved 2026-12-17); verify T3 wiring with dedicated tests in `test/ui/leave/`.
- Status: done (main session, commit 916d14c)

## NOTICE-1 (2026-12-17, main session): kit-v1.1 applied

The human reviewed each open kit request one by one and accepted CR-T1-1, CR-T2-1, CR-T2-2, CR-T2-3 and CR-T5-1.
The main session added them to the kit (additive, each token with its web line; the three login values that have no
web equivalent are marked `UNSOURCED(kept)`). Tag `kit-v1.1`.

- New in `AppColors`: holiday and Sitanala colours, `calendarGrayBorder`, `statusLeavePending*`,
  `statusLeaveCancelled*`, `statusSuccessStart`, `loginScrim`, `loginCardBg`, `loginCardBorder`, `headerMetaBg`,
  `headerAvatarBg`. **Changed:** `statusIncompleteBg` and `statusIncompleteText` are now blue (`#dbeafe`, `#1e40af`),
  the web's final override (`scan.html:3751-3754`).
- New elsewhere: `AppRadii.r30`, `AppSpacing.s22`, `AppSizes.loginLogo`, `loginCardMaxWidth`, `loginLoader`,
  `headerAvatarIcon`, `AppText.loginBadge`, `loginPrompt`, six `AppMotion.scan*` durations,
  `ArsitaTheme.headerShadow` and `bottomNavShadow`, and `MonthCalendarGrid.leadingBlankBuilder`.
- Not part of the kit, done by the main session at merge time: CR-T1-2 (pass the holiday lookup into the Home view
  model) and CR-T2-4 (update `arsita_shell_test.dart` once T2 merges).
- Each seat swaps its `TODO(kit-request CR-...)` stand-ins for the new tokens. Instruction file:
  `seats/KIT-V1.1.md`. Set your own CR blocks to `Status: done (kit-v1.1)` when finished.
