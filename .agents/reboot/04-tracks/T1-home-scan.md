# T1: Home (Beranda) and scan

Branch `track/t1-home-scan` from `kit-v1`. Worktree `~/arsita-wt/t1`.

## Goal

The home screen and the camera scan flow look and behave like the web's Beranda, with the location
integrity gate and the QR submit rules unchanged.

## Sources (read in this order; cite line ranges in the report)

- `02-audit/_web-behaviour/` for home and scan (written by R3), `.agents/Design/02-beranda/*.md`
- `../Web/client_web/scan.html`: HTML 8156–8283 (camera wrap, status, tiles, button); JS: quotes and greeting
  12850–14060, status and button UI 14117–14444, fullscreen scanner 14769–15050, scanner states 15052–15233,
  feedback card 16021 onward; `js/scan.js`
- Existing rules to keep: `.agents/plan/04-attendance.md` (scan rules), `.agents/plan/01b`, `01c`
- API: `api-contract.md` sections Scan, `schedule/today`, history

## Owns / must not touch

Owns: section T1 in `05-registry/ownership.md`. Does not touch the shell header and bottom nav (T5), the kit,
`router.dart`, `dependencies.dart`.

## Kit parts to use

`InfoTile` (Jam Masuk / Jam Pulang), `ArsitaCard`, `ArsitaButton`, `ArsitaToast`, `AsyncStateBody`,
`ArsitaDialog`, `StatusBadge` if a status chip appears, all tokens and strings from `lib/ui/core`.

## Tasks

- [x] T1.1 Fill `02-audit/home.md` and `02-audit/scan.md` (parity and placeholder tables). **Stop and show the
      human the gap list size before coding** if there are more than 40 gap rows.
- [x] T1.2 Home layout parity: order and spacing of status card, scan button, tiles box, night-shift line,
      quote card, notice banner, as measured in the audit. Fix gaps row by row.
- [x] T1.3 Button states exactly as the table in `04-attendance.md` (Mulai Scan, Scan Lagi, Scan Lagi (N dtk),
      Presensi Lengkap) and the web colours (`scanStartGreen`, `scanStopRed`, `disabledGrey` already in tokens).
- [x] T1.4 Status text and daily quote: compare `daily_quotes.dart` with the web logic at 12850–14060
      (greeting by time, shift info by check-in time, late state). Quote lists live in a data file, not in
      widgets. Shift names (Pagi, Sore, Malam) are an observed mapping in `api-contract.md`: keep them in one
      config map and note "confirm with Rust team" in the report. No invented shift names.
- [x] T1.5 Camera screen parity: top card, frame corners and laser, "Kembali", feedback card timing
      (sending, success 1.15 s, failure 1.7 s), reduced-motion respect. Keep `SimulatedQrCaptureService` only
      for demo mode.
- [x] T1.6 Feedback sound per D3 (confirmed): no audio package. Success and error must sound different.
      `SystemSoundType.alert` is ignored on Android, so add a small native tone player in `MainActivity.kt`
      (Android `ToneGenerator`, a different tone for success and error) behind the existing `MethodChannel`, with a
      Dart service in `lib/data/services/` and a fake for tests. Add different haptic patterns too. Check the
      `ToneGenerator` tone constants against the Android API 21 documentation before using them (cite it in the
      report). Respect the silent and vibrate ringer modes. If it cannot be made audibly different on a real
      phone, report it and ask the human.
- [x] T1.7 Migrate `lib/ui/home`, `scan`, `location_*` to tokens and strings. Drive their violation
      counts to zero. The guard lets counts fall without editing `tool/token_baseline.txt` (F0's file); report
      the final `tool/check_tokens.sh` output for your folders, and the integrator regenerates the baseline.
- [x] T1.8 Small-screen widget tests (320x568 and 360x640 at text scale 1.3) for home and scan.
- [x] T1.9 Write `06-reports/T1-report.md`.

## Must keep working (regression list)

Gate behaviour and the `CheckLocationUseCase.evaluate` policy; monotonic fix age; single resend inside 15 s
with the same `scan_id`; cancel never submits; fake GPS during warm-up never submits; resume check without
permission dialog. All existing tests in `test/domain`, `test/ui/scan`, `test/ui/home`,
`test/ui/location_*` pass unchanged unless the change is a documented parity fix.

## Out of scope

Real sound assets, background location tracking, Akses SIMRS scanner (`scan_simrs.html`).

## Accept

`tool/flutterw analyze` and `tool/flutterw test` green in your worktree; audit rows ticked; report with
evidence list. Human: `tool/verify.sh`, then a phone comparison with the web (G3).
