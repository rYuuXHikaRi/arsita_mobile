# F0: Foundation (runs alone, merged first)

Branch `track/f0-foundation` from `main`. Nothing else runs while F0 works. Result: tag `kit-v1`.

## Goal

Give T1–T5 everything they share so they can run in parallel without touching the same files:
design tokens, the component kit, the string files, shared repositories, per-feature wiring files, and a
guard that stops hardcoded values from coming back.

## Before you start

- G1 passed: `01-research/R1`, `R2`, `R3` exist and decisions D1–D8 are confirmed in `00-README.md`.
- Read: `00-README.md`, `00-parallel-protocol.md`, `03-kit/README.md`, `05-registry/*`,
  `.agents/rules/*`, `01-research/R1-prior-art.md` (token and wiring verdicts).
- Record the baseline in your report: `tool/flutterw analyze` (0 issues expected) and
  `tool/flutterw test` (201 tests at the start).

## Owns

See `05-registry/ownership.md`, section F0.

## Tasks (in order; tick when done and tested)

### A. Measure
- [x] F0.1 Write `02-audit/_leaks.md`: the `rg` list of every `Color(0x`, `Colors.`, `fontSize:`,
      `BorderRadius.circular(`, `EdgeInsets` literal and inline Indonesian string in `lib/ui` outside
      `themes/`, grouped by file with counts. This becomes the baseline.
- [x] F0.2 Create the empty audit files in `02-audit/` from the template (names in `02-audit/README.md`).

### B. Tokens and strings (values come from R3 and `.agents/Design/foundations.md`, with web line refs)
- [x] F0.3 `AppText` (named styles: title, heading, body, bodyStrong, label, caption, button, number, quote
      serif), `AppSpacing`, `AppRadii`, `AppSizes` (min touch 48, nav height, avatar, icon sizes),
      `AppMotion` (durations, curves, a helper that returns zero when animations are disabled).
      Every constant has a comment with its web source. Keep `ArsitaTheme` as the ThemeExtension for
      gradients, radii and shadows and add to it only what widgets need to look up from the theme.
- [x] F0.4 Add any missing colour to `AppColors` with its web source (do not duplicate existing ones).
- [x] F0.5 `lib/ui/core/strings/app_strings.dart` and `error_messages.dart`: one mapping from every code in
      the error table of `api-contract.md` to Indonesian text. Test: every documented code has a message and
      none is empty.
- [x] F0.6 Migrate `lib/ui/core/**` (existing core widgets) to the tokens and strings. No behaviour change;
      existing core tests stay green.

### C. Guard
- [x] F0.7 `tool/check_tokens.sh` plus `tool/token_baseline.txt` (per-file count of violations from F0.1).
      Rules: a file's count may never go up; a file not in the baseline must have zero; `lib/ui/core/themes/`
      is exempt. `tool/verify.sh` calls it before analyze. Add a test or a documented self-check showing
      the script fails on a planted violation (do the check in the scratchpad, not in `lib/`).

### D. Kit components (each: file, doc comment, widget test, small-screen test, semantics, registry row)
- [x] F0.8 Extend `ArsitaDialog` for what the web popups need (verify against `scan.html` popups: full-screen
      variant (`fullScreen`) for the payslip preview, a plain card mode without the brown header (Riwayat, Jadwal,
      Manual, Slip Gaji use it), semantics for the dialog. The sticky footer already exists: R1 found it). Keep its current API
      source-compatible.
- [x] F0.9 Move `buildArsitaOverlayPage` from `router.dart` into the kit as `ArsitaOverlayPage` helper.
- [x] F0.10 New: `ArsitaTextField`, `ArsitaDateField`, `MonthCalendarGrid<T>`, `CalendarMonthBar`,
      `PeriodPickerDialog`, `StatusBadge`, `LabeledValueRow`, `InfoTile`, `LegendRow`, `AsyncStateBody`,
      `LeaveTypeStyle` (maps a leave type name to its gradient and its short code; unknown type falls back to
      `leaveOther`; web source `kodeCuti`/`classCuti` at `scan.html` 11568–11600).
- [x] F0.11 Extract `PinKeypad` and `PinDots` from `login_screen.dart` (`_PinKeypad`, `_PinDotsField`) and
      `InfoTile` from `home_screen.dart` (`_TimeTile`). Update those two screens only enough to use the kit
      widgets. Their existing tests must pass unchanged. (This is the one allowed edit outside F0's folders,
      done now so T1 and T5 start from the same base.)

### E. Shared data contracts (used by two or more tracks)
- [x] F0.12 `LeaveRepository`: `types()`, `list()`, `submit()`, `cancel(id)`; abstract + `Remote…` + fake +
      demo implementation + tests. Fields exactly as `api-contract.md`. Only the contract's fields.
- [x] F0.13 `AttendanceRepository`: additive methods for a month of history (follow `has_more`, `per_page=100`)
      and `summary(from, to)`. Existing methods and their tests unchanged.
- [x] F0.14a Promote `package_info_plus: 9.0.1` (already in `pubspec.lock`) to a direct pinned dependency (D9) and copy
      `../Web/client_web/data/holidays-id.json` unchanged to `assets/data/holidays-id.json` and register it in
      `pubspec.yaml` (D2, hybrid). Note both in `.agents/docs/compatibility.md`.
- [x] F0.14 Check `ProfileRepository` covers: name, NIP, division, active, device id. Add only what is missing.
- [x] F0.15 Fakes and fixtures in `testing/` for the above. Fixtures contain invented data only.

### F. Wiring split (behaviour must not change)
- [x] F0.16 Create `lib/routing/feature_routes/{auth,home,records,leave,account}_routes.dart` and
      `lib/config/feature_providers/{auth,home,records,leave,account}_providers.dart`. Move today's routes and
      providers into the matching file; `router.dart` and `dependencies.dart` only compose them (plus the
      redirect logic). Riwayat, Jadwal, Pengajuan and Slip Gaji keep their placeholder routes, each inside the
      owning feature's file so a track replaces them in its own file. Document the pattern in
      `lib/routing/feature_routes/README.md` (what each function returns, how overlays nest under home).
- [x] F0.17 `test/routing/router_test.dart` must pass unchanged, which proves the split is behaviour-neutral.

### G. Close
- [x] F0.18 Update `05-registry/components.md` (status `done`, real parameters, one usage example each).
- [x] F0.19 Write `06-reports/F0-report.md`. Include the leaks before/after for `lib/ui/core`.

## Do not

- Redesign anything. Values come from the web, not from taste.
- Add a package (`table_calendar` and others) unless R1 and R2 gave a verdict and the human approved it in G1.
- Touch feature screens beyond F0.11.

## Accept

`tool/flutterw analyze` clean, `tool/flutterw test` green, report written. **Human** runs `tool/verify.sh`
(G2), reviews the kit, merges and tags `kit-v1`.
