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

Pin native plugins exactly (no `^`), and commit `pubspec.lock`. Transitive Android packages can also move:
after any `pub` change run `tool/verify.sh`.

## Bundled data
`assets/data/holidays-id.json` is a byte-for-byte copy of `../Web/client_web/data/holidays-id.json` (national
holidays 2025 to 2027, decision D2). Copy it again, do not edit it, when the web file changes.

## Still to check on a real Android 5.x device
Install and launch, camera scanning, location, secure storage, HTTPS to the API, opening a PDF.
