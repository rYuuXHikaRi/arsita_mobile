# Web behaviour: Fullscreen QR Scanner & Scan Result (`scan.html`, `js/scan.js`)

Source method: measured in Microsoft Edge 159.0.4402.55 headless at `390x844` (`mobile: true`, `deviceScaleFactor: 3`) via CDP `getComputedStyle()` / `getBoundingClientRect()`, verified against CSS/JS source and `.agents/Design/screenshots/home-camera*.png`.

## Element order (`scan.html:L8156-8233`)

When active, `#scannerCameraWrap.scan-fullscreen-active` covers the entire viewport (`position: fixed; inset: 0; z-index: 5000`, `scan.html:L6243-6262`) and locks body scroll (`body.arsita-scanner-fullscreen`, `L6505-6508`). Visual children in stack order:
1. `<video id="preview" playsinline muted>` (`L8157`): fullscreen `object-fit: cover` (`L6264-6273`), with top/bottom dark vignette gradient `::after` (`L6283-6296`).
2. `.scan-transition-barcode` (`L8161-8165`): `0.92s` opening animation (dark backdrop + glassmorphic QR icon box `112x112px` scaling away before frame/HUD reveal at `0.50s–0.54s`, `L7257-7384`).
3. `.scan-fullscreen-top` (`L8200-8208`): floating pill card at top (`pointer-events: none`):
   - Icon box (`fa-qrcode`)
   - Bold title: `Arahkan ke barcode presensi`
   - Subtitle: `Posisikan barcode di dalam bingkai`
4. `.scan-frame` (`L8221-8227`): centered square viewfinder with 4 white corner L-brackets (`.scan-corner-tl/tr/bl/br`) and animated horizontal laser `.scan-line` (`2s ease-in-out infinite alternate`, `L6437-6454`). *(Note: `.scan-guide-animate` at `L8210-8218` is forced hidden by `display: none !important` at `L7249-7251`.)*
5. `#scanFullscreenBack` (`L8194-8197`): centered pill button above bottom hint: `<i class="fa-solid fa-arrow-left">` + `<span>Kembali</span>`.
6. `.scan-fullscreen-bottom` (`L8229-8232`): bottom dark pill (`pointer-events: none`): `<i class="fa-solid fa-camera">` + `<span>Pastikan barcode terlihat jelas dan tidak terpotong</span>`.
7. `#scanSubmitFeedback` (`L8169-8191`): centered modal card over dimmed scrim (`z-index: 30`), shown when QR is read / submitting / result arrives:
   - `.scan-submit-feedback-icon`: spinner ring + main icon (`fa-paper-plane` -> `fa-circle-check` / `fa-location-dot` / `fa-mobile-screen` / `fa-circle-exclamation`)
   - `#scanSubmitFeedbackTitle`
   - `#scanSubmitFeedbackText`
   - `.scan-submit-progress` (indeterminate bar, shown only in `.is-processing`, `L7824-7827`)
   - `.scan-submit-progress-dots` (3 pulsing dots, shown only in `.is-processing`, `L7824-7827`)

## States, transitions, and copy

1. **Opening camera (`Mulai Scan` / `Scan Lagi` clicked)** (`scan.html:L14769-15050`, `js/scan.js:L674-738`):
   - Guards: ignored if `scanRetryCooldownUntil > Date.now()` (`js/scan.js:L675`) or `btnScan` is `.scan-complete` (`scan.html:L14774-14781`).
   - Checks `navigator.mediaDevices.getUserMedia` and `QrScanner` (`js/scan.js:L687-693`), starts `new QrScanner(video, res => onScanned(res))` (`L701-702`).
   - Sets `#status` = `"Arahkan kamera ke QR presensi"`, `#btnScan` = `"Stop Scan"` (`L704-705`), opens fullscreen overlay (`L14799-14805`).
   - Camera permission/init failure (`L707-737`): stops tracks, sets `#status` = `"Kamera ditolak atau tidak tersedia"`, plays `sounds/error.mp3` (non-iOS), shows error toast `"Kamera ditolak atau tidak tersedia"`, sets `#btnScan` = `"Scan Lagi"`.
2. **Manual cancel / back (`#scanFullscreenBack` or Stop)** (`scan.html:L14894-14940`, `js/scan.js:L741-778`):
   - Stops `QrScanner` and all `MediaStream` video tracks, closes fullscreen overlay, sets `#status` = `"Scan dihentikan"`, `#btnScan` underlying text `"Mulai Scan"` with class `.scan-retry` (visual `"Scan Lagi"`, `L16736-16745`).
