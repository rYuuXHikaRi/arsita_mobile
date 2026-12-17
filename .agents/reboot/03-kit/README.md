# Kit: tokens, components, reuse rules

Built by F0, frozen at tag `kit-v1`. Everything in `lib/ui/core/` is the kit.

## Current state (measured at the start of the reboot)

Already good, so extend it, do not replace it:
- `AppColors` (`themes/app_colors.dart`): palette and gradients, including leave-type gradients.
- `ArsitaTheme` `ThemeExtension` (`themes/app_theme.dart`): gradients, radii, shadows, scrim.
- Widgets: `ArsitaButton` (variants primary, dismiss, dismissSoft, destructive, success; loading), `ArsitaCard`,
  `ArsitaDialog` (gradient header, subtitle, scroll body, footer, close), `ArsitaConfirmDialog`,
  `ArsitaSelectField`, `ArsitaToast`, `DemoBanner`, `EmptyView`, `ErrorView`, `LoadingView`.
- Shell: header and bottom nav inside `lib/ui/shell/arsita_shell.dart` (private widgets).

Leaks to remove (counts outside `lib/ui/core/themes/`, from `rg` on `lib/ui`): about **43** `fontSize:`
literals, **48** `Color(0x…)`/`Colors.*` literals, **54** `EdgeInsets` literals and **29**
`BorderRadius.circular(` literals. Also user-facing strings written inline in widgets and view models.

## Token rules

1. **Colours:** only `AppColors.*` or `ArsitaTheme`. No `Color(0x…)` or `Colors.white/black/grey/...` in
   feature code. Missing colour: add it to `AppColors` with the web source in a comment (F0 only).
2. **Text:** only `AppText.*` styles (new, F0), built on the Inter bundle: sizes and weights taken from the web
   scale (title 18–20/900, body 13–14, label 11–13/700–900, caption minimum 11 sp per `ui-design.md`).
   No `TextStyle(fontSize: …)` in feature code.
3. **Spacing:** `AppSpacing` constants (new). **Radii:** `AppRadii` or `ArsitaTheme` radii. **Shadows:**
   `ArsitaTheme`. **Durations/curves:** `AppMotion` (new; honour "remove animations").
   **Sizes:** `AppSizes` for min touch target 48, nav height, avatar, icon sizes.
4. **Strings:** all Indonesian text in strings files, never in widget build methods:
   - `lib/ui/core/strings/app_strings.dart`: shared words (Tutup, Batal, Coba lagi, Memuat…).
   - `lib/ui/core/strings/error_messages.dart`: **one** mapping from API error code to user text
     (see `.agents/docs/api-contract.md` error table). View models do not write their own.
   - `lib/ui/<feature>/<feature>_strings.dart`: text that belongs to one feature only.
5. **Data is never typed into the UI:** leave types come from `GET /v1/leave/types`; leave colours from a map
   keyed by type name in the kit with a fallback `leaveOther`; shift labels from schedule data
   ("Shift N" until names are known); dates and times through `lib/utils/wib_time.dart`.
6. **Guard:** `tool/check_tokens.sh` (F0) fails `tool/verify.sh` when it finds, outside
   `lib/ui/core/themes/` and an explicit `tool/token_allowlist.txt` (each entry needs a reason):
   `Color(0x`, `Colors.` (except `Colors.transparent`), `fontSize:`, `BorderRadius.circular(`,
   `Duration(milliseconds`, and quoted Indonesian sentences in widget files (heuristic, F0 refines it).

## Reuse rules (the "do not duplicate" contract)

1. **Search first.** Before writing a widget: read `05-registry/components.md`, then
   `rg "class .*<Keyword>" lib/ui`. If something fits with a parameter or two, **extend it** (F0 only after
   the freeze via change request) instead of copying it.
2. **Rule of two:** a widget needed by two or more screens lives in `lib/ui/core/widgets/`. A widget used
   by one screen lives in that feature folder and is **composed from kit parts**, never re-drawn from
   `Container`, `Text` and raw colours.
3. **Generic over specific.** Kit widgets take builders, enums and data, never feature models.
   Example: `MonthCalendarGrid<T>` takes `cellBuilder(date, T?)`; it knows nothing about attendance or leave.
4. **Every kit widget** has: doc comment, a widget test, a small-screen test (320x568 at text scale 1.3),
   semantics where it is interactive, and an entry in `05-registry/components.md` with a usage example.
5. Existing `ArsitaDialog` is the wrapper for **all** web popups (`popup-overlay` in `scan.html`). Do not
   create a second dialog widget. Gaps (full-screen variant, sticky footer, scroll behaviour) are solved by
   adding parameters to it in F0.

## Component catalogue

Status: **exists**, **extend** (exists, F0 adds parameters), **new** (F0 builds it because ≥2 tracks use it).

| Component | Status | Web counterpart | Used by |
| --- | --- | --- | --- |
| `ArsitaButton` | exists | `.btn-*`, popup buttons | all |
| `ArsitaCard` | exists | cards, tiles | T1 T2 T3 T4 |
| `ArsitaDialog` | extend (full-screen variant, sticky footer, sheet mode if the web has one) | `.popup-overlay` | T2 T3 T4 |
| `ArsitaConfirmDialog` | exists | SweetAlert confirm | T3 T4 T5 |
| `ArsitaToast` | exists | toast | all |
| `ArsitaSelectField` | exists | select2 fields | T3 T4 |
| `ArsitaTextField` | new | inputs in forms | T3 T4 |
| `ArsitaDateField` | new | date inputs (leave form) | T3 |
| `MonthCalendarGrid<T>` | new | Riwayat and Jadwal calendars | T2 |
| `CalendarMonthBar` | new | month bar with arrows | T2 |
| `PeriodPickerDialog` | new | `arsitaOpenPeriodPicker` (scan.html 14597–14690) | T2 T4 |
| `StatusBadge` | new | status labels, leave status chips | T2 T3 |
| `LabeledValueRow` | new | detail rows (day detail, profile, leave detail) | T2 T3 T4 |
| `InfoTile` | new | Jam Masuk / Jam Pulang tiles | T1 T2 |
| `LegendRow` | new | calendar legends | T2 |
| `PinKeypad` + `PinDots` | new (extracted from `lib/ui/login/`) | login keypad, payslip PIN | T4 T5 |
| `LeaveTypeStyle` | new | `kodeCuti`/`classCuti` (scan.html 11568–11600) | T2 T3 |
| `AsyncStateBody` | new | loading / error / empty switch around `LoadingView`, `ErrorView`, `EmptyView` | T2 T3 T4 |
| `ArsitaScaffoldOverlay` | extend (`buildArsitaOverlayPage` from `router.dart`) | popup route page | T2 T3 T4 |
| `ArsitaShell` header and bottom nav | exists in `ui/shell/` (T5 owns the polish) | `.header-bar`, `.bottom-nav` | T5 |

F0 may add components not listed only if two tracks' audits need them; it records them in
`05-registry/components.md`.

## Parity widgets: how to build them from the web

For each web element copy the **computed** value, then map it to a token:
`font-size: 13px; font-weight: 700` → `AppText.label`; `padding: 12px 14px` → `AppSpacing.md`,
`AppSpacing.lg`; colour `#7a3b12` → `AppColors.primary`. If no token matches, F0 adds one with the web source
in a comment. The mapping is written in the parity table (`02-audit/`).
