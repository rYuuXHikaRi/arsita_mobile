# T5 report
Date: 2026-12-17   Branch: track/t5-login-shell   Base: kit-v1

## What changed
- `.agents/reboot/02-audit/login.md`, `shell.md`: filled parity checklists and placeholder table before coding, then updated status after implementation.
- `.agents/reboot/05-registry/change-requests.md`: appended `CR-T5-1` for exact login/shell kit tokens (`r30`, `s22`, `100`/`366`/`30`/`12` sizes, `36/w700` badge & `16/w700` prompt text styles, translucent login/header colours, header & nav shadows).
- `lib/ui/login/login_strings.dart`: created feature strings for login, session restore, and root app config.
- `lib/ui/login/view_models/login_viewmodel.dart`: migrated all API/network error copy to `ErrorMessages.forException` / `ErrorMessages.forCode` / `ErrorMessages.generic` and `LoginStrings`; `PIN_LIMIT` countdown ticks down every second and clears when the lockout ends.
- `lib/ui/login/widgets/login_screen.dart`: aligned logo (`100`), card, badge, subtitle (`AppText.bodyLarge`), prompt, vertical `#loaderCard` (`30x30` spinner with `AppColors.spinnerTrack` + `AppColors.loginLoader` and `Memproses...` below), and `_LoginErrorCard`; migrated all colours, radii, spacing, and strings to tokens (`TODO(kit-request CR-T5-1)` where exact kit tokens await `CR-T5-1`).
- `lib/ui/shell/shell_strings.dart`: created feature strings for shell header, bottom nav, and placeholder label.
- `lib/ui/shell/arsita_shell.dart`: moved `ServerClock` watching into `_ShellHeader` so 1s clock ticks and HTTP `Date` syncs never rebuild `child` or `_ShellBottomNav`; added `minHeight: AppSizes.headerHeight`, `Alignment.topCenter` header background, leading `👤` trim (`rapikanHeaderUser`), moved `WIB` badge inside the `.header-meta-line` pill, exposed `Semantics(selected: isActive)` on nav buttons using `GoRouter.maybeOf(context)?.state.matchedLocation`, and migrated all tokens/motion/strings (`AppMotion.of(context, AppMotion.quick)`).
- `lib/ui/shell/placeholder_overlay_screen.dart`: migrated `'Segera hadir'` literal to `ShellStrings.placeholderMessage`.
- `lib/routing/feature_routes/auth_routes.dart`, `lib/app.dart`: migrated `'Memeriksa sesi...'`, `'ARSITA'`, and `'Konfigurasi server tidak valid.'` to `LoginStrings`.
- `test/ui/login/login_viewmodel_test.dart`, `login_screen_test.dart`, `test/ui/shell/arsita_shell_test.dart`: updated error-copy assertions to `ErrorMessages`, added `PIN_LIMIT` countdown & disabled-keypad tests, loading-state test, `360x640` at `1.3x` text scale test on `LoginScreen`, fake `ServerClock` tick test proving `child` does not rebuild, `👤`/blank `userName` fallback test, and bottom-nav order/button semantics test.

