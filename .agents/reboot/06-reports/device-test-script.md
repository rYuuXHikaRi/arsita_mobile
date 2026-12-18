# Device test script (human, on a phone)

Run in `~/arsita-wt/verify-main` (or the repository folder after the INT merge). Tick each line, write what you saw
next to anything that is not exactly as described. **Compare every screen with `../Web/client_web/scan.html` open on
the same size of screen.**

Demo build (fakes, DEMO banner, no server needed). Any 6-digit PIN signs in:

    tool/flutterw run -t lib/main_development.dart

Real-server build (later, needs your own uncommitted `env/dev.json` with the server address):

    tool/flutterw run --dart-define-from-file=env/dev.json

Write results at the bottom. **Not tested yet by anyone**: Android 5.0 (API 21), a small phone, the scan sound,
a real fake-GPS app, any real-server call.

## 1. Login and session
- [ ] Real-server build only, server checker: with the server off or the phone in airplane mode, the login screen shows "Server Tidak Terjangkau / Tidak dapat terkoneksi dengan server" and a "Periksa Ulang" button. With writes off on the server it shows "Server Belum Siap". The keypad stays usable. The demo build never shows this.
- [ ] Login screen: logo, "ARSITA" badge, subtitle, "Masukkan PIN", six dots, keypad. Wrong length is refused.
- [ ] A 6-digit PIN signs in and opens Beranda.
- [ ] Real-server build only: kill the app and reopen, you stay signed in. **The demo build keeps its session in memory only, so it always shows login again; that is expected, not a bug.** Back on Beranda closes the app, like any Android root screen.
- [ ] Akun > Logout asks to confirm; "Ya" returns to login; "Batal" stays.

## 2. Header and bottom navigation
- [ ] Header: avatar, name, date and time with WIB badge. The clock moves every second.
- [ ] Bottom nav order: Riwayat, Jadwal, Akun, Pengajuan, Slip Gaji. Each opens a screen and closes again.
- [ ] Android back button closes an open overlay first, and does not exit the app.

## 3. Beranda and scan (demo scan is simulated)
- [ ] Status card, scan button, tiles box, daily quote look like the web.
- [ ] Scan: camera preview opens, frame corners and laser move, "Kembali" works.
- [ ] After a simulated scan the success card appears, then the home state updates (Masuk time filled).
- [ ] After a successful scan, wait for the card to close by itself (about 2 seconds), or press back during it: Beranda updates either way, without a pull to refresh, and the scan button shows the 30 second countdown.
- [ ] **Sound and vibration (not tested yet):** success and error must sound clearly different. Test with
      ringer on, on vibrate and on silent. Note the phone model.

## 4. Riwayat and Jadwal
- [ ] Month bar changes month; future days are not tappable in Riwayat. (The web does not mark today in the calendar, so the app does not either.)
- [ ] Legend colours match the web (incomplete day is blue). Empty cells before day 1 are dashed boxes.
- [ ] Tap a day: detail dialog (Masuk, Pulang, status, leave or holiday note).
- [ ] A national holiday and a joint leave day show their notes. HUT Sitanala (the web's date) shows its banner.
- [ ] Jadwal shows the shift per day and approved leave laid over it.

## 5. Pengajuan
- [ ] Chooser: "Cuti / Izin", "Manual", "Batal".
- [ ] Manual shows the information dialog only ("hubungi Admin SDM"), nothing is sent.
- [ ] Cuti form: types come from the app (not typed by you); end date before start date is refused with the web's text.
- [ ] Double tap on submit sends once. The request appears in the history with "Menunggu".
- [ ] Detail: only a "Menunggu" request can be cancelled; cancel asks to confirm.

## 6. Akun
- [ ] Menu shows name, Edit Profil, Reset PIN, Akses SIMRS, Logout (as in the web).
- [ ] Edit Profil: fields filled; dropdowns have choices; "Simpan Data" shows success or an honest refusal.
- [ ] Foto Profil: the picker opens the gallery. Pick a large photo: it is shrunk under 200 KB before upload.
      Remove photo asks to confirm. In demo mode nothing leaves the phone.
- [ ] Reset PIN: web validation texts; wrong old PIN stays on the form and does not sign out. The new and confirm fields stop at 6 digits. The length comes from the server (`GET /v1/config`) and falls back to 6 when the server has none, so on the demo build it is always 6.
- [ ] Akses SIMRS: the demo build simulates the steps (random success or failure, by decision D4). The "Fitur Akses SIMRS belum tersedia. Silakan hubungi Tim EDP." text only appears on a real-server build.

## 7. Slip Gaji
- [ ] NIP is read only; month and year picker; then the PIN step with the keypad; the PIN is cleared after each try.
- [ ] While the server is not ready the message is "Slip gaji belum tersedia".
- [ ] After a successful request: "Permintaan slip gaji periode ... berhasil, tetapi pratinjau PDF belum tersedia."

## 8. Hard cases
- [ ] Airplane mode: every screen shows an honest message, no crash, no endless spinner.
- [ ] Fake GPS app on (developer option "mock location"): the app moves to the blocked screen and says why.
- [ ] Text size set to the largest in Android settings: nothing is cut off on Beranda, Riwayat and the dialogs.
- [ ] Small phone (320 x 568 or similar) if you have one.
- [ ] Rotate the phone: nothing breaks (the app may stay portrait).

## Results
Phone model, Android version, build used, date:

Differences from the web (screen, what you saw, what the web does):

## Added after the Rust team's answers (2026-12-18)

Only the first two can be checked on the demo build. The rest need a real server.

- [ ] Jadwal: a night shift reads "Shift 3 (Malam)", the other shifts "Shift 1" and "Shift 2".
- [ ] Login with a wrong device (real server): the message says "hubungi Admin".
- [ ] Real server: Riwayat lateness matches the web (it comes from `/monthly`; on the demo build the app calculates it).
- [ ] Real server: a day closed automatically shows the check-out time with "(Ditutup otomatis)" and is not "Pulang belum tercatat".
- [ ] Real server, fake GPS app on: the scan is held and the blocked screen shows as before. The report is silent, so check the web admin's fake-GPS log. It answers `404` until the Rust team deploys the route.

