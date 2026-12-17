# Audit: web vs app, per screen

The audit turns "it feels weird" into a concrete checklist. Each track fills the files of the screens it
owns **before** changing code, then ticks the rows as it fixes them. F0 creates the empty files from the
template below.

Files: `login.md`, `shell.md`, `home.md`, `scan.md`, `riwayat.md`, `jadwal.md`, `pengajuan.md`, `akun.md`,
`slip-gaji.md`, plus `_web-behaviour/<screen>.md` written by R3 (the reference for what the web really does).

## Method (every track)

1. Read the matching `_web-behaviour/` file and the web screenshot(s) in `.agents/Design/screenshots/`.
2. Open the current Flutter screen (widget tree and, if the human provides it, a phone screenshot).
3. Fill the **parity table**: one row per observable property. Do not write "looks similar".
4. Fill the **placeholder table**: every "Segera hadir", dead button, or hidden web feature on this screen.
5. Only then plan the fixes. Every fix references a row id.

## Parity table template

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| H-01 | Header height and padding | `scan.html:L…` computed 390px | `arsita_shell.dart:L…` | gap / ok / deviation | task id or reason |

Properties to cover on every screen: element order, vertical spacing, horizontal padding, font family, size
and weight, colours (token name, not hex), radii, shadows, icon (Font Awesome name and the Flutter
equivalent), copy text (exact Indonesian string), empty/loading/error states, and touch target size.

A status of **deviation** is allowed only for the fixes in `.agents/rules/ui-design.md` or a recorded
decision (D1–D8). Anything else is a gap.

## Placeholder table template

| Entry point | Today | Target | Owner track |
| --- | --- | --- | --- |
| Bottom nav "Riwayat" | `PlaceholderOverlayScreen('Riwayat Presensi')` in `router.dart` | Riwayat calendar | T2 |

Known placeholders at the start of the reboot (from `lib/routing/router.dart`): Riwayat → T2, Jadwal → T2,
Pengajuan → T3, Slip Gaji → T4. Akun exists but lacks Profil, Reset PIN information (T4).
Delete `lib/ui/shell/placeholder_overlay_screen.dart` only when its last use is gone (F0 does this at the
integration step, after T2–T4 are merged).

## Parity sign-off

A screen is done when every row is `ok` or `deviation (approved)` and the human has compared it on a phone.