## Evidence list (every UI element and behaviour traced to its source)
- Login background, logo (`100px`), card (`320px` + `22px` pad, `30px` radius), badge (`ARSITA`, `#8B5E3C -> #A47148`, `2.5px` spacing), subtitle (`14px` `#555`), prompt (`Masukkan PIN`, `#222`), `#pinDisplay` (`48px`), vertical `#loaderCard` (`30x30` `#f3f3f3`/`#2563eb` + `Memproses...`), 3x4 keypad — `../Web/client_web/index.html:L16-213`.
- Platform gate omitted; plain dimmed surface replaces `backdrop-filter: blur(10px)`; semantic `PinKeypad` >= `48 dp`; minimum `11 sp` text — `.agents/rules/ui-design.md:L15-23`.
- 6-digit PIN auto-submit, `Login Berhasil — Selamat datang` toast, `INVALID_PIN` clears dots, `PIN_LIMIT` countdown, `DEVICE_MISMATCH` device ID guidance — `../Web/client_web/js/app.js:L91-135`; `.agents/docs/api-contract.md` ("Endpoints", "Error codes"); `.agents/plan/03b-sign-in.md:L28-35`.
- Header bar (`60px`, `0 10px` pad, `bg-arsita.jpg` top + `#793b02` multiply), avatar circle (`48px`, `AppSizes.avatar`, cream ring, `#9b5a2d` border, icon only per T5 track spec), user name (`16.5px/w900`, `👤` trim, `'User'` fallback), `.header-meta-line` pill containing clock icon + WIB time (`Senin, 14 Desember 2026 | 08.12.00`) + `WIB` badge — `../Web/client_web/scan.html:L351-536, L664-674, L8135-8154, L10732-10756, L14523-14553`; `.agents/Design/screenshots/home-ready.png`.
- Bottom nav (`55px`, `bg-arsita.jpg` center + `#793b02` multiply, `1px #ddd` top border, 5 items `Riwayat` `fa-calendar-days`, `Jadwal` `fa-calendar-check`, `Akun` `fa-circle-user`, `Pengajuan` `fa-file-pen`, `Slip Gaji` `fa-file-invoice-dollar`, press scale `0.95`, routes opening overlays) — `../Web/client_web/scan.html:L1214-1267, L8815-8840, L11600-11697`.
- Session restore (`/restoring`), expiry reminder (`isExpiringSoon`), offline notice (`isOfflineNotice`) — `.agents/plan/03b-sign-in.md:L21, L26`; `lib/data/repositories/session/remote_session_repository.dart`; `lib/ui/home/widgets/home_screen.dart:L121-138` (read-only, T1-owned).

## Reuse statement
- Reused: `PinKeypad`, `PinDots`, `ArsitaCard`, `ArsitaToast` (`showArsitaToast`), `ArsitaDialog`, `LoadingView`, `ErrorView`, `EmptyView`, `DemoBanner`, `AppColors`, `AppText`, `AppSpacing`, `AppRadii`, `AppSizes`, `AppMotion`, `ArsitaTheme`, `ErrorMessages`, `WibTime` (`ServerClock`).
- Created in feature folder: `lib/ui/login/login_strings.dart` (login/app strings only), `lib/ui/shell/shell_strings.dart` (shell/placeholder strings only).
- Kit requests filed: `CR-T5-1` in `.agents/reboot/05-registry/change-requests.md`.

## Parity
- `02-audit/login.md`: 14 rows `ok` (of which 5 carry `TODO CR-T5-1` for exact kit tokens), 2 deviations (`L-01` platform gate omitted per `ui-design.md:L22`; `L-15` `profile_missing_fields` in F0-owned `auth_dto.dart` noted), 0 open.
- `02-audit/shell.md`: 10 rows `ok` (of which 4 carry `TODO CR-T5-1` for exact kit tokens), 0 open (`S-05` `11 sp` clock/WIB floor is an approved deviation per `ui-design.md:L18`).

## Verified (commands actually run, with the result line)
- `dart format --output=none --set-exit-if-changed lib test testing`: `Formatted 177 files (0 changed) in 8.25 seconds.`
- `bash tool/check_tokens.sh`: `OK: token guard passed (8 files with baseline violations).` (`0` violations in `lib/ui/login/**` and `lib/ui/shell/**`)
- `tool/flutterw analyze`: `No issues found! (ran in 11.5s)`
- `tool/flutterw test`: `01:17 +409: All tests passed!`
- `tool/verify.sh` (run by human): `OK: /home/ryuumasuta/arsita-wt/s4/build/app/outputs/flutter-apk/app-release.apk supports Android API 21+, declares INTERNET, and passed all checks.`

## Not verified / needs a human
- Side-by-side comparison of Login and Shell header/bottom nav on a physical phone against the web (Gate G3).
- Gatekeeper review of `CR-T5-1` in `.agents/reboot/05-registry/change-requests.md`.

## Decisions defaulted (D1–D8) and open questions
- D1, D6, D8 followed (`Flutter 3.32.8` / API 21, light theme only, `scan.html` wins over screenshots/Design docs where they differ).
- Note (`CR-T4-2`): `LoginResponseDto` (`lib/data/services/api/models/auth_dto.dart`, F0-owned) does not currently parse `profile_missing_fields` from `POST /v1/login`; left untouched per ownership rules.
