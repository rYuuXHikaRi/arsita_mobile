# Audit: akun (web vs app)

Owner track: T4 (see `05-registry/ownership.md`). Reference: `_web-behaviour/akun.md`. Method and templates:
`README.md` in this folder.

Scope filled: **Akun menu** (2026-12-17, A-01 to A-29) and **Edit Profil, Foto Profil, Reset PIN, Akses SIMRS** (2026-12-17, A-30 to A-56).
Decision D4 (revised 2026-12-17): real endpoints exist for `GET /v1/me`, `PATCH /v1/me`, `GET/POST/DELETE /v1/profile/photo`,
`POST /v1/pin/change`, and `GET /v1/simrs/access/me` (`api-contract.md`); fakes only in demo mode.
`POST /v1/profile/sip` (`503 SIMRS_UNAVAILABLE`) and SIMRS scan / history / doctor login (not built) show honest
pending states outside demo mode and random success/failure in demo mode.
Values below are the phone ones (390 px wide, `css/account.css` `@media (max-width: 540px)` and
`scan.html` `@media (max-width: 480px)`), which is what the web serves on a phone.

## Parity table: Akun menu

Status: `ok` matches the web, `deviation` is allowed by a rule or a decision, `gap` is still wrong.

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| A-01 | Entries and order | name, Edit Profil, Reset PIN, Akses SIMRS, Logout (`js/account.js:167-186`) | `account_overlay.dart:95-130` | ok | was Data Pegawai, Reset PIN, then Logout and Tutup in a footer |
| A-02 | Extra lines (NIP, Divisi, ID Perangkat card) | none in the menu (`js/account.js:167-186`) | removed | ok | the data moves to Edit Profil (T4.3) |
| A-03 | Title and description | "Pengaturan Akun" / "Kelola profil dan keamanan akun Anda." (`js/account.js:167`) | `account_strings.dart` | ok | |
| A-04 | Name line | `user_name` or "Akun Pegawai" (`js/account.js:900`) | `account_overlay.dart:82-85` | ok | name from `ProfileRepository` |
| A-05 | Copy of the four entries | `js/account.js:170-178` | `account_strings.dart` | ok | verified by `check_web_cites.py` |
| A-06 | Dialog frame | max 440, radius 20, `1px #a87954`, white, shadow `0 22px 70px rgba(51,28,13,.25)` (`css/account.css:51-71, 1266-1270`) | `account_dialog_shell.dart:64-84` | ok | not `ArsitaDialog`: its header and radius differ |
| A-07 | Space around the dialog | 12 on a phone (`css/account.css:1262-1264`) | `account_dialog_shell.dart` | ok | |
| A-08 | Scrim | `rgba(39,24,15,.48)` (`css/account.css:9-21`) | `AppColors.accountScrim`, `account_routes.dart` | ok | |
| A-09 | Backdrop blur 5 px | `css/account.css:9-21` | none | deviation | `rules/ui-design.md`: no `BackdropFilter` on old GPUs |
| A-10 | Header | padding 19/18/16, gradient 135deg `#5a2d12`-`#7a3b12`, bottom border `#7a3b12`, gap 12 (`css/account.css:77-162, 1272-1278`) | `account_dialog_shell.dart:133-142` | ok | |
| A-11 | Title | 19 sp, w800, line height 1.3, white (`css/account.css:1272-1278`) | `AppText.accountTitle` | ok | w800 is drawn as w900 (see F0 report, unverified on a device) |
| A-12 | Description | 13 sp, line height 1.5, white (`css/account.css:77-162`) | `AppText.accountDescription` | ok | |
| A-13 | Close button look | 42 wide, radius 12, fill white 12%, border white 45%, "×" 25 sp w700 (`css/account.css:77-162`) | `account_dialog_shell.dart:170-200` | ok | |
| A-14 | Close button size | 42 x 43 px | 48 x 48 dp | deviation | `rules/ui-design.md`: touch targets at least 48 dp |
| A-15 | Close button name | "Tutup " + title (`js/account.js:84`) | `AccountStrings.closeDialog` | ok | |
| A-16 | Body padding | 18 (`css/account.css:1280-1283`) | `account_dialog_shell.dart:95` | ok | scrolls when too tall |
| A-17 | Name style | 15 sp w700, `#432916`, 18 below (`css/account.css:164-175`) | `AppText.accountName`, `account_overlay.dart:96-99` | ok | |
| A-18 | Row look | padding 16, radius 12, gap 14, `1px #7a3b12`, gradient 135deg `#7a3b12`-`#a16207` (`css/account.css:107-117, 177-190`) | `account_action_tile.dart:60-100` | ok | |
| A-19 | Row text | title 14 sp w700, description 12 sp w400 line height 1.5, 4 apart, white (`css/account.css:114-116, 205-212`) | `AppText.accountActionTitle`, `accountActionDescription` | ok | |
| A-20 | Row icons | 24 wide column, 21 sp glyph, leading icon and chevron alike (`css/account.css:194-197`) | `AppSizes.accountActionIconColumn`, `accountActionIcon` | ok | `fa-user-pen`, `fa-key`, `fa-qrcode`, `fa-right-from-bracket`, `fa-chevron-right` |
| A-21 | Row spacing | 12 between rows, Logout 20 below Akses SIMRS (margins collapse) (`css/account.css:177-190, 214-218`) | `account_overlay.dart:108-122` | ok | tested to the pixel |
| A-22 | Logout row | solid `#7a3b12` (`css/account.css:214-218`) | `account_action_tile.dart:62` | ok | |
| A-23 | Disabled row | opacity .6 (`css/account.css:140-143`) | `account_action_tile.dart:57` | ok | used while signing out |
| A-24 | Row height | about 75 px | at least 75 dp | ok | above 48 dp |
| A-25 | Logout confirmation | SweetAlert, "Konfirmasi Logout", "Anda akan keluar dari akun ini.", "Batal" above "Ya, Logout" (`js/app.js:27-48`) | `ArsitaConfirmDialog` with `cancelAboveConfirm` | ok | |
| A-26 | After logout | clears token and goes to login (`js/app.js:21-26`) | `SessionRepository.logout()` then the router redirect | ok | T5 owns the cleanup in `app.dart` |
| A-27 | Close | by x, backdrop or Escape (`_web-behaviour/akun.md`) | x and scrim tap (route) and system back | ok | |
| A-28 | Screen reader | focus trapped, dialog labelled (`js/account.js:73-81`) | `Semantics` scopesRoute, namesRoute, header | ok | tested |
| A-29 | 320x568 at text scale 1.3 | not specified | no overflow, body scrolls | ok | widget test |

