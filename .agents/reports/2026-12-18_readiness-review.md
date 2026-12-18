# Readiness review, 2026-12-18

This repository is public: no server address, key, PIN or employee data in this file. Overview of all three parts is outside this repository.

## State

- `tool/flutterw analyze`: no issues. `tool/flutterw test`: 590 passed.
- The release entry point (`lib/main.dart`) uses `providersRemote`: real API repositories, real camera scanning (`LiveQrCaptureService`), real payslip and SIMRS repositories.
  The demo entry point is `lib/main_development.dart`.
- Not done in this review: running on a device, building a release APK.

## What blocks the dev server

1. **HTTPS.** `AppConfig.baseUri` returns nothing for `http://` when `kReleaseMode` is true, and the main manifest has no cleartext rule or `network_security_config`.
   Debug and profile builds allow `http://` (their manifests set `usesCleartextTraffic`). So today:
   - a **debug** build works against the plain-HTTP API;
   - a **release** build cannot reach the server until the API is reachable over HTTPS (owner decision, `api-requirements.md` question 8).
   Whatever is chosen, the certificate chain must be trusted by Android 5.0 to 7.x (older phones lack newer roots). Test on a real old phone.
2. **Server features not deployed yet.** `GET /v1/config` (PIN length) and `POST /v1/attendance/gps-report` answer `404` on the test server until the Rust team deploys.
   The app already falls back (6 and 6; the report is best-effort), so this is a test-the-fallback item, not a crash.
3. **Payslip.** The screen stops after the PIN step until the owner confirms the PHP host is reachable from phones over HTTPS that Android 5.0 trusts
   (`api-contract.md`, "Payslip rules"). One phone test on mobile data is still needed.
4. **Release signing** uses the debug key (`android/app/build.gradle.kts`, `signingConfig = signingConfigs.getByName("debug")`). Plan phase 7. Needed before an APK goes to staff.

## To do in this folder

1. **Environment files.** `env/` ignores `*.json` except `*.example.json`, so the pattern is right; only `dev.example.json` exists. Add examples (empty or placeholder values only) and
   pass one with `--dart-define-from-file`:
   - `env/local-sim.example.json`: `API_BASE_URL` `http://127.0.0.1:3000` (use `adb reverse tcp:3000 tcp:3000`), `DEVICE_ID` for a fake account;
   - `env/dev-server.example.json`: the development server address (kept in a private copy, not committed);
   - `env/prod.example.json`: HTTPS only, no `DEVICE_ID`.
   Switching environment is then only a different file: `tool/flutterw run --dart-define-from-file=env/<name>.json`. `DEVICE_ID` is honoured only in non-release builds.
2. **Fix `CLAUDE.md`.** It says `providersRemote` is a stub, `lib/main.dart` forwards to `main_development.dart`, and QR scanning is simulated. All three are out of date.
   Also check `.agents/plan/README.md` and the phase list against `.agents/reboot/06-reports/STATUS.md` (all four seats are `done`).
3. **Untracked** `.agents/reboot/seats/`: commit it or ignore it.
4. **Decide the cleartext story** once the transport is chosen. If HTTPS with a public CA: nothing to change. If a private CA: add `network_security_config` (user-installed CAs are not trusted by apps on Android 7+ otherwise).
5. **Release build and checks** when HTTPS exists: `tool/verify.sh` (format, analyze, test, release APK, API 21 check). On NTFS it builds in `~/.cache/arsita-build`; the APK is there.
6. **Device test against the dev server** with the debug build (dummy accounts from the Rust team's test notes; do not copy them here): login, scan the kiosk QR, history, leave
   (submit and cancel), PIN change, photo, payslip up to the PIN step, fake-location report (after the Rust deploy).
7. Root of the project folder has an old `ARSITA-Mobile_2026-12-14.zip`, a `Mobile/` copy and an old Postman collection. They are not used; keep or delete as you prefer.

## Done when

- `tool/flutterw run --dart-define-from-file=env/dev-server.json` signs in and scans against the development server on a real phone.
- A release APK, signed with a real key, does the same over HTTPS.

## Update (2026-12-18, later)

Done: `env/local-sim.example.json`, `env/dev-server.example.json`, `env/prod.example.json`, `env/README.md`, and `CLAUDE.md` now describes the real providers and live QR scanning. Still open: release signing key, and the untracked `.agents/reboot/seats/` (decide whether to commit it).
