# T4: Akun (account) and Slip Gaji (payslip)

Branch `track/t4-account` from `kit-v1`. Worktree `~/arsita-wt/t4`.

## Goal

A complete Akun menu and a Slip Gaji flow that is honest about what the API can serve. No "Segera hadir" and
no dead buttons.

## Sources

- `02-audit/_web-behaviour/` for akun and slip-gaji; `.agents/Design/05-akun/*`, `07-slip-gaji/*`
- `js/account.js` (1211 lines) and `css/account.css`; `scan.html`: Reset PIN popup 8759–8799, profile popup
  around 8800, payslip period 8551–8653, preview 8654–8732; JS 11699–12849
- `.agents/docs/api-requirements.md` (what the API lacks) and `api-contract.md` (`GET /v1/me`,
  `POST /v1/payslip` answers 501 `PAYROLL_PENDING`, `INVALID_PIN` must not sign out)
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

D4: profile photo, profile edit, SIP, PIN change and Akses SIMRS have no API. The menu shows only entries that
work. Entries from the web that cannot work are **not shown**, unless the audit finds that the web shows them
and a short honest dialog ("Hubungi SDM") is the better parity; that choice is recorded in the audit with the
reason. D5: no payslip preview or PDF.

## Tasks

- [ ] T4.1 Fill `02-audit/akun.md` and `slip-gaji.md`, including the placeholder table.
- [ ] T4.2 Akun menu in the web's order and styling, built from `ArsitaDialog` and kit tiles: Profil, Reset PIN,
      Logout. The existing `AccountOverlay` is the base; extract its tile only if another screen needs it.
- [ ] T4.3 Profil (read only): name, NIP, division, status, bound device id, app version, "Untuk mengubah
      data, hubungi SDM". The app version comes from the platform (check R2 for the package decision; if a new
      package would be needed, file a request and show nothing instead).
- [ ] T4.4 Reset PIN: information dialog "hubungi SDM" (web 8759–8799 for layout and wording).
- [ ] T4.5 Logout: keep `ArsitaConfirmDialog` flow and the cleanup in `app.dart` (T5 owns `app.dart`).
- [ ] T4.6 Slip Gaji: NIP read only, month and year through `PeriodPickerDialog`, then the PIN **every time**
      with `PinKeypad` (6 digits), `POST /v1/payslip` through a new `PayslipRepository` (abstract, remote, fake).
      `PAYROLL_PENDING` shows "Slip gaji belum tersedia". `INVALID_PIN` stays on the dialog, clears the dots,
      does not sign out. PIN lives in memory only for the request and is cleared after every attempt and on close.
- [ ] T4.7 Wiring in `account_routes.dart` and `account_providers.dart` (replace the Slip Gaji placeholder).
- [ ] T4.8 Tests: each payslip error, PIN cleared after every attempt and on close, `INVALID_PIN` keeps the
      session, logout, small screens.
- [ ] T4.9 Migrate your folders to tokens and strings; `06-reports/T4-report.md`.

## Out of scope

Profile photo, edit profile, SIP, SIMRS, payslip file viewer.

## Accept

Analyze and tests green. Human: walk every Akun entry and the payslip error path on a phone (G3).
