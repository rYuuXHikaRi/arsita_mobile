# Answers to the "still open" items (mobile questions 1 to 9, and the WORK items)

> Read `README.md` in this folder first: it is the current summary. This file keeps the reasoning and the code references.

Written 2026-12-18, in reply to `2026-12-18_TODO_FOR_RUST_SIDE.md`, sections B and C. Follows
`2026-12-18_answers-from-rust-api.md`. Checked against the Rust repository at commit `4dd4560` (`src/*.rs`, `README.md`)
and, for web behaviour, the PHP repository (read only). Nothing was run against a live server.

This repository is public: no server address, key or PIN is in this file.
"Verified" means read in code. "Not verified" means I could not confirm it and say what would.

## B. Mobile questions 1 to 9

### 1. History `type`, `provider`, and shift names

`GET /v1/attendance/history` returns, per record: `id`, `scanned_at`, `status`, `type`, `auto_closed`
(`src/employee.rs`, `history`).

- `status`: `masuk` (in) or `pulang` (out). Verified: the scan only writes these two.
- `type`: the raw `attendance.type` column. Every row this API writes has `type = "auto"` (`src/scan.rs`, the INSERT).
  Rows made by the web, before manual requests were disabled, may carry another value. README says the web treats
  `manual` rows (and `type IS NULL`) as manual clock-outs, so expect `auto` and `manual`, and possibly null, in old data.
  **Not verified:** the full list of values in the shared database; that needs a `SELECT DISTINCT type` on develop.
  The app should show `auto` and unknown values the same way and must not fail on an unknown string.
- `provider` is **not in the history answer.** It is a field the app *sends* with a scan, stored inside the row's
  `meta`, never returned. The scan accepts any text of 1 to 20 characters, but the fake-GPS score only treats
  `gps`, `network` and `fused` as normal; any other text adds 2 to the score, and `unknown` adds 3 (`src/rules.rs`,
  `Scan::score`). A score of 5 or more is rejected (`403 GPS_BLOCKED`). **So send exactly `gps`, `network` or `fused`.**
- Shift names: the API returns only the **number** (`matched_shift.shift` and `schedule` as 1, 2 or 3) and the hours.
  The web names them "Shift 1", "Shift 2" and "Shift 3 (Malam)" (`Attendance` PHP, shift candidates). I found no
  "Pagi" or "Sore" in the web code, so the app's Pagi, Sore, Malam for 1, 2, 3 is **not confirmed** by the web. Showing
  "Shift 1", "Shift 2", "Shift 3 (Malam)" with the hours from the API would match the web.

### 2. Does an `auto_closed` check-out count as a missing check-out?