3. **QR decoded (`onScanned(data)`)** (`js/scan.js:L821-965`):
   - Guarded by `isProcessing` lock (`L822-824`).
   - Stops scanner immediately (`L835`), vibrates `60 ms` (`L841-843`), shows processing feedback (`#scanSubmitFeedback.show.is-processing`: title `"Mengirim presensi..."`, text `"Mohon tunggu, data sedang diproses"`, `scan.html:L16053-16103`).
   - Extracts `token`: `new URL(data).searchParams.get("token") || data` (`js/scan.js:L847-851`).
   - Reads GPS (`getLocationSafe()`, `js/scan.js:L1080-1112`), **capped at `5000 ms` timeout** by inline wrapper (`scan.html:L8866-8920`, overriding `10000 ms` in `scan.js:L1107`), `enableHighAccuracy: true`, `maximumAge: 0`. `provider` = `accuracy <= 50 ? "gps" : "network"`.
4. **Geolocation failure** (`js/scan.js:L857-873`, `scan.html:L16176-16190, L16290-16482`):
   - Feedback card switches to `.is-error.is-gps-error`: title `"Lokasi tidak ditemukan"`, text `"Mohon aktifkan lokasi/GPS Anda dan pastikan izin lokasi diberikan, lalu tekan Scan Lagi."` (sticky in feedback / status).
   - Plays `sounds/error.mp3` once (`L865`), shows error toast (`L867`), closes fullscreen (`300 ms` after status update, `scan.html:L15098-15103`), sets `.scan-retry` (`"Scan Lagi"`).
5. **Submit `POST attendance/scan`** (`js/scan.js:L877-965`):
   - Sends `{ token, scan_id (32-hex random), lat, lng, accuracy, timestamp (unix s), provider }`. (Note: Rust API expects `is_mock: false` and UUID `scan_id` without `timestamp`, `.agents/docs/api-contract.md:L46-47`.)
   - **Cooldown (`code === "SCAN_COOLDOWN"` and `retry_after_seconds > 0`)** (`js/scan.js:L908-929`, `L780-818`): closes fullscreen immediately, shows info toast `"Scan terlalu cepat. Tunggu hitung mundur selesai."`, disables `#btnScan` with countdown `"Scan Lagi (<N> dtk)"` and `#status` = `"Tunggu <N> detik sebelum bisa absen lagi."`. When countdown hits 0, re-enables button (`"Scan Lagi"` or `"Presensi Lengkap"`) and shows info toast `"Jeda selesai. Silakan scan kembali."`.
   - **Success (`res.status === true`)** (`js/scan.js:L914-956`, `scan.html:L16105-16140`): after `400 ms`, updates `#status` = `res.message || "Presensi berhasil"`, plays `sounds/success.mp3` once, shows success toast, shows `.is-success` card (`"Presensi berhasil"`, auto-hides after `1150 ms`), closes fullscreen after `300 ms`. Calls `loadAttendanceToday()`. If both masuk & pulang present, marks `"Presensi Lengkap"`; otherwise reloads page after `2000 ms` (`L953-955`).
   - **Other API error (`res.status === false`)**: after `400 ms`, updates `#status` = `res.message || "Presensi gagal"`, plays `sounds/error.mp3` once, shows error toast, shows `.is-error` card (auto-hides after `1700 ms` unless `"Device tidak sah"`, which is sticky, `scan.html:L16238-16245`), closes fullscreen, resets button to `.scan-retry` (`"Scan Lagi"`).

## Computed styles at 390x844 (measured in Edge 159 + CSS cascade)

