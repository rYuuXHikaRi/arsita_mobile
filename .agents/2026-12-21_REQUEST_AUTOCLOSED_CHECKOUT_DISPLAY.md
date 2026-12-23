# Request: show a forgotten clock-out clearly, and let the user clock in again after it is closed (2026-12-21, updated 2026-12-22 with the owner's answers)

**Seen (real phone, local simulation, employee 101).** A forgotten clock-in from Fri 2026-12-18 20:33 was closed by a scan on Mon 2026-12-21 12:34.
Home then showed "Masuk: Belum Presensi", "Pulang: 12:34" and the scan button "Presensi Lengkap", so the user could not clock in for today.

**Owner's answers (2026-12-22).**
- The closing record may stay a plain clock-out. The user must then be able to **scan again to clock in** for today.
- While the clock-in is still open but old (past the usual limit, shift end + 13 h or similar), Home shows the **date** on "Masuk" and says the
  clock-out was not done, e.g. "Presensi pulang belum dilakukan".

**The main fix comes through the Rust REST API** (`Rust_REST-API`, `.agents/2026-12-21_REQUEST_STALE_OPEN_SHIFT_AUTOCLOSE.md`). The flow stays
Android app -> Rust REST API -> web: the app only talks to the API, and the API mirrors the web's rule. A scan that only closes a forgotten shift must leave
today's status at `belum`; then `HomeViewModel.isCompleteOneShift` (`sudahPulang` and one shift) is false and the scan button works again.

**What the app should do.**
1. **Forgotten clock-out display** (`lib/ui/home/view_models/home_viewmodel.dart`, the block that fills `_jamMasuk` / `_jamPulang`): when the open
   check-in is not from today, show its date with the time ("18 Des 20:33") and a short notice "Presensi pulang belum dilakukan". The test for "old" is the
   API's flag if it provides one (agreed in the Rust request); otherwise more than 13 h between the check-in and the server time (do not use the phone clock
   alone). A real overnight shift under 13 h is not shown as forgotten. The scan button stays enabled: the next scan closes it.
2. **Closing scan** (response says the previous shift was closed, `auto_closed: true` or a plain clock-out of an old shift): show the message, run the
   30-second cooldown, and leave the scan button enabled afterwards. Check that `handleScanOutcome` does not map this success to the "complete" state.
3. **Today's "Pulang"**: leave out check-outs with `autoClosed == true` and a check-out that only closed an earlier day when picking today's Pulang. The record
   stays in the history screen with its existing marking (`BuildAttendanceMonthUseCase.isAutoClosed`).
4. **Tests**: view model with an open check-in 3 days old gives the date on "Masuk", the notice, and `scanButtonMode == ready`; after a closing scan
   (`today.status = belum`) `jamPulang == null` and the button is `ready` after the cooldown; a normal check-out today still gives `complete`;
   an overnight check-in under 13 h gives no notice.

**Do not** work around this by ignoring `sudah pulang` in the app: that status is correct for a real finished day.
Run `tool/verify.sh`; no server address or secret goes into this repository.
