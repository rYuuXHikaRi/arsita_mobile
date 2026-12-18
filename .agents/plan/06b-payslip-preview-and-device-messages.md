# Phase 6b: payslip preview and device-mismatch messages (proposal)

Status: **proposal, 2026-12-18. Nothing is built.** The owner answered the four decisions (see the end); the Rust endpoint is still to be written by the API team.
It was written after a real-phone test against a local simulation of the servers (fake employees only).

Goal: an employee opens **Slip Gaji**, picks a month, types the PIN and **sees the payslip in the app, looking like the
web's preview** (zoom, fullscreen, download). And a phone that is refused because of device binding is told the **true**
reason.

Before you start: phase 6 (period and PIN steps exist), `../Design/07-slip-gaji/`, `../reboot/02-audit/_web-behaviour/slip-gaji.md`,
`../docs/compatibility.md` (before adding any package).

---

## Part 1: DEVICE_MISMATCH tells the wrong story

### What was seen

Phone logged in as employee A, then logged out; employee B typed their PIN on the same phone.

- Server answered `403 DEVICE_MISMATCH`, `reason: "device_used_by_other"`, message "Perangkat ini sudah terikat ke akun lain".
- The app showed "Akun ini terikat pada perangkat lain. Silakan hubungi Admin." That says the **account** is bound elsewhere.
  The truth is the opposite: this **phone** belongs to another account.

### Cause

The server sends four reasons (`Rust_REST-API/source/src/auth.rs`, `mismatch(...)`), but the app throws the `reason` away:

- `lib/data/services/api/api_client.dart:284` builds `ApiException` from `code`, `message`, `retry_after_seconds`, `field` only.
- `lib/ui/core/strings/error_messages.dart:44` maps the **code** to one sentence. The app on purpose ignores server text
  (it owns all wording), so it needs the reason to choose.

| `reason` | When | Where it appears |
| --- | --- | --- |
| `bound_other_device` | The account is already bound to a different phone | login |
| `device_used_by_other` | This phone is already bound to a different account | login |
| `invalid_device_id` | The device ID has an illegal shape | login |
| `session_device_changed` | A session request came from another phone than the one that logged in | any signed-in request; the app signs out (`isSessionLost`) |

### Proposed text (Indonesian, "Admin" as in question 6 of `api-requirements.md`)

| `reason` | Text |
| --- | --- |
| `bound_other_device` | Akun ini sudah terikat ke perangkat lain. Hubungi Admin untuk melepas perangkat. |
| `device_used_by_other` | Perangkat ini sudah terikat ke akun pegawai lain. Hubungi Admin untuk melepas perangkat ini. |
| `invalid_device_id` | ID perangkat tidak dapat dipakai. Pasang ulang aplikasi, atau hubungi Admin bila masih terjadi. |
| `session_device_changed` | Perangkat tidak sesuai dengan sesi Anda. Silakan masuk kembali. |
| missing or unknown reason | the current sentence (older server, new reason added later) |

Never say **whose** account holds the phone. The title stays `Perangkat Tidak Cocok`; the "ID Perangkat" line stays
for the first three reasons (Admin needs it to release the phone).

### Changes

1. `ApiException` gets `final String? reason`; `api_client.dart` fills it from `jsonMap['reason']` when it is a `String`.
   Keep it out of `toString` only if you prefer; it is a fixed token, not user data.
2. `ErrorMessages`: add a `Map<String,String>` of the four reasons. `forException` uses it when
   `error.code == ApiErrorCode.deviceMismatch` and the reason is known, otherwise `byCode`. View models keep calling
   `forException` and stay free of text.
3. `login_viewmodel.dart:169` needs no new branch: it already calls `forException`. The sign-out logic stays by **code**, never by reason.
4. Session loss: `SessionRepository.sessionLostReason` is an `ApiException`, so it takes the same path. Check on a phone
   that the login screen shows the `session_device_changed` text after a forced sign-out.

### Tests

`error_messages_test` (each reason, unknown reason, null), `api_client_test` (reason parsed, absent is fine, still fires
`onSessionLost` once), `login_viewmodel_test` and `login_screen_test` (`device_used_by_other` text, device ID shown),
`remote_session_repository_test` (reason survives `loginWithPin`).

Accept: `tool/verify.sh` passes. Human: on a test server, log a second fake employee in on a bound phone and read the sentence.

---

## Part 2: payslip you can open

### What exists today

- Period step and PIN step are real calls to `POST /v1/payslip` (`remote_payslip_repository.dart`).
- The server returns `{type, period, exp, url}`: a signed link, valid 60 seconds, to a PDF that the **web** draws (dompdf).
- The app stops there on purpose (decision D5, `payslip_viewmodel.dart` `TODO(D5)`) and shows "Pratinjau Belum Tersedia".
- Owner decision 2026-12-18 (question 14) said the app fetches the signed link itself. **Changed the same day**: the owner chose
  that **the API passes the PDF through** (`POST /v1/payslip/pdf`, see "Chosen design" below). The app then never contacts the web.

