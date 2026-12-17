# INT: Integration (one session, after T1–T5 are merged)

Branch `track/int` from `main`. One session only, because it touches many files.

## Goal

Make the five merged tracks behave as one app and close the reboot.

## Tasks

- [ ] INT.1 Read all reports in `06-reports/` and every open item in `05-registry/change-requests.md`. Apply the
      accepted ones, in order, one commit-sized change each (no commit; the human commits).
- [ ] INT.2 Delete `lib/ui/shell/placeholder_overlay_screen.dart` when `rg PlaceholderOverlayScreen lib` finds
      no use. If something still uses it, that is a gap: report it.
- [ ] INT.3 Regenerate `tool/token_baseline.txt`; it must be **empty** and `tool/check_tokens.sh` must pass
      with an empty allowlist or a justified one.
- [ ] INT.4 Cross-screen consistency review against `02-audit/`: same dialog look, same status colours, same
      date format, same error text for the same code. Fix by changing the kit, not the screens.
- [ ] INT.5 Duplicate scan: look for two widgets that do the same job and for private widgets copied between
      features (`rg` on class names and on repeated `BoxDecoration` shapes). Merge into the kit.
- [ ] INT.6 Full run: `tool/flutterw analyze`, `tool/flutterw test`. The human runs `tool/verify.sh`.
- [ ] INT.7 Write the **device test script** for the human: login, every nav item, scan flow, leave submit and
      cancel, payslip error, logout, airplane mode, fake GPS app, small phone if available.
- [ ] INT.8 Final `06-reports/INT-report.md` including the Definition of Done checklist from `00-README.md`.

## Accept

Every item of the Definition of Done is ticked or listed as open with a reason. Human signs off (G4).
