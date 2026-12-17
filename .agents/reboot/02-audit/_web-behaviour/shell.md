# Web behaviour: App Shell, Header & Bottom Navigation (`scan.html`)

Source method: measured in Microsoft Edge 159.0.4402.55 headless at `390x844` (`mobile: true`, `deviceScaleFactor: 3`) via CDP `getComputedStyle()` / `getBoundingClientRect()` and verified against CSS/JS source.

## Element order (`scan.html:L8134-8154, L8815-8840`)

1. **Fixed top header bar** (`.header-bar`, `scan.html:L8135-8154`):
   - `.header-left.header-modern-clean` (`L8136-8153`):
     1. `.header-profile-icon` (`L8137-8140`): `<i class="fa-solid fa-user" id="headerUserIcon">` + `<img id="headerUserPhoto" alt="" hidden>` (mutually exclusive: `img` shown on load, `i` shown when hidden/error, `js/account.js:L428-441`).
     2. `.header-profile-copy` (`L8142-8152`):
        - `.header-name-line` > `<span class="header-user" id="headerUser">User</span>` (`L8143-8145`)
        - `.header-meta-line` (`L8147-8151`): `<i class="fa-regular fa-clock">` + `<span class="header-time" id="headerTime">--, -- ---- ---- | --:--:--</span>` + `<span class="header-wib-badge">WIB</span>`
2. **Main scroll container** (`.container`, `scan.html:L8134-8282`): sits between fixed header (`height: 60px`) and fixed bottom nav (`height: 55px`).
3. **Fixed bottom navigation bar** (`.bottom-nav`, `scan.html:L8815-8840`), 5 equal-flex icon+label buttons left to right:
   1. `#navHistory`: `<i class="fa-solid fa-calendar-days">` + `<span>Riwayat</span>`
   2. `#navJadwal`: `<i class="fa-solid fa-calendar-check">` + `<span>Jadwal</span>`
   3. `#navProfile`: `<i class="fa-solid fa-circle-user">` + `<span>Akun</span>`
   4. `#navPengajuan`: `<i class="fa-solid fa-file-pen">` + `<span>Pengajuan</span>`
   5. `#navSlip`: `<i class="fa-solid fa-file-invoice-dollar">` + `<span>Slip Gaji</span>`

*Note:* The web has **no** separate "Beranda" tab in `.bottom-nav`. Beranda is the underlying page (`scan.html`); tapping any of the 5 nav buttons opens a modal overlay on top of Beranda (`scan.html:L11601-11697`). Closing the overlay returns to Beranda.

## Copy & formatting

- Header fallback name: `User` (`scan.html:L8144`, `js/scan.js:L1122`, `scan.html:L14539`). Cleanup observer strips any leading `👤` (`scan.html:L14523-14553`).
- Header clock (`scan.html:L10732-10756`): updates every `1000 ms` with `toLocaleDateString("id-ID", { weekday: "long", year: "numeric", month: "long", day: "numeric" })` + `" | "` + `toLocaleTimeString("id-ID", { hour: "2-digit", minute: "2-digit", second: "2-digit" }).replace(/:/g, ".")` (e.g. `Senin, 14 Desember 2026 | 08.12.00`), followed by badge `WIB`.
- Bottom nav labels: `Riwayat`, `Jadwal`, `Akun`, `Pengajuan`, `Slip Gaji`.

## Navigation transitions (`scan.html:L11600-11697`)

- `#navHistory` (`L11601-11608`): sets `#popupCalendar` `display: flex`, initializes `historyCurrentMonth`/`Year` to today, calls `loadAttendanceCalendar`.
- `#navJadwal` (`L11611-11620`): sets `#popupJadwal` `display: flex`, initializes `jadwalCurrentMonth`/`Year` to today, calls `updateJadwalHeader()` and `loadJadwal()`.
- `#navProfile` (`L11647-11650`): calls `window.openArsitaAccountSettings()` (`js/account.js:L906-910`).
- `#navPengajuan` (`L11623-11644`): opens SweetAlert2 chooser (`Pilih Pengajuan` -> `Cuti / Izin` opens `#popupCuti`, `Manual` opens `#popupManual`).
- `#navSlip` (`L11651-11697`): resets PIN state, shows `#popupSlipgaji` (`slipMenuStep`), populates NIP and month/year selects.
- Note: `.bottom-nav button.active` CSS exists (`L1260-1263`, `color: #2563eb; font-weight: bold`), though none of the `nav*` click handlers toggle `.active`.
- **Platform gate** (`scan.html:L6`, `js/platform-gate.js`): omitted in app per `.agents/rules/ui-design.md`.
- **Toast notification** (`js/scan.js:L650-671`, `css/style.css:L36-67`): fixed at top (`top: -60px` -> `top: 20px`), `z-index: 9999`, `border-radius: 8px`, `padding: 12px 22px`, `font-size: 16px; font-weight: bold; color: white`, auto-dismisses after `2500 ms` (+ `400 ms` fade). Types: `success` (`#28a745`, `fa-circle-check`), `error` (`#dc3545`, contextual icon `fa-mobile-screen`/`fa-location-dot`/`fa-camera`/`fa-circle-exclamation`), `info` (`#007bff`, `fa-circle-info`).