- In the **monthly view** (`GET /v1/attendance/monthly`, `src/recap.rs`): no. `last_out` is the latest `pulang` of the
  date, with no exclusion of auto-closed rows, same as the PHP `Rekap_bulanan`. An auto-closed day therefore has a
  `last_out` (stamped at the shift's end) and counts for overtime like any other.
- In **history** the row has `auto_closed: true`, so the app can mark it ("closed automatically").

So the app's current treatment (a missing check-out) differs from the web recap. This is a product choice, not a
server rule: the server counts it as present and out. Following the web means counting it as a check-out and marking it.

### 3. Is "late" 1 to 240 minutes? Can the server return it?

Yes to both. The server already returns it, so **the app should not calculate it.** `GET /v1/attendance/monthly` gives, per
day, `late` (bool) and `late_minutes`, and in `totals` `late_days`, `late_minutes`, `late_total`. Rule (`src/recap.rs`,
`late_seconds`, same as PHP): the first check-in is at least 1 minute and at most 4 hours (240 minutes) after the matched
shift start, rounded down to whole minutes. Not counted: weekends without a matching shift, and days with approved leave.
It is calculated from the **division** shifts only, not from an individual schedule. Verified. The per-day `schedule`
field stays individual-first.

There is no "late" in the scan answer or in history; for those the app has only `scanned_at`.

### 4. Fake GPS: what does the app do?

**Decided (owner, 2026-12-18): the app holds the scan on the phone and reports the detection; the server logs it and does
not blacklist.** Built in the Rust API as a new route:

`POST /v1/attendance/gps-report` (session auth: `Authorization: Bearer` and `X-Device-Id`; needs `ENABLE_WRITES=true`).
Body, no other field allowed: `{"lat": -6.2, "lng": 106.8, "accuracy": 8, "provider": "gps"}`.

- Answer 200 `{"status":"ok"}`. It writes one `fake_gps_logs` row (reason `mock_location`, score 0) for that employee and
  device. It does **not** touch `fake_gps_blacklist`, `attendance` or the QR nonce, so the employee is never locked.
- Limit: at most 10 reports per employee per hour; more answers `429 GPS_REPORT_LIMIT` and the row is not kept.
- Errors as elsewhere: `400 INVALID_INPUT` for a bad body, `401` without a session, `503 READ_ONLY` with writes off.
- The app must not send the scan itself. A scan with `is_mock: true` is still rejected with `403 GPS_BLOCKED` and
  blacklisted, as before; that rule is unchanged and shared with the web.
- Web compatibility: no web change. The web admin page reads the same `fake_gps_logs` table and shows the row.
  The web has no such route, so this is listed in README "Perbedaan dari PHP".
- Status: built, unit-tested, and recorded against a throwaway local database (examples are in the Postman "Contoh" collection and
  `PANDUAN.md`). **Not yet deployed to the test server**, so the app should treat the route as unavailable (`404`) until the Rust
  team deploys it.

### 5. Send `developerOptions`, `adbEnabled`, Android version, app version?

**Not accepted today.** The scan body, and the login body, use `deny_unknown_fields`, so any extra field is rejected
with `400 INVALID_REQUEST`. Allowed scan fields: `token`, `scan_id`, `lat`, `lng`, `accuracy`, `provider`, `is_mock`.
Do not send the extra fields. Adding them needs a contract change (a new optional field and a place to store it) and
is a **decision for the Rust team and the owner.**

### 6. Device binding

Verified (`README.md`, "Login dan perangkat"):

- One employee, one device (`user_devices`, shared with the web). Employees already bound on the web are already
  bound for the API. A first login binds a free account to a free device.
- A different phone gets `403 DEVICE_MISMATCH` with a stable `reason`: `bound_other_device` (account bound elsewhere),
  `device_used_by_other` (this phone belongs to another account), `invalid_device_id`, and on session routes
  `session_device_changed`. The app should branch on `reason` and show the message for unknown reasons.
- Reset after a new phone or factory reset: **SDM resets the binding in the web admin** (`admin/Device::reset`).
  The API has no reset route. The app's current text ("contact Tim EDP") should say SDM, as the server messages do.
- A factory reset changes the device ID the app generates, so the new phone is a new device. Do not reuse the old ID.

### 7. A valid QR to test with

The develop server has a **kiosk screen** (`GET /dev/kiosk?location_id=<id>`) that shows a live QR, behind
`ENABLE_DEV_KIOSK`, for LAN testers only. It is on for the Rust team's test server now. A QR lives 15 seconds, so scan it
right away. The location must be inside the radius of the test point; the Rust team has a script that moves the test
point (`set_uji_location.py`). The dummy accounts 900001 to 900003 exist for this. Ask the Rust team for the address, the
location id and an account; they are not in this public file. There is no QR generator for production, and the kiosk
refuses non-private IPs.

### 8. Production HTTPS

**Not answered, and not decided by the API.** The API binary listens on plain HTTP (default loopback). README says to use
HTTPS for real clients, so TLS is expected to come from a reverse proxy in front of it, with a certificate chain that
Android 5.0 trusts; check this on a real Android 5.0 device before rollout.
The production address is the owner's decision. See also decision 4 below.

### 9. May `api-contract.md` stay public?

**Yes** (owner, 2026-12-18). It may stay public as long as it holds no server address, key, PIN or employee data.

## C. Work items

1. **Payslip `SLIP_SCHEMA_PENDING`.** The Rust runtime on this machine reads the develop schemas
   (`db_absen_qr_develop` and `db_karyawan_qr_develop`) and has both slip settings filled in. The Rust team's own notes say
   develop now has `karyawan.slip_verified`, so a payslip request there should answer `403 SLIP_NOT_VERIFIED`, not
   `SLIP_SCHEMA_PENDING`. **I could not reach the server the mobile tester used, so I cannot say which database it
   was on.** To settle it, call `GET /ready` on that server and read `staff_schema`; if it lacks `slip_verified`, that
   server runs on another database or an older build. Not verified.
2. **`/v1/profile/sip` and SIMRS routes.** Confirmed unchanged. `POST /v1/profile/sip` always answers
   `503 SIMRS_UNAVAILABLE` after authentication, and only `GET /v1/simrs/access/me` is real (`src/simrs.rs`).
3. **Web login keypad length.** Verified now in `Web/client_web/index.html`: `const MAX = 6`, the keypad submits by itself at 6
   digits and refuses fewer than 6. So a 7 or 8 digit PIN can never be typed on the web login page; the web server's
   `login_pin` itself checks no length. The web's `reset_pin` still accepts 6 to 20, so a PIN set above 6 on the web
   would lock the user out; the Rust API refuses a PIN outside the web's `pin_policy` (6 by default). A question about aligning the web is written for the web team
   (`Web/.agents/private/references/2026-12-18_QUESTIONS_FROM_RUST_API.md`, question 4).

## Update from the web side (2026-12-18, later)

The web team answered the Rust team's questions (file `2026-12-18_ANSWERS_FROM_WEB_SIDE.md` in the Rust repository's private
references; it was read from the code only, nothing was run on a real server). What changes for the app:

