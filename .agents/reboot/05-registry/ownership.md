# Ownership map

One owner per path. If a path is not listed, it belongs to F0 until the integrator assigns it.
"Reads" means the track may import and use it but never edit it.

## F0 Foundation (runs alone, before T1–T5)

- `lib/ui/core/**` (tokens, theme, widgets, strings)
- `lib/routing/router.dart`, `lib/routing/routes.dart`, `lib/routing/feature_routes/*` (creates the stubs)
- `lib/config/dependencies.dart`, `lib/config/feature_providers/*` (creates the stubs), `lib/config/app_config.dart`
- Shared data layer used by two or more tracks:
  `lib/data/services/api/**`, `lib/data/repositories/leave/**`, `lib/data/repositories/profile/**`,
  additive extensions to `lib/data/repositories/attendance/**` (month history and summary),
  `lib/domain/models/**` for those, and the fakes in `testing/fakes/**`, `testing/fixtures/**`
- `tool/verify.sh`, `tool/check_tokens.sh`, `pubspec.yaml`, `assets/**`
- `test/ui/core/**`, `test/routing/**`, `test/data/**` for the above
- `.agents/reboot/03-kit/**`, `.agents/reboot/05-registry/components.md`

## T1 Home and scan

- `lib/ui/home/**`, `lib/ui/scan/**`, `lib/ui/location_check/**`, `lib/ui/location_gate/**`
- `lib/domain/use_cases/submit_attendance_use_case.dart`, `check_location_use_case.dart`,
  `verify_integrity_use_case.dart`
- `lib/data/services/qr_capture/**`, `lib/data/services/location_service.dart`,
  `lib/data/services/device_signals_service.dart`, `lib/data/repositories/location/**`,
  `lib/data/repositories/integrity/**`, `android/app/src/main/**` (the MethodChannel)
- `lib/routing/feature_routes/home_routes.dart`, `lib/config/feature_providers/home_providers.dart`
- `test/ui/home/**`, `test/ui/scan/**`, `test/ui/location_*/**`, `test/domain/**`, matching service tests
- `.agents/reboot/02-audit/home.md`, `scan.md`

## T2 Riwayat and Jadwal

- `lib/ui/records/**` (sub-folders `riwayat/`, `jadwal/`)
- `lib/data/repositories/schedule/**`, `lib/data/repositories/holiday/**` (if D2 is yes)
- `lib/domain/use_cases/build_attendance_month_use_case.dart`
- `lib/routing/feature_routes/records_routes.dart`, `lib/config/feature_providers/records_providers.dart`
- `test/ui/records/**`, `test/domain/use_cases/build_attendance_month_use_case_test.dart`
- `.agents/reboot/02-audit/riwayat.md`, `jadwal.md`

## T3 Pengajuan (leave and manual attendance)

- `lib/ui/leave/**`
- `lib/routing/feature_routes/leave_routes.dart`, `lib/config/feature_providers/leave_providers.dart`
- `test/ui/leave/**`
- `.agents/reboot/02-audit/pengajuan.md`
- Reads `LeaveRepository` (built by F0)

## T4 Akun and Slip Gaji

- `lib/ui/account/**`, `lib/ui/payslip/**`
- `lib/data/repositories/payslip/**`, and the single new file `lib/data/services/api/models/payslip_dto.dart`
  (the only file a track may add inside the frozen API folder)
- `lib/routing/feature_routes/account_routes.dart`, `lib/config/feature_providers/account_providers.dart`
- `test/ui/account/**`, `test/ui/payslip/**`, `test/data/repositories/payslip/**`
- `.agents/reboot/02-audit/akun.md`, `slip-gaji.md`
- Reads `ProfileRepository` and `SessionRepository`

## T5 Login and shell

- `lib/ui/login/**`, `lib/ui/shell/**`
- `lib/data/repositories/session/**`, `lib/data/services/secure_store.dart`,
  `lib/data/services/device_id_service.dart`
- `lib/app.dart`
- `lib/routing/feature_routes/auth_routes.dart`, `lib/config/feature_providers/auth_providers.dart`
- `test/ui/login/**`, `test/ui/shell/**`, `test/data/repositories/session/**`, `test/app_test.dart`
- `.agents/reboot/02-audit/login.md`, `shell.md`

## Research tracks

- R1: `.agents/reboot/01-research/R1-*.md`
- R2: `.agents/reboot/01-research/R2-*.md`
- R3: `.agents/reboot/01-research/R3-*.md`, `.agents/reboot/02-audit/_web-behaviour/*.md`

## INT Integration (one session, after all merges)

Any path, but only to apply accepted change requests and the INT tasks in `04-tracks/INT-integration.md`.

## Never edited by a track (after G2)

`lib/ui/core/**`, `lib/ui/core/themes/**`, `lib/routing/router.dart`, `lib/config/dependencies.dart`,
`lib/data/services/api/**`, `pubspec.yaml`, `pubspec.lock`, `tool/**`, `assets/**`, `testing/fakes/**`
(a track may **add** its own fake under `testing/fakes/<feature>_*.dart` for a repository it owns).

## Leases (granted by the main session, removed when the work is merged)

- 2026-12-17, CR-T4-5: the Akun track (T4) may add and edit, for Akses SIMRS (`GET /v1/simrs/access/me`):
  `lib/data/repositories/simrs/**`, `lib/data/services/api/models/simrs_dto.dart` (the second file a track may add
  inside the frozen API folder, after `payslip_dto.dart`), `lib/domain/models/simrs_access.dart`,
  `test/data/repositories/simrs/**` and `testing/fakes/fake_simrs_repository.dart`. Wiring goes in the existing
  `account_providers.dart`. Ends when T4's SIMRS work is merged.
- 2026-12-17, CR-T4-4: `pubspec.yaml` and `pubspec.lock` got `image_picker: 1.2.1` from the main session. T4 does not
  edit them. A Foto Profil that needs a permission in `AndroidManifest.xml` is a change request.
