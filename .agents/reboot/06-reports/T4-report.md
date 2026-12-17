# T4 report (Akun and Slip Gaji)

Date: 2026-12-17   Branch: `track/t4-account`   Seat: S1

Nothing is committed. `tool/verify.sh` was not run and no APK was built (human gate G3).

## Summary of completed work

- **T4.1 (Audits):** Completed parity and placeholder tables in `02-audit/akun.md` (rows A-30 to A-48) and `02-audit/slip-gaji.md` (rows S-01 to S-13).
- **T4.2 & T4.2a (Verified from prior session):** Confirmed Akun menu (`account_overlay.dart`, `account_dialog_shell.dart`, `account_action_tile.dart`) and data layer (`EmployeeProfile`, `ProfileOptions`, `ProfileRepository` remote/demo/fake, `PinRepository` remote/demo/fake).
- **T4.3 (Edit Profil):** Built `EditProfileViewModel` and `EditProfileDialog` with `Data Diri` and `Foto Profil` tabs, sticky footer (`Kembali`, `Simpan Data` hidden on `Foto Profil`), scroll-to-top header button in `AccountDialogShell`, server validation limits (`api-contract.md:124-134`), `PATCH /v1/me` dirty-field updates keeping form intact on `READ_ONLY`, `employee_types` empty-list handling, conditional `SIP` fieldset (`503 SIMRS_UNAVAILABLE` outside demo, D4 deterministic/random in demo), app version (`package_info_plus: 9.0.1`) at bottom of Edit Profil, and `Foto Profil` tab (`Icons.face_3`/`Icons.face_6` gender-aware icons + `PhotoBytesPicker` hook pending `CR-T4-4`).
- **T4.4 (Reset PIN & Akses SIMRS):**
  - `ResetPinViewModel` and `ResetPinDialog` with `PIN Lama`, `PIN Baru`, `Konfirmasi PIN`, web validation checks (`scan.html:10804-10845`), `POST /v1/pin/change`, `OLD_PIN_MISMATCH` staying on form without sign-out, `VALIDATION_ERROR` field routing, `PIN_LIMIT` lockout timer, and controller clearing on submit/dispose.
  - `SimrsAccessService` (`RemoteSimrsAccessService` calling `GET /v1/simrs/access/me`, `DemoSimrsAccessService`), `SimrsAccessViewModel`, and `SimrsAccessDialog` kept inside `lib/ui/account/` per `CR-T4-5`; unbuilt scan/history/doctor login show an honest pending state outside demo mode and D4 random result in demo mode.
- **T4.5 (Logout):** Verified `ArsitaConfirmDialog` flow (`cancelAboveConfirm: true`) and session/profile clearing in `AccountOverlay`.
- **T4.6 & T4.7 (Slip Gaji):**
  - Added `PayslipTicketDto` (`lib/data/services/api/models/payslip_dto.dart`), `PayslipRepository` / `RemotePayslipRepository` / `DemoPayslipRepository` (`lib/data/repositories/payslip/`), and `FakePayslipRepository` (`testing/fakes/payslip_fake_repository.dart`).
  - Built `PayslipViewModel` and `PayslipDialog` (period step with read-only NIP + `PeriodPickerDialog`, then 6-digit `PinKeypad` + `PinDots` calling `POST /v1/payslip`). Link fetch (`ticket.url` on PHP host) and PDF preview are reserved per Decision D5.
  - Wired `PayslipRepository` and `SimrsAccessService` in `lib/config/feature_providers/account_providers.dart` and replaced `PlaceholderOverlayScreen('Slip Gaji')` in `lib/routing/feature_routes/account_routes.dart`.
- **T4.8 & T4.9:** Wrote unit and widget tests for Edit Profil, Foto Profil, Reset PIN, Akses SIMRS, Slip Gaji (`RemotePayslipRepository` + `PayslipDialog`), small screens (`320x568` at text scale `1.3`), and token guard compliance (`0` violations in T4 files).

## Reuse statement

- **Reused from kit:** `ArsitaDialog` (`style: ArsitaDialogStyle.plain`), `ArsitaButton`, `ArsitaConfirmDialog`, `ArsitaSelectField`, `ArsitaTextField`, `ArsitaDateField`, `PeriodPickerDialog`, `PinKeypad`, `PinDots`, `ArsitaOverlayPage`, `RouteViewModelHost`, `AppColors`, `AppText`, `AppSpacing`, `AppRadii`, `AppSizes`, `AppMotion`, `AppStrings`, `ErrorMessages`.
- **Reused/extended feature widgets:** `AccountDialogShell` (extended with optional `scrollController` and `onScrollToTop`), `AccountActionTile`, `AccountOverlay`.
- **Created in T4:** `AccountAlertDialog` (`lib/ui/account/widgets/account_alert_dialog.dart` — themed SweetAlert replacement for Akun/Slip Gaji alerts), `EditProfileDialog` + `EditProfileViewModel`, `ResetPinDialog` + `ResetPinViewModel`, `SimrsAccessDialog` + `SimrsAccessViewModel` + `SimrsAccessService` (`lib/ui/account/simrs/`), `PayslipDialog` + `PayslipViewModel` + `PayslipStrings`, `PayslipTicketDto`, `PayslipRepository` / `RemotePayslipRepository` / `DemoPayslipRepository`, `FakePayslipRepository`.

