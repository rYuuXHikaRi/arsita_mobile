# Answers from the Rust API side to the mobile app's open questions

Written 2026-12-18, in reply to `2026-12-18_QUESTIONS_FROM_MOBILE_APP.md` (questions 10, 13, 14, 15 of `api-requirements.md`).
Checked against the Rust repository at commit `4dd4560` (`README.md`, `AGENTS.md`, `src/main.rs`, `src/auth.rs`,
and the other `src/*.rs` files named below).

> **Partly superseded (later on 2026-12-18). Read `README.md` in this folder first.** Still correct: question 10 (the README is the
> contract) and question 15 (writes switch; `GET /health` shows `writes_enabled`). **Out of date:** question 13 (the PIN limit is not
> 8 or 20: the new PIN length follows the web's `pin_policy`, default 6, read at `GET /v1/config`) and question 14 (decided: the app
> fetches the signed link itself).

This repository is public: no server address, key or PIN is in this file. Ask the Rust team for the address.

Each answer separates **what the code does today** (checked) from **what is still a decision** (not made yet).
Nothing marked "decision" below should be built against until the Rust team confirms it.

## 10. Is there a contract newer than `README.md`?

**No. `source/README.md` is the contract.** `AGENTS.md` of the Rust repository says so: README (Indonesian) is
authoritative for routes, request and response shapes and error codes. Treat it as final.

Two companions follow it, and neither overrides it:

- `postman/ARSITA-API.postman_collection.json`: runnable requests; the README descriptions come from it.
- `postman/ARSITA-API-Contoh.postman_collection.json` (saved responses on dummy data) and `postman/PANDUAN.md`:
  generated from the collection by a script. Use them for real response shapes. They are not a second contract.

There is no OpenAPI file. Notes inside the Rust repository's `.agents/` folder are plans and reports for the
maintainers, not contracts.

Rules the app can rely on: old route names stay as aliases (they are never removed), and a route or error-code change
is made in the README and the Postman collection together. Clients should branch on the error `code`, never on `message`.

## 13. How does the app learn the PIN length limit?

**Today there is no field for it.** The server does not expose the limit anywhere before a wrong attempt.
`GET /health` returns only `{"status":"ok","writes_enabled":<bool>}`. `GET /ready` adds `staff_schema`.

What the limit really is (`src/auth.rs`, `check_new_pin`, `change_pin`):

- `new_pin`: digits only, minimum **6**, maximum **20**, capped by the width of the `karyawan.mpin` column when that
  is smaller. On develop the column is `varchar(8)`, so the cap there is **8**. On a database where `mpin` is
  `varchar(20)` (the local Docker one) the cap is 20. So the maximum is a property of the database, not a constant:
  **the app must not hard-code 8**.
- The cap comes from the database, so a production database may differ from develop. Do not assume.
- A shape error is `400 VALIDATION_ERROR` with `field: "new_pin"`, and it does not use up the PIN-change quota
  (3 tries per employee per 24 h, shared with the web).

Your related risk: **login does not enforce a length.** `POST /v1/login` accepts any non-empty PIN up to 72 bytes
and looks it up by hash. A 7 or 8 digit PIN set through `POST /v1/pin/change` therefore logs in through the API. What
stops such a user is only the 6-key keypad of the web login page and of the app, which is a client limit.
I have not checked the web's keypad code; confirm it with the web team.

So the right fix is on the client side of that risk: the app's login keypad must allow the same length as the change
form (up to the server cap), not stop at 6.

**Decision (not made, not built):** expose the limit, for example `{"pin_min_length":6,"pin_max_length":8}` in
`GET /v1/me` or a small `GET /v1/config`. It is a small change (the value is already computed from the schema in
`pin_columns`), but it adds a field to the public contract, so it needs the Rust team's approval first. Until it
exists, use the fallback you already named: let the form take up to 8 digits and show the server message on
`VALIDATION_ERROR`, or read it from the error. Do not rely on the message text (`message` is not a stable field).

## 14. Payslip: fetch the link, or will the API serve the PDF?

**Today only option 1 exists, and option 2 is not built.** `POST /v1/payslip` (alias `/v1/payslip/ticket`):

- Body `{"pin": "...", "period": "YYYY-MM"}`. Identity comes from the session.
- After the PIN is verified (5 failures per 15 minutes per employee, a quota **shared with the web**), the answer holds
  `type`, `period`, `exp` and a signed `url`.
- The signature is HMAC-SHA256 over `type|nip|period|exp`, valid **60 seconds**, made with the same `SLIP_SECRET_KEY` as
  the PHP web (`Payroll::slip_ticket`).