### What the simulation showed

- With the web's signing key equal to the API's, the link returns `200 application/pdf`: one A4 page, about 63 KB, in well under a second.
- Without that key on the web, every link returns `403 "Akses ditolak"`. The API cannot know; it still issues a link.
  So "ticket OK" does not mean "payslip viewable". The app must handle a refused or empty fetch gracefully.
- The sample page is small text on the top half of A4. Zoom is not optional.
- A link built with the web's **LAN** address is unreachable from a phone. The server setting `SLIP_BASE_URL` must be the address phones can reach.

### Design

**Flow** (as the web, `_web-behaviour/slip-gaji.md`): period -> PIN -> fetch -> preview. After a successful PIN the sheet closes
and the preview opens.

**Preview, like the web** (`Design/07-slip-gaji/preview.md`), with the repo's UI rules applied where the web is too small:

| Part | Spec |
| --- | --- |
| Scrim | dimmed plain scrim (no blur, rules) |
| Header | brown gradient from the theme; "Slip Gaji"; "Periode <Bulan Tahun>"; fullscreen and close buttons, 48 dp |
| Zoom bar | hint "Cubit 2 jari atau gunakan + / - jika tulisan kurang terlihat"; `-`, percentage (tap resets to 100%), `+`; 80% to 300%, step 20%; pinch works too |
| Page area | grey from the theme, scrollable; each page white with radius 6; "Halaman N dari M" only when more than one page |
| Footer | "Download Slip Gaji" (primary) and "Tutup" (secondary) |
| Loading | spinner and "Memuat slip gaji..." |
| Not found / not a PDF | "Slip gaji tidak ditemukan" with a short reason line; only "Tutup" |
| Text and targets | nothing under 11 sp, targets at least 48 dp, light theme, no overflow at 320x568 and 360x640 with text scale 1.3 |

**Data layer**

- `PayslipRepository.fetchDocument(period, pin)` -> `Result<PayslipDocument>` (`bytes`, `period`). Remote and fake.
  The old `requestTicket` (signed link) stays in the interface only until the API change ships, then is removed.
- Remote call: `POST /v1/payslip/pdf` through the existing `ApiClient` (same base address, bearer token and device header as every
  other call). `ApiClient` must gain a way to return raw bytes (today it decodes JSON); check this first. Rules, all with tests:
  - one request carries period and PIN; 30 s timeout; body at most 5 MB (stop reading past it);
  - accept only `Content-Type: application/pdf` **and** bytes starting with `%PDF-`; a JSON error body keeps going through the
    normal `ApiException` mapping, anything else is "not a payslip" and is never rendered;
  - never log the body or the PIN.
- Errors reuse the existing payslip codes (wrong PIN, `PIN_LIMIT`, not eligible, schema pending). New: a code for "the web refused or
  was unreachable" (name chosen by the API owner, see the Rust request below); the app shows "Slip gaji tidak ditemukan" or "Layanan
  slip gaji belum tersedia. Coba lagi nanti." and never the server text.
- Unlike the web, **the PIN is not kept** for the Download button. The app keeps the fetched bytes for the preview and the
  download saves those same bytes. No second request, no PIN in memory.
- No signed link reaches the phone, so there is no link to leak, no host rule, and no public `SLIP_BASE_URL` is needed.

**Rendering the PDF** (needs `pdfx`, version proof below)