- **PIN length: the Rust API now follows the web.** The owner (after asking the senior) wants 6 digits as the default but
  longer PINs not closed off, because the number of employees may grow, and the web as the single source (Rust mirrors
  the web). The web built, **locally and not deployed**, `pin_min_length` and `pin_max_length` (default 6 and 6) with a public
  read `GET api/auth/pin_policy`. The Rust API (built and unit-tested; run locally against the local web; **not deployed to
  develop**):
  - reads that web endpoint at start and **every minute**, so changing the number on the web changes Rust without touching
    it. If the web cannot be reached, or answers something invalid, it keeps the last good value; before the first answer it
    uses a fallback in its own `.env` (6 and 6). Until the web branch is deployed, the web answers 404 and the fallback is used.
  - `GET /v1/config`, **no login needed**, answers `{"pin_min_length":6,"pin_max_length":6}`, the value that
    `POST /v1/pin/change` really accepts (already cut to the width of the `mpin` column, 8 on develop). A change on the web shows
    here within about a minute.
  - `POST /v1/pin/change` message: "PIN harus 6 digit" when the two are equal, otherwise "PIN harus 6 sampai 8 digit" (example).
  - **For the app:** read `GET /v1/config` before the PIN form; **fall back to 6 and 6 if it is missing or fails**; when min differs from max
    show an **OK button instead of submitting by itself** (a longer PIN would otherwise be sent early and count as a failed
    login). Today both numbers are 6. Existing PINs stay valid; the web login accepts any length, but the web keypad cannot
    type more than 6 until the web branch is deployed, so do not raise the numbers until the owner says so (open items on the web
    side: the `mpin` column width on real databases and the count of existing PIN lengths).
- **Payslip link:** confirmed in the web code that the link is the only control (`403 Akses ditolak` otherwise), `exp` is
  enforced by the PHP server's clock, so the phone, the Rust server and the PHP server clocks must agree. The 60 seconds
  are short; fetch at once. Still needed from the owner: one phone test on mobile data against a signed link, and the
  certificate issuer (Android 5.0 may not trust a chain that needs a newer root). Nothing about the real host is known yet.
- **Fake-GPS report:** the web admin page shows a `gps-report` row (reason `mock_location`, score 0 shown as `0`, not
  highlighted; the owner chose to keep score 0). No web change is needed.