| Element | Computed style & box at 390x844 | Source |
| --- | --- | --- |
| `#scannerCameraWrap` (idle) | `display: none !important` (`0 x 0 px`) | `scan.html:L6238-6241` |
| `#scannerCameraWrap.scan-fullscreen-active` | `390 x 844 px`; `position: fixed; inset: 0; background: #080808; z-index: 5000 !important` | `scan.html:L6243-6262` |
| `.scan-fullscreen-top` | `358 x 60 px`; `top: calc(18px + safe-area-top) !important`; `padding: 10px 13px`; `gap: 10px`; `border-radius: 17px`; `background: rgba(20,14,10,.72)`; `border: 1px solid rgba(255,255,255,.16)`; `backdrop-filter: blur(9px)`; `box-shadow: 0 8px 24px rgba(0,0,0,.22)` | `scan.html:L6303-6332, L6618-6620` |
| `.scan-fullscreen-top-icon` | `38 x 38 px`, `border-radius: 12px`, `background: rgba(255,255,255,.14)`, `font-size: 17px`, `color: #fff` | `scan.html:L6334-6347` |
| `.scan-fullscreen-top b` / `small` | `b`: `13px`, `900`, `#fff`; `small`: `9px`, `700`, `rgba(255,255,255,.78)` | `scan.html:L6349-6364` |
| `.scan-frame` (active) | `282.8 x 282.8 px` (`min(72vw, 340px)` + `1px` border each side); centered; `border: 1px solid rgba(255,255,255,.34) !important`; `border-radius: 26px !important`; `box-shadow: 0 0 0 9999px rgba(0,0,0,.18), inset 0 0 24px rgba(0,0,0,.08)` | `scan.html:L6367-6389` |
| `.scan-corner` | `46 x 46 px` (`42px` + `4px` border), `4px solid #fff`, `border-radius: 22px` on outer corner | `scan.html:L6395-6434` |
| `.scan-line` | `width: 84%; height: 2px; border-radius: 999px; background: rgba(255,255,255,.92)` | `scan.html:L6437-6454` |
| `.scan-fullscreen-back` | **`390 x 40 px`** (`css/style.css:L23` `button { width: 100% }` widens it to `100%` without `max-width`); `bottom: calc(72px + safe-area-bottom) !important`; `padding: 0 12px !important; border-radius: 999px !important; background: rgba(20,14,10,.80) !important; border: 1px solid rgba(255,255,255,.18) !important; font-size: 11px; font-weight: 900; color: #fff` (in native app, pill width >= 132 dp, height >= 48 dp) | `scan.html:L6531-6563, L6599-6611`, `css/style.css:L22-29` |
| `.scan-fullscreen-bottom` | `350 x 30.8 px`; `bottom: calc(22px + safe-area-bottom) !important`; `padding: 9px 12px; gap: 7px; border-radius: 999px; background: rgba(20,14,10,.65); border: 1px solid rgba(255,255,255,.13); font-size: 9px; font-weight: 750; color: rgba(255,255,255,.88)` | `scan.html:L6466-6497, L6623-6625` |
| `.scan-submit-feedback-card` | `330 x 93.8 px`; `padding: 16px 18px; gap: 14px; border-radius: 23px; background: rgba(25,18,13,.88); border: 1px solid rgba(255,255,255,.15); box-shadow: 0 18px 45px rgba(0,0,0,.28)` | `scan.html:L7473-7502` |
| `.scan-submit-feedback-icon` | `54 x 54 px` (`52px` + `1px` border), `border-radius: 17px`, `font-size: 18px`; success green `rgba(34,197,94,.20)`, error red `rgba(239,68,68,.20)`, gps amber `rgba(245,158,11,.22)` | `scan.html:L7509-7526, L7578-7839` |
| `.scan-submit-feedback-copy` | `strong`: `14px`, `900`, `#fff`; `small`: `10px`, `700`, `rgba(255,255,255,.74)` | `scan.html:L7556-7575` |

## Defects & API / UI-rule notes

- Sub-11sp text (`9px` in `.scan-fullscreen-top small` & `.scan-fullscreen-bottom`, `10px` in `.scan-submit-feedback-copy small`), `40px` back button height (< 48 dp), and `backdrop-filter` blur must be adjusted per `.agents/rules/ui-design.md`.
- Sounds (`sounds/success.mp3`, `sounds/error.mp3`): Decision D3 defaults to haptic + system sound only unless an audio package is approved.
- Anti-fake-GPS gate (Decision D7): native app adds `is_mock` integrity check before submitting `POST /v1/attendance/scan` (`.agents/docs/api-contract.md:L46-47`).
- Rust API also returns `MIN_WORK` (409), `OUTSIDE_RADIUS` (403), `GPS_BLOCKED` (403), `INVALID_QR` (403), `QR_USED`/`QR_INACTIVE` (409), `DEVICE_MISMATCH` (403) — see `.agents/docs/api-contract.md:L68-87`.