- Recommended: `pdfx` 2.11.1 (uses Android's own `PdfRenderer`, API 21 and up, no licence fee, no JitPack library; `PdfDocument.openData(bytes)`).
  Built from `R2-feasibility.md`; **not yet built or run here**.
- Alternatives and why not: `pdfrx` bundles PDFium (bigger APK, own viewer UI that does not look like the web);
  `flutter_pdfview` is a native view (cannot match the zoom bar or fullscreen look) and pulls a JitPack library;
  `syncfusion_flutter_pdfviewer` has a licence with registration conditions.
- Render each page to an image at most about 2048 px wide (old phones run out of memory with larger bitmaps), show it in an
  `InteractiveViewer` (min 0.8, max 3.0) driven by the zoom bar. At 300% the page is slightly soft; accept it. Test on a phone with 1 GB RAM.
- Proof before adding: build with `minSdk 21`, pass the 16 KB alignment check, run on an API 21 emulator and on one real phone,
  then record the version in `compatibility.md`. A plugin's declared minSdk can lie (`rules/android-compatibility.md`).

**Download** (no new package)

- `ACTION_CREATE_DOCUMENT` (Storage Access Framework, API 19 and up, no storage permission) through the existing
  `MethodChannel` in `MainActivity.kt`. File name `slip-gaji-YYYY-MM.pdf`; the user picks the folder. Success: "Slip gaji disimpan."
- Alternative: `share_plus` (needs the same package proof). SAF is recommended because it needs no permission and no package.

**Memory and privacy**

- Bytes live only in the view model, cleared on close and `dispose`. Nothing is written to disk except through the user's Save.
- No payslip in logs, crash reports, test fixtures or screenshots committed to the repo. Fake demo PDF only.
- Decided: block screenshots and the recent-apps thumbnail while the preview is open (`FLAG_SECURE` through the `MainActivity.kt`
  channel, set on open and cleared on close and `dispose`). The web does not. The Save button still works.

**Demo mode**: the fake repository returns a tiny bundled one-page PDF (a constant in code), so `main_development.dart` shows the same viewer.

### Chosen design: the API passes the PDF through (owner, 2026-12-18)

The API (not the phone) calls the web's signed link on the office LAN and returns the PDF bytes: `POST /v1/payslip/pdf`, same
body and same PIN and quota steps as `/v1/payslip`, answer `200 application/pdf`. The API stores nothing and keeps no cache. The web
still draws the PDF, so the extra work for the API is one small request and about 60 KB of copying. Pros: the app talks only to
the API (project rule), no NIP in any public URL or access log, the device check applies to the download, no public
`SLIP_BASE_URL`, no host check needed on the phone. Cons: new Rust code and tests (same pattern as `photo_store.rs`), reverses
decision 14, a larger response through the proxy (the Apache proxy for `/arsita-api/` must not cap it below 5 MB).

The request is written (Rust repo, `.agents/2026-12-18_REQUEST_PAYSLIP_PDF_PASSTHROUGH.md`) and the route is implemented and tested on the
Rust repo's branch `feat/payslip-pdf` (2026-12-19; not yet deployed). It contains: reuse `payslip::ticket` for the link; one GET with no redirects, 10 s timeout, 5 MB cap; answer only if
the body is `application/pdf` starting `%PDF-`; map web `403` and `404` and timeouts to fixed error codes (never echo the web's text);
`Cache-Control: no-store`; a log line without NIP or link; a unit test for each refusal; README and Postman entries.

### Server settings that must be right (tell the Rust and web owners)

1. The web's slip signing key equals the API's `SLIP_SECRET_KEY`. Otherwise the web answers `403` and the API cannot give a PDF.
2. `SLIP_BASE_URL` on the API is an address **the API machine** can reach (the LAN address is fine now). No phone ever uses it.
3. The employee has `slip_verified = 1`, a NIP and a supported type; the app already maps the refusals.
4. `GET /ready` shows `staff_schema.ready` (so `SLIP_SCHEMA_PENDING` does not appear).

### Tasks (after the owner answers)

- [ ] Part 1: `ApiException.reason`, `ErrorMessages` by reason, tests (small, can ship alone first)
- [ ] Rust (other team): `POST /v1/payslip/pdf` pass-through as described above (the app work below cannot be tested live before it exists; the fake repository covers it meanwhile)
- [ ] `ApiClient` raw-bytes response, `PayslipDocument`, `fetchDocument` and its rules and tests
- [ ] `FLAG_SECURE` toggle in the `MainActivity.kt` channel while the preview is open
- [ ] Package proof for `pdfx` (build API 21, 16 KB alignment, emulator and phone), update `compatibility.md`
- [ ] Preview widget (header, zoom bar, pages, footer, loading, not found), view model states
- [ ] Download through the system file picker (`MainActivity.kt` channel) and its test
- [ ] Demo repository with a bundled PDF
- [ ] Widget tests at 320x568 and 360x640 at text scale 1.3; zoom clamps; bytes cleared on close
- [ ] Update `Design/07-slip-gaji/preview.md` (the slip content is no longer fake), `api-contract.md`, `api-requirements.md` row and question 14, D5 in `reboot/00-README.md`

### Accept

`tool/verify.sh` passes. Human, on a test server with a fake employee: pick a month, type the PIN, see the page, zoom, go
fullscreen, save the file, open the saved file. Repeat once on mobile data (no office Wi-Fi). Then make the server
refuse (wrong key) and check the "not found" state appears, not a blank screen.

## Decisions needed (owner)

Answered by the owner on 2026-12-18:

1. **Who fetches the PDF?** The API passes it through (`POST /v1/payslip/pdf`); the app never contacts the web. Reverses decision 14.
2. **`pdfx` as the viewer:** yes, after the build proof above. If it fails on API 21, stop and bring the alternatives back.
3. **Host rule:** the owner chose "no host check" because the server setup was unknown. With decision 1 there is no link on the
   phone, so the question no longer applies.
4. **Block screenshots** of the payslip preview: yes (`FLAG_SECURE`).

Rust endpoint: written 2026-12-19 on the Rust repo's branch `feat/payslip-pdf`. Still open: merge and deploy it, and set the web and API slip keys equal on the servers. Error codes the app must map: `SLIP_UPSTREAM_REFUSED`, `SLIP_NOT_FOUND`, `SLIP_UPSTREAM_FAILED` (see `docs/api-requirements.md`, question 14).
