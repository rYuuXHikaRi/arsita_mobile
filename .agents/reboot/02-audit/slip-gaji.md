# Audit: slip-gaji (web vs app)

Owner track: T4 (see `05-registry/ownership.md`). Reference: `_web-behaviour/slip-gaji.md`, `scan.html` (period
step 8551–8614, PIN step 8617–8650, preview 8654–8730, JS 11651–12751). Method: `02-audit/README.md`.

Scope per Decision **D5** (revised 2026-12-17): build **only** the period step and the PIN step now. Keep the link
fetch and the PDF preview **reserved** (a repository method returning the `POST /v1/payslip` answer and a clearly
marked place for the fetch, with no call to the PHP host, no PDF viewer, no new package).

## Parity table

Status: `ok` matches the web, `deviation` is allowed by a rule or a decision, `gap` is still wrong.

| Id | Property | Web value (source) | App value now (file:line) | Status | Fix / reason |
| --- | --- | --- | --- | --- | --- |
| S-01 | Entry point from bottom nav | `#navSlip` opens `#popupSlipgaji` (`scan.html:11651-11697`) | `account_routes.dart:20-32` (`PayslipDialog`) | ok | |
| S-02 | Period dialog frame | `90%` max 430 on phone, padding 17, radius 20, gradient `#fff`–`#fff9f3` (`scan.html:5206-5219, 7143-7147`) | `payslip_dialog.dart` (`ArsitaDialog(style: ArsitaDialogStyle.plain)`) | ok | |
| S-03 | Scrim | `rgba(35,20,12,.68)`, backdrop blur 3 px (`scan.html:5200-5204`) | `AppColors.scrim` (`account_routes.dart`) | deviation | `rules/ui-design.md`: no `BackdropFilter` on old GPUs |
| S-04 | Period title & subtitle | Icon tile `fa-file-invoice-dollar` + "Slip Gaji" 20/900 `#5a2d12`; subtitle "Pilih periode slip gaji yang ingin diunduh" 9.5/700 `#9a7256` (`scan.html:8554-8562, 5230-5237, 5425-5455`) | `payslip_dialog.dart` (`_StepIconBadge` + `AppText.caption`) | deviation | `rules/ui-design.md`: subtitle >= 11 sp (`AppText.caption`) |
| S-05 | NIP field (read-only) | Label `fa-id-card` + "NIP"; `#nipkar` readonly from token (`scan.html:8566-8575, 5463-5484`) | `payslip_dialog.dart` (`ArsitaTextField(enabled: false)`) | ok | read-only from `ProfileRepository.profile?.nip` |
| S-06 | Period selector (Bulan & Tahun) | Label `fa-calendar` + "Bulan & Tahun"; `#slipBulan` / `#slipTahun`, default current month/year (`scan.html:8577-8601, 11699-11747`) | `payslip_dialog.dart` + `PeriodPickerDialog.show` | deviation | `T4-account-payslip.md` + human approval: selector button opens `PeriodPickerDialog` |
| S-07 | Period actions | "Lihat Slip Gaji" (`fa-eye`, gradient, 44 high) and "Tutup" (`#f3e9df`, 38 high) (`scan.html:8605-8612, 5356-5401`) | `payslip_dialog.dart` (`ArsitaButton`) | deviation | `rules/ui-design.md`: >= 48 dp touch target |
| S-08 | Empty period validation | Warning "Pilih Periode" (`scan.html:12685-12692`) | `payslip_viewmodel.dart` defaults to current WIB month/year | ok | always valid period |
| S-09 | PIN step header & info | `fa-lock` + "Masukkan PIN"; `"Masukkan PIN untuk melihat slip gaji <Bulan> <Tahun>"` (`scan.html:8617-8627, 12698-12699`) | `payslip_dialog.dart` (`_PinStepBody`) | ok | |
| S-10 | PIN input | `#slipPin` password numeric field, max 72, "Lanjutkan" + "Kembali" (`scan.html:8630-8648`) | `payslip_dialog.dart` (`PinKeypad` + `PinDots`, 6 digits) | deviation | `T4-account-payslip.md` + `rules/ui-design.md`: `PinKeypad` + `PinDots` (6 digits), clears on every attempt & close |
| S-11 | Request & reserved link | `POST payroll/slip_ticket` `{periode, pin}` -> signed URL, then `#popupSlipPreview` (`scan.html:12596-12627, 8654-8730`) | `payslip_repository.dart`, `payslip_viewmodel.dart` | deviation | D5: `POST /v1/payslip` via `PayslipRepository`; link fetch & PDF preview reserved (no PHP host call, no PDF viewer); handles `SLIP_SCHEMA_PENDING`, `SLIP_UNAVAILABLE`, `PAYROLL_PENDING`, `NIP_MISSING`, `SLIP_NOT_VERIFIED`, `SLIP_TYPE_UNSUPPORTED`, `READ_ONLY`, `PIN_LIMIT`, `INVALID_PIN` (stays on PIN dialog, clears dots, does not sign out) |
| S-12 | Sub-11 sp text & < 48 dp buttons | Subtitle 9.5 px, "Tutup" 38 px (`_web-behaviour/slip-gaji.md:85`) | `AppText.caption` + `AppSizes.minTouchTarget` | deviation | `rules/ui-design.md`: minimum 11 sp & 48 dp |
| S-13 | 320x568 at text scale 1.3 | not specified | `test/ui/payslip/payslip_dialog_test.dart` | ok | verified no overflow |

## Placeholder table

| Entry point | Today | Target | Owner track |
| --- | --- | --- | --- |
| Bottom nav "Slip Gaji" | `PayslipDialog` (`account_routes.dart:24`) | Period step (`NIP` read-only + `PeriodPickerDialog`) -> PIN step (`PinKeypad`, `POST /v1/payslip`); preview & PHP link fetch reserved per D5 | T4 |