- The `url` points at the PHP host (`SLIP_BASE_URL` + `client_web/api/download-slip*/index.php`). The PDF is made by PHP
  from the payroll tables. **The Rust API never renders or serves the PDF** (`AGENTS.md`: "never renders PDFs").
  The PHP download normally runs under an admin web session, which is why Rust cannot just copy it.

Refusals the app may see, in the order the server checks them: `503 SLIP_SCHEMA_PENDING` (column
`karyawan.slip_verified` missing), `400 NIP_MISSING`, `403 SLIP_NOT_VERIFIED` (an admin has not verified the slip),
`403 SLIP_TYPE_UNSUPPORTED`, `503 SLIP_UNAVAILABLE` (signing key or base URL not configured).

Note on your `SLIP_SCHEMA_PENDING`: the Rust team's own notes say the develop database **now has `slip_verified`**, and
that their test scripts now expect `403 SLIP_NOT_VERIFIED` instead. If your server still answers
`SLIP_SCHEMA_PENDING`, that server's staff database lacks the column (web migration 004), or you tested an older
database. Ask which database the demo server uses.

**Decision (not made):** which of the two options is chosen. What each means:

1. *App fetches the link.* Works with today's code. The PHP host must be reachable from the phones, over HTTPS with a
   chain Android 5.0 trusts, and the app must call a host other than the Rust API (against your rule). The link lives
   only 60 s, so the app must fetch right after the answer.
2. *Rust serves the bytes* (for example `GET /v1/payslip/file` or a proxy of the link). Not built. It would keep the
   app talking only to the Rust API, but Rust would have to fetch from the PHP host on the server side, so the PHP host
   only needs to be reachable from the Rust server, not from phones. It is new contract surface and needs the owner's
   and the web team's approval.

Until one is chosen, your current behaviour (stop after the PIN step, show an honest message, call no PHP host) is
correct. Do not add a route or call the PHP host on your own.

## 15. Will `ENABLE_WRITES` be on for the demo server?

**Your reading of the code is right.** `require_writes()` (`src/main.rs`) answers `503 READ_ONLY` for each of these, and
with the switch off the app cannot sign in:

| Route | Source |
| --- | --- |
| `POST /v1/login`, `POST /v1/logout` (and `DELETE /v1/session`) | `src/auth.rs` |
| `POST /v1/payslip` | `src/auth.rs` |
| `POST /v1/pin/change` | `src/auth.rs` |
| `PATCH /v1/me` (profile) | `src/profile.rs` |
| `POST` and `DELETE /v1/profile/photo` | `src/photo.rs` |
| `POST /v1/leave`, `POST /v1/leave/{id}/cancel` | `src/leave.rs` |
| `POST /v1/attendance/scan` | `src/scan.rs` |
| `POST /v1/tracking`, `POST /v1/tracking/batch` | `src/tracking.rs` |

Reads (`GET`) work with the switch off. Login needs writes because it records throttling rows and sessions.

How to see it before you try to sign in: `GET /health` needs no login and returns `{"status":"ok","writes_enabled":true|false}`.
The app can read `writes_enabled` and show the plain message at once.

Rules that decide the answer for any server:

- Writes are accepted only against a database named with the suffix `_develop` on the one allowed host
  (`WRITE_ALLOW_HOST`). The server refuses to start in write mode otherwise, and re-checks `SELECT DATABASE()` on each
  connection. **Production databases are read-only by design**, so a real production server will never allow
  login through this API until that rule is changed deliberately. This is a safety rule, not a setting to flip.
- So a demo that signs in must run against a develop database (or the local throwaway database), with
  `ENABLE_WRITES=true`.

State of the Rust team's own test server when this was written: writes are **on** and the connected databases are the
develop ones, with the dev QR kiosk on as well. The address is not in this file; ask the Rust team.

**Not answered here:** whether the demo server is the same one the staff will test against, and when it is reachable.
That is an operations decision of the owner. Ask before planning a demo date.

## What the app may do now

- Treat `README.md` as final (question 10).
- Read `GET /health` `writes_enabled` before login (question 15).
- Let the PIN fields accept up to the server cap, not 6 and not a fixed 8, and branch on `code` (question 13).
- Keep the Slip Gaji screen stopping after the PIN step (question 14).

## What needs a decision from the Rust team or owner

| Item | Needed from |
| --- | --- |
| A field for the PIN limit (`/v1/me` or `/v1/config`) | Rust team |
| Payslip: option 1 or option 2 | Owner and web team |
| Demo server: same as the staff test server? When? | Owner |
| Web login keypad length (6 vs the server cap) | Web team |
| Questions 1 to 9 of `api-requirements.md` | Not answered in this file |