- **Rollout order (owner):** first make web, Rust API and app agree (contracts, PIN rule, payslip link), then test on the
  test server, then production. Production sign-in is not planned before the test server works.

## Decided

**PIN length (TODO A1), owner, 2026-12-18:** a new PIN is **exactly 6 digits**, to match the web rules and the 6-key
login keypads. Done in the Rust API: `POST /v1/pin/change` answers `400 VALIDATION_ERROR`, `field: "new_pin"`, message
"PIN harus 6 digit" for any other length. **Later the same day the owner made the limits follow the web's `pin_policy`** (default
6 and 6; see "Update from the web side"), so today's behaviour is the same, and a change on the web changes the API.
Consequences for the app:

- The app can fix the new-PIN form at 6 digits today, but should read `GET /v1/config` with a fallback of 6 (see above). The earlier
  answer about a cap of 8 or 20 (file `2026-12-18_answers-from-rust-api.md`, question 13) no longer applies.
- Login still checks no length, so a user who already has a 7 or 8 digit PIN can sign in through the API.
- Unit tests, clippy and fmt pass; run locally against a throwaway database. Not yet deployed to the test server.

**Payslip PDF (TODO A2), owner, 2026-12-18:** the **app fetches the signed link** from the PHP host (option 1). The Rust API
does not serve the PDF and no new route is added. What this means for the app:

- The link is valid for 60 seconds from the answer's `exp`. Fetch it right after the answer; do not store or retry it later.
  After it expires, ask again with the PIN (the 5-failures-per-15-minutes quota applies to the PIN, not to fetching).
- The PHP host must be reachable from phones over HTTPS with a chain that Android 5.0 trusts. Until the web team confirms
  that host and chain, the app must keep the Slip Gaji screen stopping after the PIN step. The PHP address is not in this
  public file; take it from the `url` in the answer and never hard-code it.
- This is the one place the app calls a host other than the Rust API. It follows the `url` the API signed, nothing else.
- Checked in the web code: the PHP download scripts (`client_web/api/download-slip*`) verify the signed link themselves
  (type, NIP, period, `exp`, HMAC) and need **no web session**. They answer `application/pdf` as an attachment. Still open for
  the web team (questions 1 and 2 in `Web/.agents/private/references/2026-12-18_QUESTIONS_FROM_RUST_API.md`): the host that
  phones will reach, HTTPS with a chain Android 5.0 trusts, and that nothing in front of the script blocks a phone.

## Decision list and state

Only decision 3 is still open (the owner chose to decide later). Do not build against a guess for it. B8 (production HTTPS address) also stays open, and the payslip host questions wait for the web team.

| # | Decision | Where the question comes from |
| --- | --- | --- |
| 1 | ~~PIN length limit~~ **Decided** (owner, 2026-12-18): see "Decided" above | TODO A1 |
| 2 | ~~Payslip PDF~~ **Decided** (owner, 2026-12-18): see "Decided" above | TODO A2 |
| 3 | Which server staff will test on, and from when (writes on, `_develop` database, HTTPS) | TODO A3: **owner chose to decide later** |
| 4 | ~~Production sign-in~~ **Decided** (owner, 2026-12-18): not yet, develop only. The write guard stays as it is | TODO A4 |
| 5 | ~~May `api-contract.md` stay public~~ **Decided** (owner, 2026-12-18): yes, keep it public (it holds no address or key) | TODO A5, mobile Q9 |
| 6 | ~~Fake GPS~~ **Decided** (owner, 2026-12-18): hold on the phone, report to `gps-report`; see B4 | this file, B4 |
| 7 | ~~Extra device fields~~ **Decided** (owner, 2026-12-18): no, not now. Do not send `developerOptions`, `adbEnabled` or versions; the API still rejects extra fields | this file, B5 |
| 8 | ~~Auto-closed check-out in the monthly view~~ **Already decided** (owner, 2026-12-15: the recap follows the web way): it counts as a check-out and history marks it `auto_closed`. The app should do the same | this file, B2 |
