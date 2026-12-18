# Gaps and questions for the Rust team

The API now exists (`api-contract.md`). This is what the design needs and the API does not yet give.
Until an item is answered, the app uses the "Meanwhile" behaviour. **Do not invent endpoints.**

## Missing features

Revised 2026-12-17 after reading the Rust team's README (see `api-contract.md`). Most of what was missing now exists.
"Meanwhile" is what the app does until the server can answer. In demo mode (`AppConfig.useFakeRepositories`) a fake
repository stands in, and a random success or failure is used **only** for the rows marked "random".

| Design feature | State on the server | App behaviour |
| --- | --- | --- |
| Profile photo | `GET/POST/DELETE /v1/profile/photo` exist (JPEG, 200 KB). Photos do not cross between the web and the API | Real calls. The crop step makes a JPEG under 200 KB on the phone. Header and avatar show the default icon when `PHOTO_NOT_FOUND` |
| Edit profile | `PATCH /v1/me` exists; needs `ENABLE_WRITES=true`; `options` come with `GET /v1/me`, but `employee_types` is empty while the server table is missing | Real call. A refused write (`READ_ONLY`) shows an honest message, form kept; an empty Tipe Pegawai list shows the dropdown with no choices and a hint |
| SIP | `POST /v1/profile/sip` always answers `503 SIMRS_UNAVAILABLE` | SIP section like the web; the SIMRS save shows the server's answer; demo mode: random |
| Reset PIN | `POST /v1/pin/change` exists (`old_pin`, `new_pin`; 3 tries per 24 h) | Real call, web messages for the checks the app can do |
| Akses SIMRS | only `GET /v1/simrs/access/me`; scan, inspect, history and Login Dokter are **not built** | Eligibility is real; every other step shows the server's answer; demo mode: random |
| Slip gaji | `POST /v1/payslip/pdf` returns the PDF itself (written on the Rust branch `feat/payslip-pdf`, not deployed; question 14); `POST /v1/payslip` returns a signed 60 s link the app no longer uses; on develop the old route answered `503 SLIP_SCHEMA_PENDING` | Period step, PIN step, then the preview like the web (zoom, fullscreen, Download through the file picker; done 2026-12-19, tested on one phone against a fake PDF). While `SLIP_SCHEMA_PENDING`, an honest message; demo mode: a bundled fake PDF |
| National holidays | no holiday endpoint | Bundled list copied from the web (2025–2027), no third-party calls. Nothing is shown for years it does not cover |

## Questions

1. ~~History `type`, `provider`, shift names~~ **Answered 2026-12-18**: `type` is `auto` for QR rows, old web rows may be `manual` or null (do not fail on an unknown value); `provider` is never returned, send `gps`, `network` or `fused`; the web names shifts "Shift 1", "Shift 2", "Shift 3 (Malam)". The app now shows those.
2. ~~Should an `auto_closed` check-out count as a missing check-out?~~ **Answered**: no, it counts as a check-out (the web way). The app counts it and marks it "closed automatically".
3. ~~Is "late" 1–240 minutes? Can the server return it?~~ **Answered**: yes to both, in `GET /v1/attendance/monthly`. Riwayat takes lateness from it and falls back to its own rule if the call fails.
4. ~~Fake GPS: submit with `is_mock: true`, or a report endpoint?~~ **Answered**: do not submit (that blacklists the employee). Send `POST /v1/attendance/gps-report`. Built in the app; the route is not on the test server until the Rust team deploys.
5. ~~Extra device fields~~ **Answered**: no, not now. The API refuses extra fields.
6. ~~Device binding~~ **Answered**: web employees are already bound. SDM resets in the web admin. The app says "hubungi Admin".
7. ~~A valid QR to test with~~ **Answered**: the develop server has a LAN kiosk screen with a live QR and dummy accounts. Ask the Rust team for the address, location and account. Real QR scanning in the app is still simulated.
8. Production: HTTPS URL, with a certificate chain that Android 5.0 trusts. The test server is plain HTTP. **Still open (owner):** the API itself is plain HTTP, TLS comes from a proxy.
9. ~~May `api-contract.md` be published in a public repository?~~ **Answered**: yes, while it holds no address, key, PIN or employee data.
10. ~~Is there a contract file newer than `README.md`?~~ **Answered 2026-12-18**: no, `Rust_REST-API/source/README.md` is the contract and final.
    The Postman collections follow it. There is no OpenAPI file. Old route names stay as aliases.
11. ~~Success answers of photo and PIN change~~ **Answered**: see `api-contract.md` (`src/photo.rs` `upload`, `delete`;
    `src/auth.rs` `change_pin`).
12. ~~Shape of `options`~~ **Answered**: `[{id, name}]` for divisions and employee types, a list of strings for statuses
    (`src/profile.rs` `options`). `employee_types` is empty while the server table is missing.
13. ~~PIN length cap~~ **Answered, then superseded 2026-12-18**: the new-PIN length follows the web's `pin_policy`, 6 to 6 by default, read at
    `GET /v1/config` (no login). The app reads it and falls back to 6 and 6. Do not hard-code 8 or 20. Raising it above 6 is for the owner and the web team.
14. ~~The payslip answer is a signed link~~ **Decided 2026-12-18 (owner), then changed the same day:** the API passes the PDF through (`POST /v1/payslip/pdf`), so the app never contacts the web.
    **Mobile side done 2026-12-19:** the app calls the new route, checks the answer (type, `%PDF-`, 5 MiB, 30 s), shows the preview and saves through the file picker. **Still open:** deploy the Rust route, set the web and API slip keys equal, and one phone test on mobile data against a real slip. The app maps the three new error codes (`docs/api-contract.md`).
    A develop server should answer `403 SLIP_NOT_VERIFIED`, not `SLIP_SCHEMA_PENDING`: call `GET /ready` on the tester's server and read `staff_schema`.
    **Proposal 2026-12-18:** `plan/06b-payslip-preview-and-device-messages.md` (viewer like the web, safeguards for the fetch, four server settings to check). Found on a local run: a signed link is `403` when the web's slip key differs from the API's, and a link built with a LAN address is unreachable from a phone. **Owner changed decision 14 on 2026-12-18:** the API should pass the PDF through (`POST /v1/payslip/pdf`), so the app never contacts the web and `SLIP_BASE_URL` needs no public address. **Rust side, 2026-12-19:** the request is written and the route is implemented and tested on the Rust repo's branch `feat/payslip-pdf` (not yet on a server). Success is `200` with `Content-Type: application/pdf` and `Cache-Control: no-store` (not JSON). Errors: `502 SLIP_UPSTREAM_REFUSED` (web and API keys differ), `404 SLIP_NOT_FOUND`, `502 SLIP_UPSTREAM_FAILED` (retry allowed); PIN, quota and eligibility errors are the same as `/v1/payslip`. A failure after a correct PIN does not use up another PIN attempt.
15. ~~Will `ENABLE_WRITES` be on for the demo server?~~ **Answered 2026-12-18**: the Rust team's own test server has writes on and runs on develop databases.
    Login, logout, payslip, PIN change, profile, photo, leave, scan and tracking all need writes, so with the switch off the app cannot sign in.
    `GET /health` returns `writes_enabled` before login; the app reads it on the login screen. Writes are only accepted on a database named `*_develop`.
    **Still open (owner):** is the demo server the one the staff will test against, and when is it reachable.
