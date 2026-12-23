# ARSITA REST API contract (app view)

Taken from the Rust team's documentation (server commit `4dd4560`, first written from `0ac9d8d`). Server address, PINs and device IDs
are left out on purpose: this repository is public. **Ask the Rust team before committing this file.**

When the server and this file disagree, stop and report it. Do not guess a field or add an endpoint.

**Revision 2026-12-17.** The rows for profile, photo, PIN change, SIMRS, payslip and leave cancel were rewritten from
the Rust team's own `README.md` (section names are cited as `README §...`) and the route table in `src/main.rs`
(`main.rs routes`), both read in `../Rust_REST-API/source/`. Anything not stated there is marked **(unverified)**:
it was inferred and must be checked against a live answer before the app depends on it. Read at commit `4dd4560` of the Rust repository (`git -C ../Rust_REST-API/source log`); newer than `0ac9d8d`. Shapes were settled from `src/*.rs` and `postman/ARSITA-API-Contoh.postman_collection.json` ("Contoh Respons", recorded on dummy data); only what none of them show stays **(unverified)**.

## Conventions

- JSON. `POST` sends `Content-Type: application/json`.
- All `/v1` routes except login need `Authorization: Bearer <token>` **and** `X-Device-Id` (the
  `device_id` used at login).
- Identity always comes from the session. Never send an employee ID.
- Times are server local time (WIB, UTC+7) as ISO 8601 **without a zone**: `2026-12-14T08:00:00`.
  `DateTime.parse` would read them in the phone's zone, which is wrong. Parse them as UTC+7.
- Errors: `{"code": "...", "message": "...", "retry_after_seconds": null}`. Branch on `code`, show `message`.

## Endpoints