Not yet compared on a phone. Human sign-off is open.

## Parity table: Edit Profil & Foto Profil

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| A-30 | Edit Profil frame & header | Max 720 (366 on 390 px), radius 20, title "Edit Profil" / "Perbarui data diri dan kepegawaian Anda.", scroll-to-top `↑` + close `×` (`js/account.js:189-196`, `css/account.css:69-71, 148-162, 1266-1278`) | `account_dialog_shell.dart`, `edit_profile_dialog.dart` | ok | `AccountDialogShell` + `onScrollToTop` |
| A-31 | Tabs | Segmented control `#f7f1eb`, radius 14, padding 5, gap 8: "Data Diri" \| "Foto Profil"; active white `#fff` text `#6f3513` (`js/account.js:200-211`, `css/account.css:233-258`) | `edit_profile_dialog.dart` (`_TabBar`) | ok | mapped to `AppColors.softFill`/`primary` |
| A-32 | Data Diri notice & retry | `#arsitaAccountNotice` ("Memuat profil Anda..." / success / error) + `#arsitaAccountRetry` "Muat Ulang" (`js/account.js:258-266, 993-1024`, `css/account.css:618-651`) | `edit_profile_dialog.dart` (`_NoticeBanner`) | ok | |
| A-33 | Data Diri fieldset | Legend "Data Diri" (`14/800 #754721`), 1-col grid gap 14: `Nama dengan Gelar *`, `Nama tanpa Gelar`, `Tanggal Lahir`, `Jenis Kelamin` (Laki-laki/Perempuan), `Email`, `Telepon`, `NIK` + hint (`js/account.js:4-11, 276, 324-329`, `css/account.css:500-538, 1285-1288`) | `edit_profile_dialog.dart` (`_DataPanel`) | ok | server limits win (`api-contract.md:124-134`) |
| A-34 | Data Kepegawaian fieldset | Legend "Data Kepegawaian": `Jabatan`, `NIP`, `Divisi` (searchable), `Status Pegawai` (searchable), `Tipe Pegawai` (searchable) (`js/account.js:12-16, 277, 409-426`) | `edit_profile_dialog.dart` (`_ChoiceSelect`, `_StatusSelect`) | deviation | standard `ArsitaSelectField` dropdowns; copes with empty `options.employee_types` on develop (`api-contract.md:32`) |
| A-35 | SIP fieldset | Legend "SIP", bordered `#a87954` radius 16, only when `requires_sip` (types 1,2,8-17): `Nomor SIP`, `Tanggal Kedaluwarsa`; doctor (type 1) adds "Simpan Nomor SIP" + "Muat Ulang Profil" (`js/account.js:18-22, 278-295, 333-343, 783-871`, `css/account.css:447-498`) | `edit_profile_dialog.dart` (`_SipSection`), `edit_profile_viewmodel.dart` | ok | `POST /v1/profile/sip` honest `503 SIMRS_UNAVAILABLE` outside demo, random D4 in demo |
| A-36 | Sticky footer | "Kembali" (solid brown) + "Simpan Data" (gradient, hidden on Foto Profil tab); `PATCH /v1/me` (`js/account.js:162, 346-352, 1032-1087`, `css/account.css:653-675, 1290-1296`) | `edit_profile_dialog.dart` | ok | `READ_ONLY` keeps form & shows message |
| A-37 | Profile completion reminder | After login, if `employee_type_id` or `gender` missing: "Lengkapi Profil" dialog (`js/account.js:1160-1195`) | `app.dart` / T5 login flow | deviation | T5 owns `app.dart` and login `profile_missing_fields` |
| A-38 | App version on Profil | None in `scan.html` / `js/account.js` | `edit_profile_dialog.dart` (`Versi aplikasi ...`) | deviation | human approved (2026-12-17): bottom of Edit Profil via `package_info_plus: 9.0.1` (D9) |
| A-39 | Foto Profil tab | Card `#fffaf5` radius 16, `96x96` circular preview, copy (max 200 KB), "Unggah / Ambil Selfie", "Simpan Foto", "Batal", "Hapus Foto" (`js/account.js:225-257, 668-738`, `css/account.css:268-328, 598-616`) | `edit_profile_dialog.dart` (`_PhotoPanel`), `profile_photo_picker.dart` | deviation | gender-aware Material icons (`Icons.face_3`/`face_6`); `image_picker: 1.2.1` wired via `pickProfilePhotoBytes` (camera selfie / gallery) |
| A-40 | Photo crop / compression | `#arsitaPhotoCrop` ("Atur Foto Profil", 320x320 circle, zoom slider, "Pakai Foto", JPEG <= 200 KB) (`js/account.js:95-143, 454-666`, `css/account.css:330-434`) | `profile_photo_picker.dart` + `edit_profile_viewmodel.dart` (`stagePhotoDraft`) | deviation | `image_picker` compresses to max `512x512` at quality `78`; `stagePhotoDraft` validates JPEG header + <= 200 KB; no separate cropper package |

