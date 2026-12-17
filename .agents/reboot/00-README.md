# ARSITA Mobile reboot: start here

Every agent reads this file first, then only the files its own assignment names.

## Why this reboot exists

The app was built from `.agents/Design/` (documents measured from the web). On a real phone it feels unlike
the web app employees already know, and several menu entries open a "Segera hadir" placeholder
(`lib/ui/shell/placeholder_overlay_screen.dart`). The goal now is a **prototype that copies the web UI/UX of
`../Web/client_web/scan.html`** with the Rust API behind it. UI/UX redesign is out of scope: copy first,
improve later.

## Sources of truth, in this order

1. **Look and behaviour: `../Web/client_web/scan.html`** (17,527 lines; inline CSS lines 22–8116, HTML
   8119–8841, inline JS 8842–17527), plus `js/scan.js`, `js/app.js`, `js/account.js`, `css/account.css`,
   `index.html`, `css/style.css`. This is read-only. Other `scan*.html` copies in that folder are **old and
   must be ignored**.
2. **Data: `.agents/docs/api-contract.md`.** Where the web and the API disagree about data, the API wins.
3. **Fixes to the web's known defects: `.agents/rules/ui-design.md`** (no text under 11 sp, 48 dp targets,
   6-digit PIN, themed dialogs, no platform gate).
4. `.agents/Design/*` is a **secondary, possibly inaccurate** description. If it disagrees with `scan.html`,
   `scan.html` wins and the agent records the difference in `02-audit/`.
5. Project rules that still apply unchanged: `.agents/AGENTS.md`, `.agents/rules/flutter-code.md`,
   `.agents/rules/android-compatibility.md`, `.agents/docs/compatibility.md`.

## The folders

| Folder | Content |
| --- | --- |
| `00-parallel-protocol.md` | Worktrees, ownership, merge order, gates. Read before touching git |
| `01-research/` | Research questions R1–R3 and the notes they produce |
| `02-audit/` | Web-vs-app gap list per screen, written before any fix |
| `03-kit/` | Design tokens, the component catalogue, the reuse rules |
| `04-tracks/` | One self-contained file per track (F0 and T1–T5) |
| `05-registry/` | `ownership.md`, `components.md`, `change-requests.md` (the only shared mutable state) |
| `06-reports/` | One report per track, one per gate |
| `07-agent-prompts.md` | Copy-paste prompt for each Antigravity session |

## Order of work

    G0  human: confirm decisions D1–D8 below
    R   research: R1, R2, R3 in parallel (documents only)           -> Gate G1 (human review)
    F0  foundation: tokens, kit, shared contracts, wiring split     -> Gate G2 (human review, tag kit-v1)
    T1  T2  T3  T4  T5  in parallel, one worktree each              -> Gate G3 per track, merge in order
    INT integration pass on main, then device test by the human     -> Gate G4

Nobody starts a later step before its gate is passed. Agents never pass a gate themselves.

## Hard rules for every agent (the anti-hallucination contract)

1. **No source, no code.** Every screen element, string, colour, size and behaviour you implement must trace
   to a `scan.html` line range, a JS function, an API contract line, or a research note. Put the reference in
   the track report's *evidence list*. If you cannot find the source, stop that sub-task and ask.
2. **Read before you write.** Before creating a file, search for an existing one that does the job
   (`rg`, `03-kit/`, `05-registry/components.md`). The report must say "reused X" or justify "created Y".
3. **Never invent** an endpoint, field, error code, copy text, shift name or colour. Missing data is a
   question for the human, recorded in `05-registry/change-requests.md`.
4. **No hardcoding** (see `03-kit/README.md`): colours, sizes, radii, shadows, durations, text styles and
   spacing come from tokens; user-facing text from the strings files; server data from the repository.
5. **Own files only.** Edit only paths your track owns (`05-registry/ownership.md`). A needed change in
   someone else's file is a change request, not an edit.
6. **Do not decide open decisions.** D1–D8 below are the human's. Use the stated default and note it.
7. **Run, do not claim.** "Passes" means you ran `tool/flutterw analyze` and `tool/flutterw test` (and for
   F0 and the final integration, `tool/verify.sh`) and pasted the result summary in the report.
   "Not checked" is an acceptable and honest entry; a guess is not.
8. **Small steps.** Finish a task, run its tests, tick the box in your track file, then go on.
9. Do not commit or push. Do not run `flutter upgrade`, change `minSdk`, add or bump a package without a
   recorded approval (`.agents/docs/compatibility.md`). Never kill a running build (NTFS safety).
10. Stop at the end of your track and write the report in `06-reports/`.

## Decisions the human must confirm (G0). Defaults apply until changed

| # | Decision | Default |
| --- | --- | --- |
| D1 | Keep Flutter 3.32.8 and Android 5.0 (API 21) | **Confirmed: keep.** Android 5 is unverified until a real phone or API 21 emulator is used (R2 only had Android 13) |
| D2 | National holidays and HUT Sitanala | **Confirmed: hybrid.** A `HolidayRepository` reads the bundled `holidays-id.json` (copied from `client_web/data/`, 2025–2027) now and can switch to a Rust-API endpoint later (requested in `api-requirements.md`). No third-party calls. Years with no data show nothing. HUT Sitanala comes from one config value (founding date), not a widget rule |
| D3 | Scan success/error feedback | **Confirmed: haptic + system sound, no audio package, success and error must be audibly different.** `SystemSoundType.alert` is ignored on Android (Flutter 3.32.8 `system_sound.dart`), so `SystemSound` alone gives one sound. T1 must make them different with the Android `ToneGenerator` (SDK class, no package) through the existing `MethodChannel` in `MainActivity.kt`, plus different haptic patterns. T1 verifies this on a real phone and reports; if it cannot be made distinct, ask the human |
| D4 | Akses SIMRS, profile photo, profile edit, PIN change (no API) | Out of scope. Entry points are hidden or open an honest "hubungi SDM" dialog, never "Segera hadir" |
| D5 | Payslip preview/PDF | Period + PIN flow only; API answers 501 `PAYROLL_PENDING` |
| D6 | Dark mode | None |
| D7 | Keep the in-app location integrity gate (anti fake GPS) | Keep, unchanged |
| D9 | `package_info_plus` 9.0.1 as a direct pinned dependency (app version on Profil) | **Confirmed: pin 9.0.1**, F0 adds it to `pubspec.yaml` and runs the pub step |
| D8 | Reference screenshots of the web | Reuse `.agents/Design/screenshots/` (390x844). Agents may not claim pixel parity without them or a fresh capture |

## Definition of done for the whole reboot

- No screen shows "Segera hadir". Every nav entry opens a real screen, or an honest dialog for a feature the
  API cannot serve (D4, D5).
- Each screen has a parity checklist in `02-audit/` with every row ticked, or marked "deviation, reason".
- `tool/verify.sh` passes, including the token guard (`03-kit/README.md`).
- The human has run it on a phone and compared it with the web side by side.
