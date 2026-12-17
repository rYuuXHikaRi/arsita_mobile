# Riwayat: national holidays

List of the selected month's holidays. Markup: `#popupDetailLibur`, `scan.html` 8328–8342. Logic: 8937–9433.

<img src="../screenshots/history-holidays.png" width="240" alt="Holiday list">

## Layout

Dialog 351px (max 370), radius 22px, padding 15px.

| Element | Spec |
| --- | --- |
| Head | 🇮🇩 tile, "Hari Libur Nasional", month and year |
| Item | 319×56, grid `38px | 1fr`, radius 13px, `#fffaf3`; name 10.5px/900, full date, type |
| Type label | "Libur Nasional" or "Cuti Bersama" |
| Empty | "Tidak ada hari libur nasional pada bulan ini." |
| "Tutup" | 36px, `#7a3b12` |

## Themes and icons

Chosen from the holiday name: christian, islam, hindu, buddhist, chinese, national, newyear, joint. Christmas, other Christian days and Pancasila use PNGs from `assets/icon/`; others use emoji (🌙 🐑 🕌 🕉️ ☸️ 🏮 🎆 🛠️ 🧳, default 📅).

## Data

Since web commit `477f74a` the page reads the bundled file `client_web/data/holidays-id.json` (`scan.html`
`arsitaLoadLocalHolidays`, which both the "primary" and "fallback" functions now call). The two third-party holiday APIs
that this document used to list are gone. The `localStorage` cache stays. If the file has no data for the month or fails
to load, the holiday row and red dates simply do not appear, with no message. The app copies this file (decision D2).