## Parity table: Reset PIN (`#popupResetPIN`)

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| A-41 | Dialog frame & title | `.popup-content` warm card, radius 22, padding 14; key icon + "Reset PIN" (`scan.html:8759-8766, 2255-2259`) | `reset_pin_dialog.dart` | ok | `ArsitaDialog(style: ArsitaDialogStyle.plain)` |
| A-42 | Fields & note | `PIN Lama`, `PIN Baru`, `Konfirmasi PIN` (password, numeric); note "PIN harus berupa angka minimal 6 digit" (`scan.html:8768-8785, 2170-2178`) | `reset_pin_dialog.dart` | ok | `ArsitaTextField`; server limits win on `VALIDATION_ERROR` |
| A-43 | Buttons & styling | `#submitResetPIN` "Simpan PIN" (inline `#2563eb` defect in HTML, brown gradient in `account.css`/Edge) + `#closeResetPIN` "Batal" solid `#7a3b12` (`scan.html:8787-8793, 2236-2246`) | `reset_pin_dialog.dart` | deviation | `rules/ui-design.md`: themed `ArsitaButton` (`primary` & `dismiss`), never `#2563eb` |
| A-44 | Validation & submit | Empty ("Oops"), non-digit, < 6, mismatch (`scan.html:10804-10845`), `POST /v1/pin/change` (`api-contract.md:38`) | `reset_pin_viewmodel.dart` | deviation | `rules/ui-design.md`: themed `AccountAlertDialog` + field errors; `OLD_PIN_MISMATCH` stays on form; `PIN_LIMIT` disables submit; success keeps session (`api-contract.md:145`) |

