# T4 hand-off: progress so far and what the Rust API already has

Date: 2026-12-17. Written by the F0/T4 session on branch `track/f0-foundation` (nothing committed).
Read-only look at `../Rust_REST-API/source/` (`README.md`, `LAPORAN.md`, `src/main.rs` routes). No code there was changed.

## 1. Why this note exists

While starting T4.3 (Edit Profil) I asked which options the dropdowns should offer, because our
`.agents/docs/api-contract.md` says `/v1/me` returns only `{id, name, nip, active, division, device}`.
The human pointed out that the Rust backend has moved on. They are right: our contract and decisions D4 and D5
were written against an older API. **T4.3 and everything after it is paused until the main agent confirms the plan below.**

## 2. What this session finished

| Item | State |
| --- | --- |
| F0 foundation (tokens, kit widgets, guard, wiring split, data additions) | done, 20 of 20 boxes, report in `F0-report.md`; the human ran `tool/verify.sh`, it passed |
| T4.2 Akun menu exactly like the web (name, Edit Profil, Reset PIN, Akses SIMRS, Logout) | done, **not yet seen on a phone** |
| T4.1 audit of the Akun menu (`02-audit/akun.md`, rows A-01 to A-29, placeholder table) | done for the menu only |
| Kit additions for the Akun dialog (CR-T4-1 in `change-requests.md`) | done, uncommitted, to review at G2 |
| Edit Profil (T4.3), Reset PIN and Akses SIMRS (T4.4), Slip Gaji (T4.6) | **not started** (the three Akun entries open a temporary "Segera hadir" dialog marked `TODO(T4.3/T4.4)`) |

Checks on the last run: `tool/flutterw analyze` no issues; full `tool/flutterw test` 395 passed; token guard OK;
cite checker OK for `lib/ui/account` (15) and the kit (210). I did not run `tool/verify.sh` and did not build an APK in this step.

## 3. What the Rust API already offers (from its README, LAPORAN and route table)

Routes in `src/main.rs`, newer than our `api-contract.md`:

| Route | What it does (backend's own words, summarised) | T4 use |
| --- | --- | --- |
| `GET /v1/me` (alias `/v1/profile`) | Now also returns `real_name`, `email`, `phone`, `birth_date`, `gender` (L/P), `position`, `nik`, `employment_status`, `employee_type` (id, name), `sip` (required, number, valid_until), and **`options`** (`divisions`, `employee_types`, `employment_statuses`) | fills every Edit Profil field and all three dropdowns |
| `PATCH /v1/me` (alias `/v1/profile`) | Partial JSON update. Fields: `name`, `real_name`, `email`, `phone`, `position`, `nip`, `nik`, `birth_date`, `gender`, `employment_status`, `division_id`, `employee_type_id`, `sip_number`, `sip_valid_until`. Writes only when `ENABLE_WRITES=true`. Errors include `FIELD_NOT_EDITABLE` (403), `PROFILE_SCHEMA_PENDING` (503 when `employee_type_id` is set on develop) | Simpan Data |
| `GET/POST/DELETE /v1/profile/photo`, `GET /v1/profile/photo/file` | Profile photo, stored in a local folder of the API. Limits: JPEG, size and pixel limits (see README) | Foto Profil |
| `POST /v1/pin/change` | Same as PHP `reset_pin`. PIN length 6 to 8 digits on develop (`mpin` is `varchar(8)`), 3 attempts per 24 hours, other Android sessions are revoked, this session stays | Reset PIN |
| `POST /v1/profile/sip` | Doctor SIP in SIMRS. Answers 503 today | SIP section (doctor only) |
| `GET /v1/simrs/access/me` | Partial: scan/inspect only; history and Login Dokter are not built | Akses SIMRS (partly) |
| `POST /v1/payslip` (alias `/v1/payslip/ticket`) | Signed ticket like PHP. On develop it answers 503 `SLIP_SCHEMA_PENDING` (the `slip_verified` column and `SLIP_SECRET_KEY`, `SLIP_BASE_URL` are missing) | Slip Gaji |
| `GET /v1/attendance/monthly?month=YYYY-MM`, `POST /v1/attendance/manual` (403 like PHP), `POST /v1/tracking*` | New | not T4 |

## 4. What this changes in our plan

1. `.agents/docs/api-contract.md` and `api-requirements.md` are **stale**. Both say there is no API for profile edit, photo,
   PIN change, SIMRS and payslip. The contract needs re-reading against the backend README (request and response shapes,
   error codes) before any T4 code.
2. Decision **D4** (random success or failure in demo mode, honest "not available" dialog otherwise) was made on that stale
   premise. For Edit Profil, Foto Profil and Reset PIN a real call now exists, so the remote repositories should call it.
   Demo mode can still use fakes, but the random success or failure idea is probably only needed for the parts still missing
   (SIMRS history and Login Dokter, SIP, the payslip while it answers 503). This needs the human's confirmation.
3. Decision **D5** (payslip placeholder page) is similar: the real answer today is `SLIP_SCHEMA_PENDING`, so the screen needs
   a state for it.
4. The dropdown question disappears: `options` comes with `/v1/me`, so nothing needs to be invented.
5. The `EmployeeProfile` model (`lib/domain/models/employee_profile.dart`) and `RemoteProfileRepository` only know the old
   fields. They need the new ones plus `updateProfile`, `uploadPhoto`, `deletePhoto`, `changePin` calls (owner: T4 data work).
6. The API has `PROFILE_SCHEMA_PENDING`, `SLIP_SCHEMA_PENDING`, `FIELD_NOT_EDITABLE`, `PIN` quota and similar codes that
   `error_messages.dart` does not map yet.
7. The backend notes that employee rows can be edited by the employee themselves (position, NIP, NIK, status, division,
   type), "temporarily, a coordinator decision, likely limited later". The web allows the same, so we copy the web, but
   keep this in mind.

## 5. Questions for the main agent (and the human)

1. Should T4 use the real endpoints above now, with fakes only in demo mode? (Recommended: yes.)
2. Is the backend README the source of truth for the contract, or is there a newer file? `Rust_REST-API/source`, see the correction below:
   (Correction: `Rust_REST-API/source` **is** a git repository, HEAD `4dd4560`; I had run `git` one folder too high.) The newest `arsita-api.new.exe` is dated 2026-12-16.
3. Which server base URL and build should the next demo APK use? (`providersRemote` still has no attendance or QR
   providers, and the release build says `API_BASE_URL` is not configured.)
4. Wording for states the API cannot serve yet (`SLIP_SCHEMA_PENDING`, SIMRS history, SIP): to be approved by the human.

## 6. Next step once confirmed

Re-read `Rust_REST-API/source/README.md` sections for profile, photo, PIN and payslip; update `api-contract.md`,
`api-requirements.md`, D4 and D5 and the T4 track file; then continue with T4.3 on the real endpoints.

## 7. Update after the planning session replied (2026-12-17)

The planning session confirmed: real endpoints in T4, fakes only in demo mode; random success or failure only for SIMRS history,
Login Dokter, SIP and the payslip while it answers `SLIP_SCHEMA_PENDING`; the backend README is evidence for rewriting the
contract (not a replacement); the server address and demo build stay with the human; wording stays with the human.

Done since the note above (docs and strings only, no screen code, nothing committed):

| Item | Where |
| --- | --- |
| Contract rewritten with a citation per row and "unverified" marks | `.agents/docs/api-contract.md` (8 marks) |
| Gaps doc rewritten; open questions 10 to 15 added | `.agents/docs/api-requirements.md` |
| D4 and D5 revised | `.agents/reboot/00-README.md` |
| T4 track updated, new task T4.2a (data layer for the real API) | `.agents/reboot/04-tracks/T4-account-payslip.md` |
| CR-T4-2 (API moved, notice for T1 to T3) and CR-T4-3 (new error codes) | `.agents/reboot/05-registry/change-requests.md` |
| 18 new `ApiErrorCode` constants and sentences; `READ_ONLY` now its own sentence | `api_exception.dart`, `error_messages.dart`, `test/ui/core/error_messages_test.dart` |

Checks: `tool/flutterw analyze` no issues; tests in `test/ui/core`, `test/ui/account`, `test/ui/shell` 177 passed; token guard OK;
cite checker 212 OK, 0 bad. Full test suite not re-run after this step.

### Sentences pending the human's approval

All are in `lib/ui/core/strings/error_messages.dart` under "PENDING APPROVAL":
`VALIDATION_ERROR` "Data belum sesuai. Periksa isian lalu coba lagi."; `NOT_ELIGIBLE` "Akun Anda tidak aktif. Silakan hubungi SDM.";
`PROFILE_SCHEMA_PENDING` "Data ini belum dapat disimpan di server. Silakan hubungi SDM."; `PIN_UNAVAILABLE` "PIN baru tidak dapat dipakai. Pilih PIN lain.";
`OLD_PIN_MISMATCH` "PIN lama salah."; `PIN_SCHEMA_PENDING` "Penggantian PIN belum tersedia di server. Silakan hubungi SDM.";
`PHOTO_REQUIRED` "Pilih foto terlebih dahulu."; `PHOTO_NOT_FOUND` "Foto profil belum ada."; `NIP_MISSING` "NIP Anda belum terisi. Silakan hubungi SDM.";
`SLIP_NOT_VERIFIED` "Slip gaji Anda belum diverifikasi. Silakan hubungi SDM."; `SLIP_TYPE_UNSUPPORTED` "Slip gaji tidak tersedia untuk jenis kepegawaian Anda.";
`SIMRS_UNAVAILABLE` "Fitur ini belum tersedia di server. Silakan hubungi SDM."; `MANUAL_DISABLED` "Presensi manual dinonaktifkan.";
`READ_ONLY` "Server sedang tidak menerima perubahan. Silakan coba lagi nanti.". `SLIP_SCHEMA_PENDING` and `SLIP_UNAVAILABLE` reuse the
contract sentence "Slip gaji belum tersedia"; `PHOTO_TOO_LARGE` and `PHOTO_INVALID` reuse web text (`js/account.js:630`, `:563`).

### Update 3 (planning session review, same day)

The planning session checked the contract edits against the README and `src/` and found them correct, with these corrections, now made:
the contract cites commit `4dd4560`; the unverified shapes were settled from `src/profile.rs`, `src/photo.rs`, `src/auth.rs`,
`src/simrs.rs`, `src/payslip.rs`, `src/recap.rs` and the Postman "Contoh Respons"; **`GET /v1/me` has no photo field** (an earlier line
in this note was wrong; the photo comes from `GET /v1/profile/photo`); `options.employee_types` is **empty** while the server table is missing.
Questions 11 and 12 are answered. The human's answers: the next demo APK runs in **demo mode with fakes** (DEMO banner), so the real
calls will be written and tested but **cannot be seen on a phone yet**; no server address goes in the repo; wording is approved at G2.

New open point found while reading `src/payslip.rs`: the payslip link points at the **PHP web host** (`SLIP_BASE_URL`), and the project rule
is that the app never calls the PHP system. Question 14 in `api-requirements.md` asks the human.

### Not decided here (the human's)

Which server and build to use for a demo APK (`API_BASE_URL` stays in the uncommitted `env/dev.json`); and the wording above.
