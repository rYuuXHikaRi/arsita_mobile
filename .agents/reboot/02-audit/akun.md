# Audit: akun (web vs app)

Owner track: T4 (see `05-registry/ownership.md`). Reference: `_web-behaviour/akun.md`. Method and templates:
`README.md` in this folder.

Scope filled so far: **Akun menu** (2026-12-17). Edit Profil, Foto Profil, Reset PIN and Akses SIMRS rows are added
when T4.3 and T4.4 start. Decision D4 (changed 2026-12-17): copy the web exactly; actions without an API give a
random success or failure in demo mode. Values below are the phone ones (390 px wide, `css/account.css`
`@media (max-width: 540px)`), which is what the web serves on a phone.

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

## Placeholder table

| Entry point | Today | Target | Owner track |
| --- | --- | --- | --- |
| Akun › Edit Profil | temporary "Segera hadir" dialog (`account_overlay.dart`, `_openNotBuiltYet`) | Edit Profil with Data Diri and Foto Profil tabs (T4.3) | T4 |
| Akun › Reset PIN | same temporary dialog | Reset PIN form with PIN Lama (T4.4) | T4 |
| Akun › Akses SIMRS | same temporary dialog | SIMRS landing, camera, doctor login, riwayat akses (T4.4) | T4 |
| Bottom nav "Slip Gaji" | `PlaceholderOverlayScreen('Slip Gaji')` in `account_routes.dart` | period step, PIN step, preview (T4.6) | T4 |
