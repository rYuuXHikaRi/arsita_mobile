# T4: Akun (account) and Slip Gaji (payslip)

Branch `track/t4-account` from `kit-v1`. Worktree `~/arsita-wt/t4`.

## Goal

An Akun menu and a Slip Gaji flow that look and read exactly like the web. Where the API cannot serve an action,
the screen is still there and the action says so honestly. No "Segera hadir" and no fake success.

**Updated 2026-12-17: the Rust API now serves profile, photo, PIN change and the payslip link** (`api-contract.md`, revised
that day). T4 calls the real endpoints; fakes are for demo mode only. The random success or failure of decision D4 stays only
for SIMRS and SIP. Anything the API shape does not state is marked "unverified" in the contract: check it against a live
answer before relying on it.

## Sources

- `02-audit/_web-behaviour/` for akun and slip-gaji; `.agents/Design/05-akun/*`, `07-slip-gaji/*`
- `js/account.js` (1211 lines) and `css/account.css`; `scan.html`: Reset PIN popup 8759–8799, profile popup
  around 8800, payslip period 8551–8653, preview 8654–8732; JS 11699–12849
- `.agents/docs/api-requirements.md` (what the API lacks) and `api-contract.md` (`GET /v1/me`,
  `POST /v1/payslip` answers a signed link, or 503 `SLIP_SCHEMA_PENDING` on develop; `INVALID_PIN` must not sign out)
- `.agents/plan/06-account-payslip.md`

## Owns / must not touch

Owns: section T4 in `05-registry/ownership.md`, plus the single file
`lib/data/services/api/models/payslip_dto.dart` (new). Reads `ProfileRepository` and `SessionRepository`.
Does not edit the shell or the kit.

## Kit parts to use

`ArsitaDialog`, `ArsitaConfirmDialog`, `LabeledValueRow`, `ArsitaButton`, `ArsitaSelectField`,
`PeriodPickerDialog`, `PinKeypad` and `PinDots`, `ArsitaTextField` (read-only NIP), `ArsitaToast`,
`AsyncStateBody`.

## Decisions that govern this track

D4 (changed 2026-12-17, see `00-README.md`): **copy the web exactly.** All four Akun entries are shown and every
screen behind them is built from `_web-behaviour/akun.md` (current web, with the PIN Lama field). The API has no
endpoint for profile edit, photo, PIN change or SIMRS, so in demo mode their final action (Simpan Data, Simpan
Foto, Simpan PIN, SIMRS scan and login) randomly ends in a success or a failure, using the web's own dialogs
(a fake repository per feature, with a way to force the result in tests). Outside demo mode it ends in an honest
"not available" dialog. `image_picker` 1.2.1 is approved for Foto Profil. Edit Profil can only fill the
fields `GET /v1/me` returns (name, NIP, division); leave the others empty and say so in the audit. D5 (changed): build the
Slip Gaji period step, the PIN step and the preview (zoom, fullscreen, Download, Tutup). Demo mode shows a drawn
placeholder page; no PDF package yet.

## Tasks

- [x] T4.1 Fill `02-audit/akun.md` and `slip-gaji.md`, including the placeholder table.
      (Done: Akun menu rows A-01 to A-29, Edit Profil/Foto Profil/Reset PIN/Akses SIMRS rows A-30 to A-48,
      and Slip Gaji rows S-01 to S-13 + placeholder table.)
- [x] T4.2 Akun menu exactly as the web: header "Pengaturan Akun", name, then Edit Profil, Reset PIN, Akses SIMRS,
      Logout, with the web's icons, descriptions and styling. The existing `AccountOverlay` is the base.
- [x] T4.2a Data layer for the real API: grow `EmployeeProfile` (all `GET /v1/me` fields and `options`), add
      `updateProfile`, `uploadPhoto`, `deletePhoto`, `fetchPhoto` and `changePin` to `ProfileRepository` with remote,
      demo and fake versions and tests. Shapes come from `src/*.rs` (questions 11 and 12 are answered). Done 2026-12-17: `EmployeeProfile` + `ProfileOptions`,
      `ProfileRepository.updateProfile/loadPhoto/fetchPhotoBytes/uploadPhoto/deletePhoto`, new `PinRepository`, `ApiClient.patch/postFile/getBytes`,
      `ApiException.field`, remote, demo and fake versions, tests. Server limits win over the web's limits. Not done yet: a `PayslipRepository`
      (T4.6) and a SIP save (always 503).
- [x] T4.3 Edit Profil with its Data Diri and Foto Profil tabs and the sticky footer (`Kembali`, `Simpan Data`),
      as in `js/account.js` and `_web-behaviour/akun.md`. Filled from `GET /v1/me`, dropdowns from its `options`; save is
      `PATCH /v1/me`. A refused write (`READ_ONLY`) keeps the form and says so. SIP section: only when `sip.required`;
      the SIMRS save follows D4 (random in demo mode, honest `503 SIMRS_UNAVAILABLE` outside demo).
      App version (`package_info_plus: 9.0.1`) shown at bottom of Edit Profil (human approved 2026-12-17).
      Foto Profil uses gender-aware Material icons (`Icons.face_3`/`Icons.face_6`) and an injectable `PhotoBytesPicker`
      hook while `CR-T4-4` (`image_picker: 1.2.1` in `pubspec.yaml`) is pending.
- [x] T4.4 Reset PIN with PIN Lama, PIN Baru, Konfirmasi PIN and the web's validation messages (scan.html 8759-8799,
      10804-10909); the save is `POST /v1/pin/change` (`OLD_PIN_MISMATCH` stays on the form; `PIN_LIMIT` is 3 per 24 h). Then Akses SIMRS: landing
      from `Design/05-akun/akses-simrs/landing.md` and `scan_simrs.html`; `GET /v1/simrs/access/me` in remote mode (service kept inside
      `lib/ui/account/simrs/` per human approval for CR-T4-5); unimplemented scan/history/doctor login show honest pending state outside demo and D4 random in demo.
- [x] T4.5 Logout: keep `ArsitaConfirmDialog` flow and the cleanup in `app.dart` (T5 owns `app.dart`).
- [x] T4.6 Slip Gaji: NIP read only, month and year through `PeriodPickerDialog`, then the PIN **every time**
      with `PinKeypad` (6 digits), `POST /v1/payslip` through a new `PayslipRepository` (abstract, remote, demo, fake).
      `SLIP_SCHEMA_PENDING`, `SLIP_UNAVAILABLE` and `PAYROLL_PENDING` show "Slip gaji belum tersedia"; `NIP_MISSING`,
      `SLIP_NOT_VERIFIED` and `SLIP_TYPE_UNSUPPORTED` have their own messages. `INVALID_PIN` stays on the dialog, clears the dots,
      does not sign out. PIN lives in memory only for the request and is cleared after every attempt and on close. Link fetch & PDF preview reserved per D5.
- [x] T4.7 Wiring in `account_routes.dart` and `account_providers.dart` (replace the Slip Gaji placeholder).
- [x] T4.8 Tests: each payslip error, PIN cleared after every attempt and on close, `INVALID_PIN` keeps the
      session, logout, Edit Profil, Reset PIN, Akses SIMRS, small screens (`320x568` at text scale `1.3`).
- [x] T4.9 Migrate your folders to tokens and strings; `06-reports/T4-report.md`.

## Out of scope

A real PDF renderer (waits for an API that serves a file).

## Accept

Analyze and tests green. Human: walk every Akun entry and the payslip error path on a phone (G3).
