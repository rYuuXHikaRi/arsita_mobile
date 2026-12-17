# T5: Login and shell (header, bottom navigation)

Branch `track/t5-login-shell` from `kit-v1`. Worktree `~/arsita-wt/t5`. Merges first among the tracks.

## Goal

The frame every screen sits in, and the first screen users see, match the web: login (`index.html`), the
header (profile icon, name, date and clock, WIB badge) and the five-item bottom navigation.

## Sources

- `02-audit/_web-behaviour/` for login, shell; `.agents/Design/01-login/*`, `02-beranda/app-shell.md`
- `../Web/client_web/index.html` (7,952 bytes, inline script and styles), `css/style.css`
- `scan.html`: header 8135–8154 (icon, `headerUser`, `headerTime`, WIB badge), bottom nav 8815–8841
  (Riwayat calendar-days, Jadwal calendar-check, Akun circle-user, Pengajuan file-pen, Slip Gaji
  file-invoice-dollar), clock JS `updateHeaderTime` 10732, `rapikanHeaderUser` 14529
- `.agents/plan/03-design-shell.md`, `03b-sign-in.md`; API: login, session, `GET /v1/me`, error table

## Owns / must not touch

Owns: section T5 in `05-registry/ownership.md`. Does not edit the kit, `router.dart` or `dependencies.dart`.
The redirect logic in `router.dart` is already correct and is tested in `test/routing`.

## Kit parts to use

`PinKeypad`, `PinDots`, `ArsitaButton`, `ArsitaToast`, `ArsitaDialog`, `LoadingView`, `ErrorView`, tokens and
strings. The shell's header and nav stay in `lib/ui/shell/`; if a part is useful to another screen, file a
change request.

## Tasks

- [x] T5.1 Fill `02-audit/login.md` and `shell.md`.
- [x] T5.2 Login parity: badge, title and subtitle, 6 PIN dots, keypad (real buttons with semantics, 48 dp
      targets), error card text per code (`INVALID_PIN`, `PIN_LIMIT` countdown, `DEVICE_MISMATCH`), loading
      state. No platform-gate screen (`ui-design.md`).
- [x] T5.3 Header parity: size, gradient, avatar circle (icon only: no photo API), name from the profile,
      date and time in WIB from `ServerClock` (format as the web: day, date, month, year, `HH:MM:SS`), WIB
      badge. Update once per second without rebuilding the whole shell.
- [x] T5.4 Bottom navigation parity: five items, order and icons as the web, active state, press feedback,
      48 dp targets, safe-area handling. Each item opens its route (Riwayat, Jadwal, Akun, Pengajuan,
      Slip Gaji). Route targets are owned by T2–T4; until they land the placeholder still opens.
- [x] T5.5 Session UX: restoring screen text and state, expiry reminder, offline notice position (these are
      already built; compare with the web and fix gaps only).
- [x] T5.6 Migrate `lib/ui/login`, `lib/ui/shell`, `lib/app.dart` to tokens and strings.
- [x] T5.7 Tests: login view model and screen, shell header time with a fake clock, nav item taps and
      semantics, small-screen tests (320x568 and 360x640 at 1.3). Existing session and router tests unchanged.
- [x] T5.8 `06-reports/T5-report.md`.

## Out of scope

New navigation structure, a platform gate, biometric login, dark mode.

## Accept

Analyze and tests green. Human: side-by-side with the web login and header on a phone (G3).