## Approved wording (human confirmed 2026-12-17)

The proposed Indonesian sentences for pending/reserved states and `CR-T4-3` error messages were approved by the human on 2026-12-17:

- `AccountStrings.simrsPendingNotice`: `"Pemindaian QR SIMRS, login dokter, dan riwayat akses belum tersedia di server. Silakan gunakan web ARSITA atau hubungi SDM."`
- `AccountStrings.photoPickerPending`: `"Pemilih foto belum tersedia pada build ini."`
- `PayslipStrings.previewReservedTitle`: `"Pratinjau Belum Tersedia"`
- `PayslipStrings.previewReservedMessage`: `"Tiket slip gaji periode <Bulan> <Tahun> telah terverifikasi, tetapi pratinjau dan unduh PDF belum diaktifkan pada versi ini."`
- Plus the `ErrorMessages` sentences added in `CR-T4-3` (`lib/ui/core/strings/error_messages.dart`).

## Evidence list

- Akun menu & Edit Profil / Foto Profil layout, tabs, fields, validation, and copy: `../Web/client_web/js/account.js:4-22, 95-143, 153-355, 370-426, 454-738, 783-871, 986-1087`; `../Web/client_web/css/account.css:51-71, 77-218, 233-328, 436-675, 1261-1296`.
- Reset PIN markup, styles, and validation: `../Web/client_web/scan.html:2170-2178, 2236-2259, 8759-8795, 10804-10909`.
- Akses SIMRS landing and behaviour: `../Web/client_web/scan_simrs.html:19-73`, `.agents/reboot/02-audit/_web-behaviour/akun.md`, `.agents/Design/05-akun/akses-simrs/landing.md`.
- Slip Gaji period step, PIN step, and error retention: `../Web/client_web/scan.html:5200-5489, 7142-7147, 8551-8650, 11651-11789, 12596-12627, 12679-12751`, `.agents/reboot/02-audit/_web-behaviour/slip-gaji.md`.
- API contract and limits: `.agents/docs/api-contract.md` (lines 32–40, 51, 84–160) and `../Rust_REST-API/source/README.md` (read-only).

## Verified (commands actually run)

- `dart format --output=none --set-exit-if-changed lib test testing`: `Formatted 199 files (0 changed)` (exit 0).
- `tool/check_tokens.sh`: `OK: token guard passed (11 files with baseline violations).` — 0 violations across all `lib/ui/account/**` and `lib/ui/payslip/**` files.
- `tool/flutterw analyze`: `No issues found!`.
- Targeted T4 tests (`test/ui/account/edit_profile_dialog_test.dart`, `account_overlay_test.dart`, `reset_pin_and_simrs_test.dart`, `test/ui/payslip/payslip_dialog_test.dart`, `test/data/repositories/payslip/remote_payslip_repository_test.dart`, `test/data/repositories/profile/remote_profile_repository_test.dart`, `test/config/demo_profile_repository_test.dart`): 78/78 passed.
- `test/ui/shell/arsita_shell_test.dart` updated per human approval (2026-12-17) to provide `FakePayslipRepository` and expect `'Pilih periode slip gaji yang ingin diunduh'` on Slip Gaji; 6/6 passed.
- Full `tool/flutterw test` (after `arsita_shell_test.dart` update): **458/458 All tests passed!**
- **Post-`kit-v1.1` rebase (`02da9de`):** Confirmed 0 `TODO(kit-request` stand-ins in `lib/` and `test/`. Re-ran `dart format --output=none --set-exit-if-changed lib test testing`, `tool/check_tokens.sh`, `tool/flutterw analyze` (`No issues found!`), and T4 + shell tests (`test/ui/account`, `test/ui/payslip`, `test/data/repositories/payslip`, `test/data/repositories/profile`, `test/config/demo_profile_repository_test.dart`, `test/ui/shell/arsita_shell_test.dart`): **84/84 passed**, nothing broke.

## Not checked / open change requests

- `tool/verify.sh` & release APK build on `kit-v1.1` rebase: not re-run by agent (earlier pre-rebase `tool/verify.sh` passed as reported by the human, 2026-12-17). Real Android 5.0–13 device comparison remains open (human gate G3).
- Full non-T4 test suite after `kit-v1.1` rebase: only T4 + `arsita_shell_test.dart` (84 tests) were run per `KIT-V1.1.md`.
- **`CR-T4-4` (open for main/INT):** `image_picker: 1.2.1` is not yet in `pubspec.yaml` (`EditProfileViewModel.pickPhoto` has an injectable `PhotoBytesPicker` hook ready for it).
- **`CR-T4-5` (deferred to INT per human 2026-12-17):** `SimrsAccessService` stays inside `lib/ui/account/simrs/` now and moves to `lib/data/repositories/simrs/` at INT if desired.
- **`CR-T4-6` (done in `track/t4-account` per human 2026-12-17):** `test/ui/shell/arsita_shell_test.dart` updated in S1; coordinate during T4 rebase over T5.
- **Uncommitted doc changes present on branch before S1 started:** `.agents/docs/api-contract.md`, `.agents/docs/api-requirements.md`.
