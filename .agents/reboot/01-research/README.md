# Research (step R): do this before any code

Three agents run in parallel, each in its own file. The output is a set of short notes with sources. Later
tracks must follow the notes' verdicts. **Research that is not sourced is rejected.**

## Rules for research agents

- Use web search and fetch real pages. Record **URL, date accessed, version or commit, and licence**.
- Never copy code from a repository with an incompatible or missing licence. Prefer reading for the idea.
- Every note ends with a verdict per item: **adopt** (use as is), **adapt** (take the idea, write our own),
  or **reject** (with the reason). No verdict, no value.
- Flutter 3.32.8 / Dart 3.8.1 and Android 5.0 (API 21) are fixed. A package or API newer than that is a
  reject unless a note shows it still works.
- Do not edit `lib/`, `test/`, `pubspec.yaml`. Documents only.
- Anything you could not verify goes under "Unverified", never into a verdict.

## Note template (copy into each file)

    # <id> <title>
    Question: <one sentence>
    Method: <what you searched and read>
    ## Findings
    - <finding> — source: <URL or file:line>, accessed <date>, licence <x>
    ## Verdicts
    - <item>: adopt | adapt | reject — reason
    ## Impact on this project
    - <which track/file, what changes>
    ## Unverified
    - <list>

## R1: Prior art and patterns (output `R1-prior-art.md`)

Questions, answer each with at least two real open-source examples or official documentation:

1. How do open-source Flutter apps build **one reusable month calendar** used by several screens (cell builder
   callback, generic cell type, Sunday-first week)? Compare `table_calendar`, a hand-written grid, and any
   attendance/HR app on GitHub. Check each package's minimum Flutter/Android constraints against
   `.agents/docs/compatibility.md`. Verdict: package or hand-written `MonthCalendarGrid`.
2. How do good Flutter codebases keep **design tokens** out of widgets: `ThemeExtension`, token classes,
   lint or grep guards against hardcoded colours and sizes? (We already have `ArsitaTheme` in
   `lib/ui/core/themes/app_theme.dart`.)
3. How is a **single modal wrapper** reused for many dialogs/sheets (our `ArsitaDialog`)? Patterns for
   full-screen overlay routes that stay inside `go_router` (`CustomTransitionPage`, `pageBuilder`).
4. How do Flutter apps split **routes and providers per feature** to avoid merge conflicts
   (feature modules returning route lists and provider lists)?
5. Reference apps for **QR attendance with anti-spoofing** and for **PIN keypads** (accessibility,
   semantics, haptics). Take ideas only.
6. Official Flutter guidance on app architecture and testing that backs the choices above
   (https://docs.flutter.dev/app-architecture). Cite the pages.

## R2: Platform and package feasibility (output `R2-feasibility.md`)

1. For every package a later track might want (`table_calendar`, an audio package for success/error sound,
   `url_launcher`, a PDF viewer, image picker), find the **version that works on API 21 and Flutter 3.32.8**.
   Evidence: pubspec constraints, `minSdk` in its Android `build.gradle`, its changelog, and where possible a
   successful build. Do not run a build yourself; list what the human must run.
2. Which Flutter 3.32 APIs are needed for the planned widgets (`SliverGrid`, `ScrollController`,
   `AppLifecycleListener`, etc.)? Anything added after 3.32 must be flagged.
3. Fonts: confirm bundled Inter weights match the web's usage (400/600/700/900; see
   `.agents/Design/foundations.md`). Note any missing glyph or weight.
4. Holidays (decision D2): inspect `client_web/data/holidays-id.json` structure (counts and years only; it is
   public calendar data). Propose a bundled-asset model and what happens after the last year in the file.

## R3: Web behaviour spec (output `R3-web-behaviour.md` and `../02-audit/_web-behaviour/<screen>.md`)

The web is the spec, so read it carefully instead of trusting `.agents/Design/`. For each screen write one
file in `02-audit/_web-behaviour/` covering **states, transitions, copy, validation, empty/error cases and
exact element order**, each statement tagged `scan.html:L<from>-<to>` or `js/<file>:L<from>-<to>`.

Screens and where to start (grep inside the ranges; the file has many old comments):

| Screen | HTML range in `scan.html` | JS to read |
| --- | --- | --- |
| Header, camera, status, tiles, quote (Beranda) | 8135–8283 | scan.html 12850–14560, 14769–16100; `js/scan.js` |
| Riwayat calendar, day detail, holiday detail | 8285–8371, 8408–8419 | 9008–10730 |
| Jadwal calendar and day detail | 8372–8407 | 11401–11698 |
| Pengajuan chooser, manual | 8448–8465 | grep `navPengajuan` |
| Cuti form, history, detail | 8466–8550, 8733–8758 | 11198–11400 |
| Slip gaji period and preview | 8551–8732 | 11699–12849 |
| Akun menu, profile, reset PIN, logout | 8759–8841 | `js/account.js`, `css/account.css` |
| Bottom navigation | 8815–8841 | grep `navHistory` |
| Login | `index.html` | its inline script, `css/style.css` |
| Period picker (shared) | n/a | 14568–14752 |

Also record, per screen, the **computed styles** that matter for parity (font sizes, paddings, radii, colours,
heights) at 390x844 by reading the CSS cascade carefully (scan.html layers many overrides: later rules and
`!important` win). If a headless browser is available the agent may use it; if not, say "read from CSS only".

Finish `R3-web-behaviour.md` with a list of **every place the web shows data the API does not provide**
(compare with `.agents/docs/api-contract.md` and `api-requirements.md`) and the proposed honest handling.
