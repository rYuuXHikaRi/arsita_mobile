# Android 5.0 (API 21) compatibility

## Why the SDK is frozen
Flutter 3.35 and newer use `minSdk 24` by default and reject anything below 23. **3.32.8 is the last line
with API 21.** Current docs (https://docs.flutter.dev/reference/supported-platforms) describe newer
releases, so check that an API exists in 3.32 before using it.

What this costs: no framework or engine fixes, older package versions, and a limit on iOS (`../plan/08-ios.md`).
Revisit if few employees still use Android 5 or 6.

## Build settings
| Setting | Value |
| --- | --- |
| JDK | 17 (Gradle 8.12 does not run on JDK 25) |
| Gradle / Android Gradle Plugin / Kotlin | 8.12 / 8.9.1 / 2.1.0 |
| minSdk / compileSdk / targetSdk | 21 / 36 / 36 |
| NDK | 27.0.12077973 |

## Tested package versions
Built together into a release APK on 2026-12-14: it declares minSdk 21 and passes 16 KB zip alignment.
**Build tested only.** None of these was run on an Android 5.0 device.

| Package | Version | Note |
| --- | --- | --- |
| `provider` | 6.1.6 | |
| `go_router` | 17.0.0 | |
| `http` | 1.7.0 | |
| `uuid` | 4.7.0 | |
| `flutter_secure_storage` | **9.2.4** | pin: 10.x needs API 23 |
| `mobile_scanner` | **7.0.1** | pin: 7.1.0+ pulls camera libraries or declares minSdk for API 23 |
| `geolocator` | 14.0.2 | |
| `image_picker` | 1.2.1 | |
| `url_launcher` | 6.3.2 | |
| `package_info_plus` | **9.0.1** | pin (decision D9, app version on Profil). Android part declares minSdk 19 and needs only the Kotlin stdlib. It was already in `pubspec.lock` through `geolocator_linux`; F0.14a made it a direct dependency. **Not yet built into an APK**: the human runs `tool/verify.sh` |
| `pdfx` | **2.9.2** | pin (phase 6b payslip viewer). **2.10.0 and newer do not compile on Flutter 3.32.8**, see "Rejected" below. Android side is the system `PdfRenderer` only (no native library). Proven on a real phone, API 33, 2026-12-19: opened a fake PDF and rendered one page to PNG in a release build. **Not run on API 21.** |

### Rejected: `pdfx` 2.10.0 and newer, including 2.11.1 (checked 2026-12-19)
Its Android side is fine, but **its Dart code does not compile on Flutter 3.32.8**, so it is not in `pubspec.yaml`.
- Android: only the system `PdfRenderer` plus the Kotlin stdlib and coroutines, `minSdk 16`, no native library.
  `tool/verify.sh` built it into a release APK that declares minSdk 21, passes `zipalign -c -P 16`, and adds no `.so`.
  That build passed only because nothing imported the package, so its Dart code was never compiled.
- Dart: `import 'package:pdfx/pdfx.dart'` fails with `Matrix4.scaleByDouble` and `translateByDouble` missing
  (`lib/src/viewer/interactive_viewer.dart`). They need `vector_math` 2.2 or newer; Flutter 3.32.8 pins 2.1.4.
  Versions 2.10.0, 2.11.0 and 2.11.1 all use them.
- Adopted instead: `pdfx` 2.9.2 (2025-06-13). No such calls, same Android side. A release build of a copy of this app
  (different application id) with a probe that opens a fake one-page PDF and renders it to PNG: minSdk 21, `zipalign -c -P 16`
  passes, all 64-bit `.so` files are 16 KB aligned, and the phone logged `pages=1 pageSize=595.0x842.0 png=16750`.
- Not checked: an API 21 emulator (none installed here) and any phone older than API 33 (the only phone tried is a Xiaomi, Android 13).

### `pdfx` 2.9.2 on Android: what it leaves on the phone (checked 2026-12-19, API 33)
- `PdfDocument.openData` writes the **whole PDF** to `cacheDir/<random>.pdf` and never deletes it. For a payslip that breaks the rule
  "nothing is written except through the user's Save". `MainActivity.kt` therefore has `clearPdfCache`, which deletes those files and
  `cacheDir/pdf_renderer_cache/*`; `PdfxRenderService` calls it before opening and on closing. A probe on the phone showed one `.pdf`
  while the preview was open and none after closing.
- Rendered page PNGs go to `cacheDir/pdf_renderer_cache/`; the Dart side reads and deletes them at once. `pdfx` renders one page at a time,
  so the app draws pages in order, each at most 2048 px wide.
- On a host without PDF support (the test VM) `PdfDocument.openData` fails through an unawaited future; the app asks `hasPdfSupport()` first.
- Native methods added on the existing channel `net.rsupdrsitanala.arsita/device_signals` (no new plugin, no new permission): `setSecureScreen`
  (`FLAG_SECURE`), `savePdf` (`ACTION_CREATE_DOCUMENT`, API 19+, so fine on API 21) and `clearPdfCache`.
- Checked on one phone (Xiaomi, Android 13): the page rendered, a screenshot was blocked while the preview was open and allowed after,
  and the picker saved a file byte for byte equal to the source. **Not checked:** API 21 to 32, a phone with 1 GB RAM, a multi-page PDF,
  an activity recreated while the picker is open (the pending save is lost), and a PDF of the real size.

Pin native plugins exactly (no `^`), and commit `pubspec.lock`. Transitive Android packages can also move:
after any `pub` change run `tool/verify.sh`.

## Bundled data
`assets/data/holidays-id.json` is a byte-for-byte copy of `../Web/client_web/data/holidays-id.json` (national
holidays 2025 to 2027, decision D2). Copy it again, do not edit it, when the web file changes.

## Still to check on a real Android 5.x device
Install and launch, camera scanning, location, secure storage, HTTPS to the API, opening a PDF.
