# T3 report
Date: 2026-12-17   Branch: track/t3-leave   Base: main (post T5 + kit-v1.1)

## What changed
- `.agents/reboot/02-audit/pengajuan.md`: filled parity checklist and placeholder table before coding, then ticked all rows after implementation.
- `.agents/reboot/05-registry/change-requests.md`: appended `CR-T3-1` for INT to add `LeaveRepository` and update the `'Pengajuan'` expectation in `test/ui/shell/arsita_shell_test.dart` (human-approved keeping `arsita_shell_test.dart` untouched in T3).
- `lib/ui/leave/leave_strings.dart`: created feature strings and `dd MMM yyyy` short-date formatter for chooser, manual info, leave form, validation, history, detail, and cancel confirmation.
- `lib/ui/leave/view_models/leave_viewmodel.dart`: built `LeaveViewModel` managing `LeaveStep` (`chooser`, `manual`, `form`, `history`, `detail`), server-loaded `leaveTypes`, form validation (past start dates allowed, `end >= start`), single-submit double-tap guard (no auto-retry), `CLIENT_TIMEOUT` list reload + warning, `LEAVE_OVERLAP` preserving form inputs, `LEAVE_NOT_PENDING` list reload, `ErrorMessages.forException` error mapping, WIB year filtering, and cancellation.
- `lib/ui/leave/widgets/pengajuan_overlay.dart`, `leave_form_dialog.dart`, `leave_history_dialog.dart`, `leave_detail_dialog.dart`, `leave_badges.dart`: built the full Pengajuan overlay flow with keyboard `viewInsets` padding, kit dialogs/fields/cards/badges, and `>= 48 dp` buttons.
- `lib/routing/feature_routes/leave_routes.dart`: replaced `PlaceholderOverlayScreen('Pengajuan')` with `RouteViewModelHost<LeaveViewModel>` building `PengajuanOverlay` (verified `leaveProvidersDevelopment` & `leaveProvidersRemote` in `leave_providers.dart`).
- `test/ui/leave/leave_viewmodel_test.dart`, `pengajuan_overlay_test.dart`: added unit and widget tests for server types, validation, every error code, double-tap guard, timeout reload, year filter, empty/error states, long reason detail, cancel confirmation flow, `320x568` at `1.3x` text scale with open keyboard, and provider/route wiring.

## Evidence list (every UI element and behaviour traced to its source)
- Chooser (`Pilih Pengajuan`, `Cuti / Izin` `fa-calendar-plus`, `Manual` `fa-clock`, `Batal` replacing `"Cancel"`) — `../Web/client_web/scan.html:L11623-11644, L2191-2230`; `.agents/Design/screenshots/submission-choose.png`; `.agents/rules/ui-design.md:L20`.
- Presensi Manual info dialog (`Presensi Manual`, `fa-headset`, `"Pengajuan presensi manual tidak dilakukan melalui aplikasi ini."`, `"Silakan hubungi Admin SDM untuk pengajuan."`, `Tutup`) — `../Web/client_web/scan.html:L8448-8463, L2076-2168`; `.agents/Design/screenshots/submission-manual.png`.
- Leave form (`Pengajuan Cuti / Izin / Sakit`, `Jenis Pengajuan` from `GET /v1/leave/types`, `Tanggal Mulai` allowing past dates, `Tanggal Selesai` `>= start`, `Alasan Pengajuan`, primary `Ajukan` + secondary `Lihat Riwayat Pengajuan` + `Tutup`) — `../Web/client_web/scan.html:L8466-8511, L8545, L10965-11163`; `../Web/client_web/css/account.css:L681-825, L1298-1333`; `.agents/Design/screenshots/leave-form.png`; `.agents/docs/api-contract.md` (`GET /v1/leave/types`, `POST /v1/leave`); `.agents/plan/05b-leave.md:L13-14`.
- History (`Riwayat Pengajuan`, `Filter Tahun:` `currentYear..2020`, `ArsitaCard` rows `Jenis`, `Mulai`, `Selesai`, `Status` badges `Menunggu Persetujuan` / `Disetujui` / `Ditolak` / `Dibatalkan`, `Detail` button `>= 48 dp`, `Kembali ke Form`, empty states) — `../Web/client_web/scan.html:L8514-8545, L11186-11290`; `../Web/client_web/css/account.css:L1008-1066, L1335-1416`; `.agents/Design/screenshots/leave-history.png`; `.agents/rules/ui-design.md:L18`.
- Detail & cancel (`Detail Pengajuan`, `Jenis`, `Tanggal` `dd MMM yyyy s/d dd MMM yyyy`, `Status`, `Alasan`, `Alasan Ditolak`, `Batalkan Pengajuan` only for `Menunggu`, confirm `"Batalkan Pengajuan?"` / `"Pengajuan yang dibatalkan tidak bisa dikembalikan"` / `"Ya, Batalkan"` / `"Batal"`, `POST /v1/leave/{id}/cancel` deleting on real server or cancelling in demo) — `../Web/client_web/scan.html:L8733-8756, L11295-11393`; `.agents/Design/screenshots/leave-detail.png`, `leave-cancel-confirm.png`; `.agents/docs/api-contract.md` (`POST /v1/leave/{id}/cancel`, `CR-T4-2`); `.agents/reboot/04-tracks/T3-leave.md:L44`.