| Method and path | Request | Success |
| --- | --- | --- |
| `GET /health` (no auth) | – | `{status, writes_enabled}`. The login screen reads it: unreachable or `writes_enabled:false` shows a notice |
| `GET /v1/config` (no auth) | – | `{pin_min_length, pin_max_length}`, today `6` and `6` (follows the web's `pin_policy`, cut to the `mpin` column width). The Reset PIN form reads it and falls back to 6 and 6 on any failure. **Not on the test server until the Rust team deploys** (answers `404` until then) (`answers-still-open.md`) |
| `GET /ready` (no auth) | – | `{status, writes_enabled, staff_schema:{ready, missing_tables, missing_columns}}` |
| `POST /v1/login` (no auth) | `{pin, device_id}`; `device_id` 1–100 ASCII, no spaces | `{token, expires_at, profile_missing_fields}`; the last is a list of `employee_type_id`, `gender`, empty when complete (README §Kontrak HTTP, Masuk) |
| `GET /v1/session` | – | `{karyawan_id, expires_at}` |
| `DELETE /v1/session` (alias `POST /v1/logout`) | – | `{status:"ok"}` (README §Kontrak HTTP, Keluar; main.rs routes) |
| `GET /v1/me` (alias `GET /v1/profile`) | – | `{id, name, real_name, email, phone, birth_date, gender, position, nip, nik, employment_status, division:{id,name}, employee_type:{id,name}, sip:{required, number, valid_until}, active, device:{id,bound}, options:{divisions:[{id,name}], employee_types:[{id,name}], employment_statuses:[string]}}`. Every text field can be `null` (empty strings and `0000-00-00` become `null`); `gender` is `L`, `P` or `null`; no PIN or hash; **no photo field** (use `GET /v1/profile/photo`). `sip.number` and `sip.valid_until` are `null` unless `sip.required` is true. **`options.employee_types` is an empty list when the server table `tipe_pegawai` is missing (develop today), and `employee_type` is then `{id:null,name:null}`**: the form must cope with an empty dropdown. `options.employment_statuses` is a plain list of strings (`PNS, CPNS, PPPK, BLU, THL, MOU, OUTSOURCING, MAGANG`). Source: `src/profile.rs` `view`, `options`, `schema` |
| `PATCH /v1/me` (alias `PATCH /v1/profile`) | partial JSON, at least one of `name, real_name, email, phone, position, nip, nik, birth_date, gender, employment_status, division_id, employee_type_id, sip_number, sip_valid_until`; rules below | the new profile, same shape as `GET /v1/me` (README §Ubah profil; `src/profile.rs` `view` serves both) |
| `GET /v1/profile/photo` | – | `{user_photo, has_photo, photo_url, default_photo}`; `photo_url` is `"/v1/profile/photo/file"` or `null`; `default_photo` is `icon_cewe.png` for `P`, else `icon_cowo.png` (`src/photo.rs` `body`, `default_photo`) |
| `GET /v1/profile/photo/file` | session headers | JPEG image of the session owner; `404 PHOTO_NOT_FOUND` ("Foto profil belum ada") when none (README §Kontrak HTTP; Contoh Respons) |
| `POST /v1/profile/photo` | `multipart/form-data`, field `photo`; JPEG, at most 200 KB, at most 4096 px each side and 16 megapixels; needs `ENABLE_WRITES` | the same four fields as `GET /v1/profile/photo` plus `message` ("Foto profil berhasil diperbarui.") (`src/photo.rs` `upload`) |
| `DELETE /v1/profile/photo` | – | the same four fields (`has_photo:false`, nulls) plus `message` ("Foto profil dihapus. Foto default sudah dipakai.") (`src/photo.rs` `delete`) |
| `POST /v1/pin/change` | `{old_pin, new_pin}` | `{status:"ok", message:"PIN berhasil diperbarui", revoked_other_sessions:n}` (`src/auth.rs`, end of `change_pin`) |
| `POST /v1/profile/sip` | – | **always `503 SIMRS_UNAVAILABLE`** (README §Akses SIMRS; `src/simrs.rs` `update_sip`) |
| `GET /v1/simrs/access/me` | – | `{eligible, eligibility_message, karyawan_id, nama, photo_url, default_photo, pegawai_id_simrs, qr_required, login_mode:"qr"\|"password", location_required, st_akses_simrs, tolerance:{available, limit_days, manual_allowed, used_days, remaining_days, usage_percent, over_limit_days, violation_days, today_used, today_qr, period, prospective_day_ordinal, dates, qr_dates, date_ordinals, date_statuses}}` (`src/simrs.rs` `access_me`; Contoh Respons "bukan dokter"). Value types of the `tolerance` fields other than `available`, `limit_days` (7) and `manual_allowed` are **(unverified)**: the example is a non-doctor with nulls. SIMRS scan, inspect, history and Login Dokter are **not built** (README §Akses SIMRS) |
| `GET /v1/schedule?from&to` | dates `YYYY-MM-DD`, at most 366 days | `{days:[{date, source, shifts:[{shift, start, end}]}]}` |
| `GET /v1/schedule/today` | – | `{status, open_since, last_scan, earliest_checkout, schedule:{date, source, shifts}}`. Also `open_forgotten` (the same handler as `GET /v1/attendance/today`): true when the open check-in is from an earlier date and more than 13 h old. A check-out that only closed such a check-in does not count, so `status` is `belum` again (2026-12-22) |
| `GET /v1/locations` | – | `{locations:[{id, name, lat, lng, radius}]}` |
| `POST /v1/attendance/scan` | see below | see below |
| `POST /v1/attendance/gps-report` | `{lat, lng, accuracy, provider}`, no other field; needs `ENABLE_WRITES` | `200 {status:"ok"}`. Writes one log row (reason `mock_location`) for the web admin and **never blocks the employee**. At most 10 per employee per hour (`429 GPS_REPORT_LIMIT`). The app sends it when it finds a mock location, ignores every failure, and still holds the scan. **Not on the test server until deployed** (`404` until then) |
| `GET /v1/attendance/summary?from&to` | at most 366 days | `{days:[{date, first_in, scheduled_end}], days_present}` |
| `GET /v1/attendance/history?from&to&page&per_page` | `per_page` 1–100, default 20 | `{records:[{id, scanned_at, status, type, auto_closed}], page, per_page, has_more}`, newest first |
| `GET /v1/leave/types` | – | `{types:["Tahunan","Melahirkan","Sakit","Izin","Haji","Umroh","Dinas Luar"]}` |
| `GET /v1/leave` | – | `{requests:[{id, type, start_date, end_date, reason, status, rejection_reason, created_at}]}`, newest first |
| `POST /v1/leave` | `{type, start_date, end_date, reason}` | `{id, status:"Menunggu"}` |
| `POST /v1/leave/{id}/cancel` | no body | `{id, status:"Dibatalkan"}`. The server **deletes** the pending request, so it is gone from `GET /v1/leave` afterwards (README §Kontrak HTTP, Batalkan cuti; §Cuti). The older "stays as Dibatalkan" note was wrong |
| `POST /v1/payslip` (alias `POST /v1/payslip/ticket`) | `{period:"YYYY-MM", pin}`, PIN asked on every access, at most 72 bytes; needs `ENABLE_WRITES` (`src/auth.rs` `payslip`) | `{type, period, exp, url}`: `type` is the employee kind (example `blu`), `exp` a Unix time in seconds, `url` a **signed link valid for 60 seconds** to a PDF made by the PHP system, **not PDF bytes** (`src/payslip.rs`; Contoh Respons). The host in `url` comes from the server setting `SLIP_BASE_URL`. On the develop server it answers `503 SLIP_SCHEMA_PENDING` today. A wrong PIN answers `401 INVALID_PIN` |
| `POST /v1/payslip/pdf` | `{period:"YYYY-MM", pin}`, same checks as `POST /v1/payslip` | **Not PDF in JSON:** `200` with `Content-Type: application/pdf` and `Cache-Control: no-store`; the body is the PDF (at most 5 MB). The API fetches it from the web itself, so the app never contacts the web. **Written 2026-12-19 on the Rust repo's branch `feat/payslip-pdf` (README §Slip gaji); not on any server yet.** The app uses this route, not `POST /v1/payslip` (the signed link stays in the contract, unused). The app also refuses a body that is over 5 MiB, whose type is not `application/pdf`, or that does not start with `%PDF-` (`CLIENT_NOT_A_DOCUMENT`, shown as "Slip gaji tidak ditemukan") |
| `GET /v1/attendance/monthly?month=YYYY-MM` | – | `{month, from, to, totals:{present_days, late_days, late_minutes, late_total, overtime_minutes, overtime_total}, days:[{date, first_in, last_out, late, late_minutes, leave:{code,type,status}\|null, matched_shift:{shift,start,end}\|null, overtime_minutes, schedule:{date,shifts}, status}]}` (`src/recap.rs`; Contoh Respons). Bad month answers `400 INVALID_INPUT`. **Riwayat uses it for lateness only** (`late`, `late_minutes` of the first check-in; the server's rule is the web's: 1 to 240 minutes after the division shift start, not on approved-leave days or weekends without a shift). Sessions, two-shift days and the auto-closed note still come from history. On any failure the app falls back to its own rule. A day's `last_out` counts an auto-closed check-out |
| `POST /v1/tracking`, `POST /v1/tracking/batch`, `GET /v1/tracking/history?date=` | – | GPS tracking; not used by the app yet (README §Pelacakan GPS) |
| `POST /v1/attendance/manual` | – | always `403 MANUAL_DISABLED` (README §Kontrak HTTP) |

Values: `schedule/today.status` is `belum`, `sudah masuk` or `sudah pulang`. History `status` is `masuk` or
`pulang`. Leave `status` is `Menunggu`, `Disetujui`, `Ditolak` or `Dibatalkan`. `source` is `individu` or
`divisi`. `shift` is `null` on the special Friday range. Night shifts end on the next date.

### Scan

    {"token": "<QR text, unchanged>", "scan_id": "<uuid per QR read>",
     "lat": 0.0, "lng": 0.0, "accuracy": 10, "provider": "gps", "is_mock": false}

    {"attendance_id": 1, "status": "masuk", "scanned_at": "...", "auto_closed": false,
     "message": "Masuk berhasil", "retry_after_seconds": 30}

- The QR is valid for **15 seconds**, for one employee.
- `provider` must be exactly `gps`, `network` or `fused` (any other text raises the fake-GPS score). The body holds no other field: `developerOptions`, `adbEnabled` and versions are refused with `400` and the owner said not to send them.
- Resending an **identical** body is safe (idempotent). The server decides in or out.
- 30 s between scans, 10 s after a scan that closed a forgotten shift (use `retry_after_seconds`). At least 3 h between check-in and check-out.
- Forgotten check-out: more than 13 h after the scheduled end, a scan only closes the old shift
  (`auto_closed: true`). The employee scans again to check in. In history and the month such a row is a normal check-out marked "closed automatically" (owner, 2026-12-15; confirmed 2026-12-23: green, or orange if late). A day with no check-out yet, today included, is blue.
- Two shifts in one day are allowed; the summary counts one day of attendance.

## Sessions and devices

- A session lasts 7 days, absolute, no refresh. Logging in revokes the previous session.
- The account binds to the first `device_id` that logs in. SDM resets it in the **web admin** (the API has no reset route); the app tells the employee to contact the Admin. `403 DEVICE_MISMATCH` carries `reason`: `bound_other_device`, `device_used_by_other`, `invalid_device_id`, `session_device_changed`. A new or factory-reset phone has a new device ID.
- PIN **change** exists (`POST /v1/pin/change`, needs the old PIN). There is no self-service reset: a forgotten PIN is handled by SDM (README §Ganti PIN).
- Login is limited to 5 failures per device in 15 minutes and 100 per IP address.

## Error codes

| HTTP | Code | App behaviour |
| --- | --- | --- |
| 400 | `INVALID_INPUT` | Show message, fix the input |
| 400/422 | `INVALID_REQUEST` | App bug: generic message |
| 401 | `SESSION_EXPIRED` | Clear session, go to login |
| 401 | `INVALID_PIN` | Show on login or payslip; suggest contacting SDM. **Must not** sign the user out |
| 403 | `DEVICE_MISMATCH` | Explain that the account is bound to another phone; contact SDM; sign out |
| 403 | `INVALID_QR` | "QR is not an ARSITA code", allow rescan |
| 403 | `OUTSIDE_RADIUS` | Ask to move closer |
| 403 | `LOCATION_INACTIVE` | Show message |
| 403 | `GPS_BLOCKED` | Show message, contact SDM |
| 404 | `LEAVE_NOT_PENDING` | Refresh the list |
| 404/405 | `NOT_FOUND`, `METHOD_NOT_ALLOWED` | App bug: generic message |
| 409 | `QR_USED`, `QR_INACTIVE` | Reopen the camera for the next QR |
| 409 | `SCAN_COOLDOWN`, `MIN_WORK` | Countdown from `retry_after_seconds` |
| 409 | `LEAVE_OVERLAP` | Show message, keep the form |
| 415 | `UNSUPPORTED_MEDIA_TYPE` | App bug |
| 429 | `PIN_LIMIT` | Disable the keypad for `retry_after_seconds` |
| 501 | `PAYROLL_PENDING` | Old answer for the payslip. Keep the mapping, but the server now answers the 400, 403 and 503 codes below |
| 503 | `UNAVAILABLE`, `READ_ONLY`, `TX_DEADLOCK`, `LEAVE_SCHEMA_PENDING` | Show message, allow retry. `READ_ONLY` means the server has `ENABLE_WRITES` off: login, logout, payslip, PIN change, profile, photo, leave, scan and tracking are all refused (README §Ubah profil, §Ganti PIN) |
| 400 | `VALIDATION_ERROR` | Profile save: has `field` (null for an empty body or unknown field). Show the message at that field |
| 403 | `FIELD_NOT_EDITABLE` | Profile save sent an account column (`field` tells which). App bug: the app never sends those |
| 403 | `NOT_ELIGIBLE` | Account is not active. Show message |
| 503 | `PROFILE_SCHEMA_PENDING` | Saving a value in `employee_type_id`: the server table is missing on develop. Show message |
| 400 | `PIN_UNAVAILABLE` | PIN change: the new PIN is already in use. Ask for another PIN (generic message) |
| 403 | `OLD_PIN_MISMATCH` | PIN change: old PIN is wrong. Stay on the form, **do not sign out** |
| 429 | `PIN_LIMIT` (PIN change) | 3 tries per 24 hours, successes included, shared with the web. Show message, disable submit for `retry_after_seconds` |
| 503 | `PIN_SCHEMA_PENDING` | PIN change not possible on this server yet |
| 400 | `PHOTO_REQUIRED`, `PHOTO_TOO_LARGE`, `PHOTO_INVALID` | Photo upload: pick another photo |
| 404 | `PHOTO_NOT_FOUND` | No photo on the API server: show the default avatar |
| 400 | `NIP_MISSING` | Payslip: the NIP is empty. Contact SDM |
| 403 | `SLIP_NOT_VERIFIED`, `SLIP_TYPE_UNSUPPORTED` | Payslip: waiting for admin verification, or this employee type has no payslip |
| 503 | `SLIP_SCHEMA_PENDING`, `SLIP_UNAVAILABLE` | Payslip is not set up on the server yet |
| 502 | `SLIP_UPSTREAM_REFUSED` | `POST /v1/payslip/pdf`: the web refused the signed link (web and API keys differ). Contact IT. App text: "Slip gaji belum dapat diambil. Silakan hubungi Tim EDP." |
| 404 | `SLIP_NOT_FOUND` | `POST /v1/payslip/pdf`: no slip for that period. The app opens the preview's "not found" state ("Slip gaji tidak ditemukan") |
| 502 | `SLIP_UPSTREAM_FAILED` | `POST /v1/payslip/pdf`: the web is unreachable, too slow (10 s), answered another status, sent something that is not a PDF or over 5 MB. Retry allowed. App text: "Slip gaji belum dapat diambil. Silakan coba lagi." |
| 503 | `SIMRS_UNAVAILABLE` | Needs the SIMRS database, not available |
| 403 | `MANUAL_DISABLED` | Manual attendance is off |

## Profile save rules (README §Ubah profil)

- Needs `ENABLE_WRITES=true` on the server, else `503 READ_ONLY`.
- Fields not sent do not change. Text is trimmed; `null` or `""` empties an optional column.
- Limits: `name` required, at most 200; `real_name` 150; `email` valid, 50; `phone` digits, space, `+ ( ) . -`, 20;
  `position` 50; `nip` 50 and not used by another employee; `nik` exactly 16 digits, not all zero, not used by another
  account; `birth_date` `YYYY-MM-DD`, 1900 to today; `gender` `L` or `P`;
  `employment_status` exactly `PNS, CPNS, PPPK, BLU, THL, MOU, OUTSOURCING` or `MAGANG`;
  `division_id` and `employee_type_id` positive integers that exist; `sip_number` 100, `sip_valid_until` a date.
- SIP only for employee types 1, 2 and 8 to 17 (README §Ubah profil, Aturan SIP). For doctors (type 1) the number is
  managed in SIMRS and a different number is refused; the date can change.
- The employment columns (`position, nip, nik, employment_status, division_id, employee_type_id, SIP`) can be edited by
  the employee for now, as in the web. The Rust team says this may be limited later.
- The web's own limits differ from the server's (the web allows `email` 254, `phone` 30, `position` 255). **The server's
  limits win in the app.**

## PIN change rules (README §Ganti PIN)

- `new_pin`: digits only. The length follows the web's `pin_policy` (owner, 2026-12-18: the web is the single source),
  **6 to 6 by default**, read at `GET /v1/config` and never above the `mpin` column width (8 on develop). A wrong length answers
  "PIN harus 6 digit" (or "PIN harus 6 sampai 8 digit" when min differs from max). Other `new_pin` messages: "PIN baru wajib diisi",
  "PIN harus angka". Show the message at the field. Login checks no length, so an old longer PIN still signs in, but the login keypads
  (web and app) stop at 6.
- Wrong shape: `400 VALIDATION_ERROR` with `field` `old_pin` or `new_pin`, no quota used.
- Quota: 3 tries per employee per 24 hours, **successes count**, shared with the web (`429 PIN_LIMIT`).
- On success the server revokes the employee's other Android sessions; this session stays signed in.

## Payslip rules (README §Slip gaji, `src/payslip.rs`)

- PIN is checked first (5 wrong tries per 15 minutes), then: `503 SLIP_SCHEMA_PENDING` (column `slip_verified` missing),
  `400 NIP_MISSING`, `403 SLIP_NOT_VERIFIED`, `403 SLIP_TYPE_UNSUPPORTED` (only pns, pppk, blu, p3k, thl have a payslip),
  `503 SLIP_UNAVAILABLE` (server has no signing key or base URL).
- **Decided (owner, 2026-12-18), replacing the earlier "app fetches the signed link" decision:** the API passes the PDF through
  (`POST /v1/payslip/pdf`), so the app only ever talks to the Rust API and `SLIP_BASE_URL` needs no public address. The app calls
  it after the PIN step, keeps the bytes in memory only, and shows them in the preview (`Design/07-slip-gaji/preview.md`).
  Until the route is deployed, a real server answers `404` (no such route) and the app shows its generic message.

## Photo rules (README §Foto profil)

- Photos uploaded from the web and from the API are not visible to each other (separate folders).
- `default_photo` names the web's icon (`icon_cewe.png` or `icon_cowo.png`); the app shows its own asset, not a download.
- The image is fetched from `/v1/profile/photo/file` **with the session headers**, so it cannot be loaded by a plain URL.

## Observed on test server (phase 2 smoke run)

- `open_since` and `last_scan` when not null: ISO 8601 WIB string (`"string"`), same timestamp format as `scanned_at`.
- `attendance/summary.days[].scheduled_end`: nullable (`"null"` observed when no shift end applies).
- History `type`: `"auto"` observed for QR scan entries.
- `shift` numbers: `1` (`07:30–14:30`, Pagi), `2` (`14:30–21:30`, Sore), `3` (`21:30–07:30`, Malam), `null` (`07:30–16:30`, Friday/non-shift).
- `provider`: `"gps"` in scan examples; other values not yet tested via live scan POST.
