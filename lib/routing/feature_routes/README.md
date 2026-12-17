# Feature routes

`router.dart` builds the `GoRouter` and owns only the redirect (integrity gate first, then session) and the
error page. Every page comes from one file per feature in this folder, so each track edits its own file.

| File | Function | Returns | Owner |
|---|---|---|---|
| `auth_routes.dart` | `authRoutes()` | `/restoring`, `/login` (full pages) | Login and shell |
| `home_routes.dart` | `gateRoutes()` | `/checking`, `/blocked` (full pages) | Home and scan |
| `home_routes.dart` | `homeRoute(enableDebugRoutes:, overlays:)` | `/` with `scan`, `location-check` and the given overlays as children | Home and scan |
| `records_routes.dart` | `recordsOverlayRoutes()` | `riwayat`, `jadwal` popups | Riwayat and Jadwal |
| `leave_routes.dart` | `leaveOverlayRoutes()` | `pengajuan` popup | Pengajuan |
| `account_routes.dart` | `accountOverlayRoutes()` | `akun`, `slip-gaji` popups | Akun and Slip Gaji |

## How popups nest under home

A popup (Riwayat, Jadwal, Akun, Pengajuan, Slip Gaji) is a child route of `/`, so home stays visible behind
it. A child path is relative (`Routes.riwayatRelative`, no leading slash) and the full path is
`Routes.riwayat`. `router.dart` collects the popup lists and hands them to `homeRoute(overlays: ...)`.

Build the page with `ArsitaOverlayPage.build(key: state.pageKey, child: ...)` and put an `ArsitaDialog` in the
child. Because the popup is a route, the redirect covers it: if the integrity gate closes, the user is sent to
`/blocked` and the popup goes away.

## View models

Create a route-scoped view model with `RouteViewModelHost` (`lib/routing/route_helpers.dart`). It builds the
view model once, keeps it across router rebuilds and leaves disposal to the screen. Do not provide view
models globally.

## Rules

- Add a path constant to `Routes` (all constants are already declared there) instead of writing a string.
- Replace a placeholder inside your own file. Do not edit `router.dart` or another feature's file.
- Providers have the same split in `lib/config/feature_providers/`.