## Reuse statement
- Reused: `ArsitaDialog`, `ArsitaOverlayPage`, `ArsitaConfirmDialog`, `ArsitaSelectField`, `ArsitaDateField`, `ArsitaTextField`, `StatusBadge.leave`, `LabeledValueRow`, `LeaveTypeStyle`, `AsyncStateBody`, `ArsitaCard`, `ArsitaButton`, `ArsitaToast` (`showArsitaToast`), `LoadingView`, `ErrorView`, `EmptyView`, `AppColors`, `AppText`, `AppSpacing`, `AppRadii`, `AppSizes`, `AppMotion`, `ArsitaTheme`, `AppStrings`, `ErrorMessages`, `RouteViewModelHost`, `LeaveRepository` (`RemoteLeaveRepository`, `DemoLeaveRepository`), `ServerClock`.
- Created in feature folder: `lib/ui/leave/leave_strings.dart`, `lib/ui/leave/view_models/leave_viewmodel.dart`, `lib/ui/leave/widgets/{pengajuan_overlay,leave_form_dialog,leave_history_dialog,leave_detail_dialog,leave_badges}.dart` (Pengajuan-only screens and helpers).
- Kit requests filed: `CR-T3-1` (for INT update of `test/ui/shell/arsita_shell_test.dart`; no kit token/widget CR needed).

## Parity
- `02-audit/pengajuan.md`: 10 rows `ok`, 4 approved deviations (`P-02` `"Batal"` vs `"Cancel"`, `P-08` primary/secondary button hierarchy per `T3.4`, `P-11` `>= 48 dp` `Detail` button per `ui-design.md:L18`, `P-12` `Alasan` shown on detail per `T3.7`), 0 open.

## Verified (commands actually run, with the result line)
- `dart format --output=none --set-exit-if-changed lib test testing`: `Formatted 245 files (0 changed) in 2.15 seconds.`
- `bash tool/check_tokens.sh`: `OK: token guard passed (0 files with baseline violations).`
- `tool/flutterw analyze`: `No issues found! (ran in 2.5s)`
- `tool/flutterw test test/ui/leave/ test/data/repositories/leave/ test/config/demo_leave_repository_test.dart`: `00:04 +38: All tests passed!`
- `tool/flutterw test`: 535 passed, 1 failed (`test/ui/shell/arsita_shell_test.dart`: `'each bottom nav item opens and closes its overlay'` still expects `PlaceholderOverlayScreen('Pengajuan')` -> `'Segera hadir'`, tracked in `CR-T3-1`).

## Not verified / needs a human
- `tool/verify.sh` / APK build (stopped at T3 scope due to expected `arsita_shell_test.dart` failure pending `CR-T3-1` at INT, and human runs `tool/verify.sh` per `COMMON.md`).
- Live test-server end-to-end check on a phone: submit a leave request, see it in history, and cancel it (Gate G3).

## Decisions defaulted (D1–D8) and open questions
- Followed `CR-T4-2` (`POST /v1/leave/{id}/cancel` deletes pending request on the real server): `LeaveViewModel.cancelSelected()` always reloads `LeaveRepository.list()` after cancel or `LEAVE_NOT_PENDING` so both real deletion and `DemoLeaveRepository` `Dibatalkan` status display accurately.