## Computed styles at 390x844 (measured in Edge 159 + CSS cascade)

Because 390 px <= 480 px, `@media (max-width: 480px)` rules at `scan.html:L502-536` and `L663-679` apply (while `max-width: 360px` at `L538` does NOT apply). Note also late `!important` rules at `L429-482` override `L550-561` and `L668-674`!

| Element | Computed style & box at 390x844 | Source |
| --- | --- | --- |
| `body` | `margin: 0`; `font-family: Inter, sans-serif`; `background: #f4f7fb` | `scan.html:L23-27` |
| `.container` | `390 x 767 px`; `padding: 70px 20px 135px`; `background: #fff`, `border-radius: 8px` (from `css/style.css:L6-12`); `text-align: center` | `scan.html:L46-52`, `css/style.css:L6-12` |
| `.header-bar` | `position: fixed; top: 0; left: 0; height: 60px` (`w=410px` incl. `0 10px` content-box padding); `padding: 0 10px !important` (`@media max-width:480px` `!important` beats `L664`); `bg-arsita.jpg` cover top + `background-color: #793b02` + `background-blend-mode: multiply`; `box-shadow: 0 2px 6px rgba(0,0,0,0.1)`; `z-index: 999` (`1100` in `ios-website-mode`, `L6017`) | `scan.html:L351-374, L503-505, L664-666` |
| `.header-modern-clean` | `display: flex; flex-direction: row; align-items: center; gap: 8px; width: 100%` | `scan.html:L385-392, L507-509` |
| `.header-profile-icon` | **`48 x 48 px`** outer box (`44px` content + `2px` border each side, content-box) circle, `background: rgba(255,255,255,.16)`, `border: 2px solid #9b5a2d`, `color: #fff`, `font-size: 12px`, `box-shadow: 0 0 0 2px rgba(245,221,196,.85), 0 4px 12px rgba(40,20,8,.22)` | `scan.html:L394-413, L511-516` |
| `.header-user` | `color: #fff !important`; `font-size: 16.5px !important` (`h=18.5px`); `font-weight: 900 !important`; `line-height: 1.12`; `letter-spacing: .05px !important`; single-line ellipsis | `scan.html:L429-443, L518-520, L668-670` |
| `.header-meta-line` | `h=20px`; `margin-top: 3px`; `padding: 3px 6px`; `gap: 4px`; pill `border-radius: 999px`; `background: rgba(0,0,0,.14)`; `border: 1px solid rgba(255,255,255,.10)` | `scan.html:L445-462, L522-526` |
| `.header-meta-line > i` | `font-size: 10px`, `color: rgba(255,255,255,.86)` | `scan.html:L464-468` |
| `.header-time` | `h=11px`; `color: rgba(255,255,255,.94) !important`; `font-size: 10px !important`; `font-weight: 700`; `line-height: 1.1`; single-line ellipsis | `scan.html:L470-482, L528-530, L672-674` |
| `.header-wib-badge` | `25.4 x 12 px`; `padding: 2px 4px`; `border-radius: 999px`; `background: rgba(255,255,255,.18)`; `color: #fff`; `font-size: 8px`; `font-weight: 900`; `letter-spacing: .35px` | `scan.html:L488-500, L532-535` |
| `.bottom-nav` | `390 x 56 px` (`55px` + `1px` top border); `bg-arsita.jpg` cover center + `#793b02` multiply; `display: flex; justify-content: space-around; align-items: center`; `border-top: 1px solid #ddd`; `box-shadow: 0 -2px 10px rgba(0,0,0,0.08)`; `z-index: 999` | `scan.html:L1214-1237` |
| `.bottom-nav button` | `h=55px`; `padding: 10px 20px` (from `css/style.css:L24`); `background: none; border: none; color: #fff`; `font-size: 12px`; flex column centered | `scan.html:L1239-1248`, `css/style.css:L22-29` |
| `.bottom-nav i` | `font-size: 18px; margin-bottom: 3px` | `scan.html:L1250-1253` |
| `.bottom-nav button span` | `font-size: 11px; margin-top: 2px` (`#navSlip span` wraps to `h=24px` at 390px) | `scan.html:L1255-1258`, `css/account.css:L677-679` |

## Defects & API / UI-rule notes

- Header clock (`10px`) and `WIB` badge (`8px`) are below the `11 sp` minimum in `.agents/rules/ui-design.md` (must clamp up to >= 11 sp).
- Profile photo (`headerUserPhoto`) is not served by the Rust API (`.agents/docs/api-requirements.md:L10`); show person icon (`fa-user`) instead (D4).
- In `home-ready.png`, "Slip Gaji" wraps onto 2 lines inside `.bottom-nav` at 390 px; ensure `Slip Gaji` fits cleanly or wraps gracefully without overflow at 320/360 px with text scale 1.3.
