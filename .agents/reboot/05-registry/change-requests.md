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
- Workaround meanwhile: none needed.
- Status: done (uncommitted); wording open for the human

### CR-T4-4: Add `image_picker: 1.2.1` to `pubspec.yaml` (and confirm default avatar assets)
- Track: T4   Date: 2026-12-17
- Need: Decision D4 (`00-README.md:79`) approved `image_picker` 1.2.1 for the Foto Profil tab (T4.3), but `pubspec.yaml` does not declare it yet (`compatibility.md:32` notes `image_picker: 1.2.1` + API 21 constraint). Also `api-contract.md:34,159` expects the app's own default avatar assets (`icon_cewe.png` / `icon_cowo.png`, present in `../Web/assets/image/`), while `assets/images/` currently only holds `bg-arsita.jpg` and `logo-arsita.png`.
- Evidence: `00-README.md:79`, `.agents/docs/compatibility.md:32`, `02-audit/akun.md` rows A-39 to A-40, `api-contract.md:159`.
- Wanted change: Main session adds `image_picker: 1.2.1` (and checks transitive `image_picker_android` API 21 compatibility via `tool/verify.sh`), and decides whether to bundle `assets/images/icon_cewe.png` and `assets/images/icon_cowo.png` in `pubspec.yaml` (or accept a themed `Icons.person` fallback).
- Workaround meanwhile: Edit Profil Data Diri tab, Reset PIN, and Slip Gaji period/PIN steps do not depend on `image_picker` and can be built first; Foto Profil avatar preview can use an `Icons.person` fallback until assets are decided.
- Status: open

### CR-T4-5: Ownership / lease for `SimrsRepository` and `simrs_dto.dart` (Akses SIMRS `GET /v1/simrs/access/me`)
- Track: T4   Date: 2026-12-17
- Need: `05-registry/ownership.md` grants T4 `lib/data/repositories/payslip/**` and `lib/data/services/api/models/payslip_dto.dart`, while `api-contract.md:40` documents `GET /v1/simrs/access/me` for Akses SIMRS (T4.4). No `SimrsRepository` or `simrs_dto.dart` exists yet, and `lib/data/services/api/**` and unlisted `lib/data/repositories/**` paths are frozen/F0-owned.
- Evidence: `05-registry/ownership.md:48-56, 78-82`, `api-contract.md:40`, `02-audit/akun.md` rows A-45 to A-48.
- Wanted change: Grant T4 a lease in `05-registry/ownership.md` for `lib/data/repositories/simrs/**`, `lib/data/services/api/models/simrs_dto.dart`, `test/data/repositories/simrs/**`, and `testing/fakes/fake_simrs_repository.dart` (plus `lib/domain/models/simrs_access.dart`), OR confirm that T4 should keep `simrs` data models inside `lib/ui/account/` until INT.
- Workaround meanwhile: none for the remote `GET /v1/simrs/access/me` call; T4 can proceed with T4.3 (Data Diri), T4.4 (Reset PIN), T4.5 (Logout), and T4.6 (Slip Gaji).
- Status: open

### CR-T4-6: Update `test/ui/shell/arsita_shell_test.dart` for real Slip Gaji overlay
- Track: T4   Date: 2026-12-17
- Need: Replacing `PlaceholderOverlayScreen('Slip Gaji')` in `account_routes.dart` (T4.7) causes `test/ui/shell/arsita_shell_test.dart` (`T5`-owned per `05-registry/ownership.md:65`) to fail on `'each bottom nav item opens and closes its overlay'` because `_buildShellApp` lacks `Provider<PayslipRepository>` and still expects `'Segera hadir'` for Slip Gaji (`arsita_shell_test.dart:123`).
- Evidence: `test/ui/shell/arsita_shell_test.dart:43-70, 123`, `lib/routing/feature_routes/account_routes.dart:20-32`.
- Wanted change: During T5 or INT (`00-four-session-protocol.md:92`), add `Provider<PayslipRepository>(create: (_) => FakePayslipRepository())` to `_buildShellApp` in `test/ui/shell/arsita_shell_test.dart` and update the `'Slip Gaji'` row expectation from `'Segera hadir'` to `'Pilih periode slip gaji yang ingin diunduh'` / `'Tutup'`.
- Workaround meanwhile: Human approved (2026-12-17) updating `test/ui/shell/arsita_shell_test.dart` in S1 so `tool/verify.sh` passes for G3; rebase against T5 carefully when merging.
- Status: done (in `track/t4-account`, human-approved 2026-12-17; coordinate at T4 rebase/INT)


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
