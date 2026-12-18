# From the Rust API team to the mobile app: current state (2026-12-18)

Start here. This is the one summary; the two longer files give the reasoning and code references:

- `2026-12-18_answers-from-rust-api.md`: answers to questions 10, 13, 14, 15. **Parts are superseded**, see the banner in it.
- `2026-12-18_answers-still-open.md`: answers to questions 1 to 9, the owner's decisions, and the web side's findings.

Checked against the Rust repository (commit `4dd4560` plus the changes of 2026-12-18 below) and the web repository. The Rust
changes were unit-tested and run locally against a throwaway database and the local web app. **Nothing is deployed to the test
server yet**, so a real server may still answer the old way until the Rust team deploys. This repository is public: no server
address, key or PIN is in these files; ask the Rust team or the owner for them.

## What the app must do

| Topic | The app does |
| --- | --- |
| Contract | `Rust_REST-API/source/README.md` is the contract. There is no newer one. Branch on the error `code`, never on `message`. `api-contract.md` may stay public (no address, key, PIN). |
| Writes switch | Login, logout, payslip, PIN change, profile save, photo, leave, scan and tracking all need the server's writes switch on. Read `GET /health` (no login): `{"status":"ok","writes_enabled":true|false}`. Off means `503 READ_ONLY`, so the app cannot sign in. Writes only work on a `*_develop` database; production sign-in is **not planned yet** (owner). |
| New-PIN length | Read `GET /v1/config` (no login) before the PIN form: `{"pin_min_length":6,"pin_max_length":6}`. **Fall back to 6 and 6 if missing or failing.** If min differs from max, show an OK button and do not submit by itself. Wrong length: `400 VALIDATION_ERROR`, `field:"new_pin"`, message "PIN harus 6 digit" (or "PIN harus 6 sampai 8 digit"). Do not hard-code 8 or 20. Login checks no length. The numbers come from the web's `pin_policy` (the web is the single source). |
| Payslip | `POST /v1/payslip` `{"pin","period":"YYYY-MM"}` returns `type`, `period`, `exp`, `url`. **The app fetches that `url` itself** (decided by the owner): a PDF from the PHP host, valid 60 seconds, no session needed. Fetch at once; never store or hard-code the host. Keep the screen stopping after the PIN step until the owner confirms the host is reachable from phones over HTTPS that Android 5.0 trusts. Refusals: `503 SLIP_SCHEMA_PENDING`, `400 NIP_MISSING`, `403 SLIP_NOT_VERIFIED`, `403 SLIP_TYPE_UNSUPPORTED`, `503 SLIP_UNAVAILABLE`. 5 wrong PINs per 15 minutes (shared with the web). |
| Fake GPS | The app **holds the scan on the phone** and reports: `POST /v1/attendance/gps-report` `{"lat","lng","accuracy","provider"}`, no other field. `200 {"status":"ok"}`. It only writes a log row and never blocks the employee. At most 10 per hour (`429 GPS_REPORT_LIMIT`). Do **not** send the scan with `is_mock:true`: that is `403 GPS_BLOCKED` and a blacklist until SDM clears it. |
| Scan | Body: `token`, `scan_id`, `lat`, `lng`, `accuracy`, `provider`, `is_mock`, nothing else. `provider` must be exactly `gps`, `network` or `fused` (other text raises the fake-GPS score). Do not send `developerOptions`, `adbEnabled` or versions (owner: no; extra fields give `400`). |
| Late | Do not calculate it. `GET /v1/attendance/monthly` returns `late`, `late_minutes` per day and `late_days`, `late_minutes`, `late_total` in `totals` (1 to 240 minutes after the division shift start; not on weekends without a shift or approved leave). Scan and history carry no "late". |
| Auto-closed | History rows have `auto_closed:true`. Monthly counts it as a normal check-out (the web way, owner 2026-12-15). Show it as a check-out, marked "closed automatically". |
| History `type` | `auto` for rows from QR scans. Old web rows may be `manual` or null. Do not fail on an unknown value. `provider` is not returned by history. |
| Shift names | The API gives only the number 1, 2, 3 and the hours. The web names them "Shift 1", "Shift 2", "Shift 3 (Malam)"; "Pagi, Sore, Malam" is **not** confirmed by the web. |
| Device | One employee, one phone. `403 DEVICE_MISMATCH` carries `reason`: `bound_other_device`, `device_used_by_other`, `invalid_device_id`, `session_device_changed`. Branch on `reason`. A reset after a new phone is done by **SDM in the web admin** (say SDM, not Tim EDP); the API has no reset route. A new phone has a new device ID. |
| SIP / SIMRS | Unchanged: `POST /v1/profile/sip` always `503 SIMRS_UNAVAILABLE`; only `GET /v1/simrs/access/me` is real. |
| Test QR | The develop server has a LAN kiosk screen with a live QR (15 s life), dummy accounts 900001 to 900003 and a movable test point. Ask the Rust team for the address, location id and an account. No QR generator for production. |

## Not on the test server until the Rust team deploys

`GET /v1/config`, `POST /v1/attendance/gps-report`, the 6-digit rule following the web, and the web's `pin_policy` (web branch
`feat/pin-length-config`, not merged). Until then: `/v1/config` and `/v1/attendance/gps-report` answer `404`; treat that as "use
the fallback" (6 and 6) and "report not available" (just hold the scan, say nothing to the server).

## Still open, and who owns it

| Item | Owner |
| --- | --- |
| Which server staff test on, and from when (writes on, `_develop` database, HTTPS) | Owner: **decide later** |
| Production HTTPS address with a chain Android 5.0 trusts (the API itself is plain HTTP; TLS comes from a proxy) | Owner |
| Payslip host reachable from phones, HTTPS, clock agreement with the PHP server; one phone test on mobile data | Owner and web team |
| Why the tester saw `SLIP_SCHEMA_PENDING` (develop should answer `403 SLIP_NOT_VERIFIED`): call `GET /ready` on that server and read `staff_schema` | Mobile tester, with the Rust team |
| Raising the PIN length above 6 (needs the `mpin` column width on real databases, a count of existing PIN lengths, and the web keypad, which is 6-only today) | Owner and web team |
| Full list of `type` values in the shared database | Rust team |

## For the mobile team's own files

These were not edited by the Rust side. When you update them, the items to carry over are: `api-requirements.md` questions 1 to 15
(answered above; question 3 and 4 and 5 and 9 in particular), and in `api-contract.md` the two new routes (`GET /v1/config`,
`POST /v1/attendance/gps-report`), the payslip fetch rule, and the `reason` values of `DEVICE_MISMATCH`.
