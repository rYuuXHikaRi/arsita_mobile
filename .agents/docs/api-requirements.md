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
| Slip gaji | `POST /v1/payslip` returns a signed 60 s link to a PDF made by PHP (so the preview needs a fetch-by-URL path, question 14); on develop it answers `503 SLIP_SCHEMA_PENDING` | Period step, PIN step, then the answer. While `SLIP_SCHEMA_PENDING`, an honest message; demo mode: a drawn placeholder page |
| National holidays | no holiday endpoint | Bundled list copied from the web (2025–2027), no third-party calls. Nothing is shown for years it does not cover |

## Questions

1. What are the values of history `type`, and of `provider`? Which shift name is each `shift` number?
2. Should an `auto_closed` check-out count as a missing check-out?
3. Is "late" 1–240 minutes after shift start (the web rule)? Can the server return it, so the app does
   not calculate it?
4. When the app detects a fake GPS it does not submit. Should it send `is_mock: true` anyway so the
   server records it, or is there an endpoint for reports?
5. Can the app send `developerOptions`, `adbEnabled`, Android version and app version for review?
6. Employees already using the web: are they device-bound already? How does SDM reset a binding after a
   new phone or a factory reset?
7. How do we get a valid QR to test with (QR screen or generator for the test database)?
8. Production: HTTPS URL, with a certificate chain that Android 5.0 trusts. The test server is plain HTTP.
9. May `api-contract.md` be published in a public repository?
10. ~~Is there a contract file newer than `README.md`?~~ **Answered 2026-12-18**: no, `Rust_REST-API/source/README.md` is the contract and final.
    The Postman collections follow it. There is no OpenAPI file. Old route names stay as aliases.
11. ~~Success answers of photo and PIN change~~ **Answered**: see `api-contract.md` (`src/photo.rs` `upload`, `delete`;
    `src/auth.rs` `change_pin`).
12. ~~Shape of `options`~~ **Answered**: `[{id, name}]` for divisions and employee types, a list of strings for statuses
    (`src/profile.rs` `options`). `employee_types` is empty while the server table is missing.
13. ~~PIN length cap~~ **Answered 2026-12-18**: there is no field for it. `new_pin` is digits only, at least 6, at most 20, capped by the width of the
    `karyawan.mpin` column (8 on develop, so the cap depends on the database: never hard-code 8). Login accepts any PIN up to 72 bytes.
    **Still open (Rust team):** a field such as `pin_max_length` in `GET /v1/me` or a `GET /v1/config`. The app caps the new PIN at 6 digits meanwhile.
14. The payslip answer is a signed link (valid 60 seconds) to a PDF made by the PHP system. **Answered 2026-12-18, decision still open:** today
    only "fetch the link" exists, and the Rust API never serves the PDF. Choosing between fetching the link and a Rust route that serves the bytes
    is for the owner and the web team. Until then the app stops after the PIN step and calls no PHP host. The develop database now has
    `slip_verified`, so a develop server should answer `403 SLIP_NOT_VERIFIED` rather than `SLIP_SCHEMA_PENDING`.
15. ~~Will `ENABLE_WRITES` be on for the demo server?~~ **Answered 2026-12-18**: the Rust team's own test server has writes on and runs on develop databases.
    Login, logout, payslip, PIN change, profile, photo, leave, scan and tracking all need writes, so with the switch off the app cannot sign in.
    `GET /health` returns `writes_enabled` before login; the app reads it on the login screen. Writes are only accepted on a database named `*_develop`.
    **Still open (owner):** is the demo server the one the staff will test against, and when is it reachable.
