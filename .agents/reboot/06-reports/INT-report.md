# INT report

Date: 2026-12-17. Done by the main session on branch `track/int`. Nothing is pushed.

## What was done

- **INT.1** Read every report and change request. All merged tracks are on `main`. Change requests: `CR-T1-2`,
  `CR-T2-4`, `CR-T3-1` closed by the main session; `CR-T4-4` (image_picker) and `CR-T4-5` (SIMRS lease) done; the
  kit requests were applied as `kit-v1.1`. Nothing is left open except the items under "Open" below.
- **INT.2** Deleted `lib/ui/shell/placeholder_overlay_screen.dart` and `ShellStrings.placeholderMessage`. No use
  remained. `rg "Segera hadir" lib` finds nothing.
- **INT.3** `tool/token_baseline.txt` is empty (0 files). The guard passes with one justified allowlist entry
  (`daily_quotes.dart`, quote text copied from the web).
- **INT.4** Cross-screen review by search only (no phone, no screenshots), so it is a partial review:
  user-facing errors go through `ErrorMessages` in the view models I searched; the exceptions are the server's own
  field message (the contract says to show it at the field) and the demo-only SIMRS fakes. The chip colour tokens
  are used by Akun, Pengajuan and Slip Gaji. Ten files call `showDialog`/`AlertDialog` (the kit dialogs and the Akun,
  Slip Gaji and Jadwal dialogs); **I did not check that each one uses the same frame** (`ArsitaDialog` or the
  Akun dialog shell). Same-look checks for dialogs, dates and colours still need your eyes on the phone.
  Wording was approved by the human (server-side problems say "Tim EDP", employee-data problems say "SDM").
- **INT.5** Duplicate scan. Merged: seven hand-written `YYYY-MM-DD` / `YYYY-MM` formatters (five files) into one
  `IsoDate` helper (`lib/utils/iso_date.dart`, with tests). **Not merged**, reported for a decision:
  two private `_NoticeBanner` widgets (Beranda and Edit Profil) that look different on purpose, and
  `_DetailRow` in the location check screen, which is close to the kit `LabeledValueRow` but has no dashed divider.
- **INT.6** On this branch: `tool/flutterw analyze` no issues, `tool/flutterw test` 550 passed, token guard OK,
  format clean. The human ran `tool/verify.sh` on each track and on `main` before this branch; **it was not run
  on `track/int`**.
- **INT.7** `06-reports/device-test-script.md`.

## Definition of done (00-README.md)

| Item | State |
| --- | --- |
| No screen shows "Segera hadir"; every nav entry is real or an honest dialog | done for the code (search finds none); the honest dialogs are listed in the device script |
| Each screen has a parity checklist with every row ticked or "deviation, reason" | done: 9 audit files, 168 rows, every row is `ok` or `deviation` with a reason (counted by a script, so a row with a different spelling could be missed) |
| `tool/verify.sh` passes including the token guard | passed per track and on `main` (the human ran it); not yet on `track/int` |
| The human ran it on a phone and compared with the web side by side | partly: the human ran every track and the merged build in demo mode and reported "nice"; no written side-by-side notes exist |

## Open (not done, not verified)

- **Never tested on Android 5.0 (API 21)**: only the build proves API 21. No real API 21 phone or emulator was used.
- **Scan sound** (`ToneGenerator`) is untested on any phone (T1 report).
- **No real-server run** of any feature: the demo build was the decision. Leave submit and cancel, profile save,
  photo upload, PIN change and the payslip request have only been checked against fakes and the Rust README.
- **`HomeStrings.shiftNames`** (1 Pagi, 2 Sore, 3 Malam) is unconfirmed with the Rust team.
- **Login**: `LoginResponseDto` does not parse `profile_missing_fields` (T5 note). The contract says the server
  returns it "like the web login"; I did not check what the web does with it. Needs a look before a real-server
  build.
- **Payslip preview and PDF download** are reserved by decision D5 (the link points at the PHP host).
- **Contract docs** `api-contract.md` and `api-requirements.md` are not committed: the Rust team has not been asked
  (question 9). Questions 10 and 13 to 15 for the Rust team are still open.
- **Design docs**: edits and five deletions under `.agents/Design/` are uncommitted; nobody can say why the five
  files were deleted.
- Dark mode (D6) is deliberately absent.