## Parity table: Akses SIMRS (`scan_simrs.html`)

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| A-45 | Landing page shell | Header card (avatar, name, WIB clock, "Kembali") + white card: hero QR icon, "AKSES SIMRS", "Masuk ke SIMRS", description, "Scan QR SIMRS" / "Mulai Scan", "Riwayat akses", status notice, account note, "Muat ulang akses", footer (`scan_simrs.html:19-73`) | `simrs_access_dialog.dart`, `simrs_access_service.dart` | ok | calls `GET /v1/simrs/access/me` in remote mode or `DemoSimrsAccessService` in demo mode |
| A-46 | Camera overlay | `#cameraOverlay` (`scan_simrs.html:74-85`) | `simrs_access_viewmodel.dart` | deviation | scan/inspect API not built: honest pending notice outside demo, random D4 in demo |
| A-47 | Doctor login panel & takeover | `#doctorLoginPanel` + `#doctorTakeoverOverlay` (`scan_simrs.html:58-69, 99`) | `simrs_access_viewmodel.dart` | deviation | not built on API: honest pending notice outside demo |
| A-48 | Riwayat akses dialog | `#simrsHistoryOverlay` (`scan_simrs.html:86-98`) | `simrs_access_viewmodel.dart` | deviation | not built on API: honest pending notice outside demo, random D4 in demo |

## Placeholder table

| Entry point | Today | Target | Owner track |
| --- | --- | --- | --- |
| Akun › Edit Profil | `EditProfileDialog` (`account_overlay.dart`) | Edit Profil with Data Diri, SIP & Foto Profil (`pickProfilePhotoBytes` wired with `image_picker: 1.2.1`) | T4 |
| Akun › Reset PIN | `ResetPinDialog` (`account_overlay.dart`) | Reset PIN form with PIN Lama (`POST /v1/pin/change`) | T4 |
| Akun › Akses SIMRS | `SimrsAccessDialog` (`account_overlay.dart`) | SIMRS landing (`GET /v1/simrs/access/me`) + honest pending states / D4 demo | T4 |
| Bottom nav "Slip Gaji" | `PayslipDialog` (`account_routes.dart`) | Period step + PIN step (`POST /v1/payslip`); preview & PHP link fetch reserved (D5) | T4 |
