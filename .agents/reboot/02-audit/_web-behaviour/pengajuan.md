# Web behaviour: Pengajuan (Chooser, Manual & Cuti) (`scan.html`, `css/account.css`)

Source method: CSS/JS/HTML source + live headless **Microsoft Edge 159.0.4402.55** (`390x844`, `deviceScaleFactor: 3`, CDP `getComputedStyle()` / `getBoundingClientRect()`). Cross-checked against `.agents/Design/screenshots/submission-*.png` and `leave-*.png`.

*CSS cascade note:* `css/account.css:L681-1452` loads after inline `<style>` (`scan.html:L14`) and overrides `#popupCuti`, `#popupCutiDetail`, and `.arsita-pengajuan-swal`! At 390 px, `account.css` `@media (max-width: 540px)` (`L1298-1452`) applies.

## Element order

### 1. Chooser (`#navPengajuan`, `scan.html:L11623-11644`)
SweetAlert2 dialog (`.arsita-menu-swal.arsita-pengajuan-swal`):
1. Title: `Pilih Pengajuan`
2. Confirm button (`.arsita-swal-confirm`): icon `\f271` + `Cuti / Izin` -> opens `#popupCuti`
3. Deny button (`.arsita-swal-deny`): icon `\f017` + `Manual` -> opens `#popupManual`
4. Cancel button (`.arsita-swal-cancel`): default `"Cancel"` *(web defect: `cancelButtonText` omitted, `L11627-11635`; app must use `"Batal"` per `.agents/rules/ui-design.md:L20`)*

### 2. Presensi Manual (`#popupManual`, `scan.html:L8448-8463`)
1. `<h3 class="popup-title-modern">`: icon `fa-clipboard-check` + `Presensi Manual`
2. `.manual-info-card`:
   - `.manual-icon`: `fa-solid fa-headset`
   - `<p>Pengajuan presensi manual tidak dilakukan melalui aplikasi ini.</p>`
   - `<small>Silakan hubungi <b>Admin SDM</b> untuk pengajuan.</small>`
3. `<button class="btn-close-popup" id="closeManual">Tutup</button>`

### 3. Cuti Form (`#popupCuti > #cutiFormSection`, `scan.html:L8466-8511`)
1. `.popup-title-modern` (gradient header bar per `account.css:L715-724`): `fa-calendar-plus` + `Pengajuan Cuti / Izin / Sakit`
2. `Jenis Pengajuan` (`<select id="cutiType">`, `L8476-8488`): `-- Pilih --`, `Tahunan`, `Melahirkan`, `Sakit`, `Izin`, `Haji`, `Umroh`, `Dinas Luar`
3. `Tanggal Mulai` (`<input type="date" id="cutiStart">`, `L8490-8493`)
4. `Tanggal Selesai` (`<input type="date" id="cutiEnd">`, `L8495-8498`)
5. `Alasan Pengajuan` (`<textarea id="cutiReason" rows="3">`, `L8500-8503`)
6. `<button id="submitCuti">`: `fa-paper-plane` + `Ajukan`
7. `<button id="btnShowCutiHistory">`: `fa-clock-rotate-left` + `Lihat Riwayat Pengajuan`
8. `<button class="btn-close-popup" id="closeCuti">` (sibling outside `#cutiFormSection`, stays visible in both Form and History views, `L8545`): `fa-xmark` + `Tutup`

### 4. Cuti History (`#popupCuti > #cutiHistorySection`, `scan.html:L8514-8543`)
1. `.popup-title-modern` (gradient header bar): `fa-clipboard-list` + `Riwayat Pengajuan`
2. `.arsita-history-year-filter`: `<label for="filterYear">Filter Tahun:</label>` + `<select id="filterYear">` (`currentYear` down to `2020`, default `currentYear`, `L11186-11196`)
3. `.arsita-history-table-wrap` > `table.arsita-history-table`:
   - On desktop (> 540 px): columns `Jenis`, `Mulai`, `Selesai`, `Status`, `Aksi`.
   - At **390 px** (`account.css:L1345-1416`): `thead` hidden (`display: none`); each `<tr>` renders as a white card with 5 label-value rows (`Jenis`, `Mulai`, `Selesai`, `Status` badge pill, `Aksi` -> `Detail` button with `fa-eye`).
4. `<button id="btnBackToForm">`: `fa-arrow-left` + `Kembali ke Form`
5. Shared `#closeCuti`: `fa-xmark` + `Tutup`

### 5. Detail Pengajuan (`#popupCutiDetail`, `scan.html:L8733-8756`)
1. `.popup-title-modern` (gradient header bar per `account.css:L1098-1106`): `fa-file-lines` + `Detail Pengajuan`
2. `.arsita-cuti-detail-list`:
   - `Jenis` (`fa-tag`) + `#detailType`
   - `Tanggal` (`fa-calendar-days`) + `#detailTanggal` (`dd MMM yyyy s/d dd MMM yyyy`)
   - `Status` (`fa-circle-info`) + `#detailStatus.arsita-cuti-status` (icon `fa-circle-check` / `fa-circle-xmark` / `fa-clock` + text)
3. `#alasanDitolakBox.arsita-cuti-rejection` (shown only when `status === "Ditolak" && alasan_ditolak`): `Alasan Ditolak` + `#detailAlasanDitolak`
4. `#btnBatalCuti.arsita-cuti-cancel` (shown only when `status === "Menunggu" && id`): `fa-ban` + `Batalkan Pengajuan`
5. `#closeCutiDetail.btn-close-popup`: `fa-xmark` + `Tutup`

## States, transitions, and validation

1. **Date validation** (`scan.html:L10965-10986, L11145-11163`):
   - Past `cutiStart` dates ARE allowed (`removeAttribute('min')`).
   - Changing `cutiStart` sets `cutiEnd.min = cutiStart.value` and clears `cutiEnd` if `cutiEnd < cutiStart`.
   - On submit: if `!type || !start || !end || !reason.trim()` -> warning SweetAlert2 (`"Data Belum Lengkap"`, `"Semua field wajib diisi"`). If `endDate < startDate` -> warning SweetAlert2 (`"Tanggal tidak valid"`, `"Tanggal selesai tidak boleh lebih awal dari tanggal mulai"`).
2. **Leave submission** (`scan.html:L11001-11139`):
   - Disables `#submitCuti` (double-tap guard), shows loading SweetAlert2 (`"Mengirim Pengajuan..."` / `"Mohon tunggu"`).
   - `POST attendance/cuti_submit` `{ type, start_date, end_date, reason }`.
   - On success, re-fetches `attendance/cuti_history` to verify record exists (`L11070-11111`). If not verified -> warning (`"Belum Terverifikasi"`), keeps form values. If verified -> success (`"Pengajuan cuti berhasil dikirim."`), clears all 4 fields and closes `#popupCuti`.
3. **History loading & empty states** (`scan.html:L11198-11290`):
   - Fetches `attendance/cuti_history`, filters client-side by `new Date(r.tgl_mulai).getFullYear() == selectedYear`.
   - If server returns empty: `"Belum ada pengajuan pada periode ini."`.
   - If filtered year has 0 rows: `"Tidak ada pengajuan untuk tahun <year>."`.
   - Status `"Menunggu"` maps to label `"Menunggu Persetujuan"` (`L11274, L11326`).
4. **Cancel leave** (`scan.html:L11348-11394`):
   - Clicking `#btnBatalCuti` opens SweetAlert2 confirm (`"Batalkan Pengajuan?"`, `"Pengajuan yang dibatalkan tidak bisa dikembalikan"`, confirm `"Ya, Batalkan"`, cancel `"Batal"`).
   - On confirm: `POST attendance/cuti_batal` `{ id }` -> closes `#popupCutiDetail` and reloads history (`"Pengajuan berhasil dibatalkan"`).
5. **Reset view on close** (`L10937-10953`): closing `#popupCuti` restores `#cutiFormSection` (`display: grid`) and hides `#cutiHistorySection`.

## Computed styles at 390x844 (Edge 159 live measurement + CSS)

Live Edge 159 measurements at `390x844`:

| Element | Computed style at 390x844 | Source |
| --- | --- | --- |
| `.arsita-pengajuan-swal` (popup) | `324.4 x 229.7 px`, `padding: 0px 0px 20px`, `border-radius: 24px`, `color: rgb(90, 45, 18)`, `background-image: linear-gradient(rgba(255, 255, 255, 0.97), rgba(255, 248, 241, 0.98))` | Edge 159 + `scan.html:L2191-2230` |
| `.arsita-pengajuan-swal` title & buttons | `title`: `322.5 x 38.1 px`, `20px / 900`, `padding: 16px 20px 0px`; `confirm`: `322.5 x 41 px`, `13.3333px / 900`, `padding: 12px 14px`, `radius: 14px`, `linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 98, 7))`; `deny`: `322.5 x 41 px`, `linear-gradient(135deg, rgb(90, 45, 18), rgb(122, 59, 18))`; `cancel`: `322.5 x 41 px`, `color: rgb(90, 45, 18)`, `bg: rgb(239, 231, 223)`, rendered text `"Cancel"` | Edge 159 + `scan.html:L4269-4293`, `css/account.css:L865-871` |
| `#popupManual .popup-content` & `h3` | `content`: `358.8 x 301 px`, `padding: 14px`, `border-radius: 22px`, `color: rgb(75, 42, 22)`, `bgImg: linear-gradient(rgba(255, 255, 255, 0.97), rgba(255, 248, 241, 0.98))`; `title`: `328.8 x 40 px`, `18px / 900`, `color: rgb(90, 45, 18)` | Edge 159 + `scan.html:L1681-1698, L2250-2259` |
| `.manual-info-card`, `.manual-icon`, `#closeManual` | `card`: `328.8 x 162 px`, `padding: 14px`, `border-radius: 18px`, `bg: rgb(255, 255, 255)`; `.manual-icon`: `54 x 54 px`, `border-radius: 17px`, `font-size: 21px`, `color: rgb(122, 59, 18)`, `bgImg: linear-gradient(135deg, rgb(255, 243, 232), rgb(255, 234, 216))`; `#closeManual`: `328.8 x 41 px`, `13.3333px / 900`, `padding: 11px 18px`, `radius: 14px`, `bg: rgb(122, 59, 18)` | Edge 159 + `scan.html:L2076-2168, L2232-2246` |
| `#popupCuti.popup-overlay` | `390 x 844 px`, `padding: 12px`, `background: rgba(35, 20, 12, 0.72)` (`scan.html` `!important` backdrop color wins; `account.css` adds `padding: 12px`, `z-index: 15000`) | Edge 159 + `css/account.css:L681-688, L1298-1300` |
| `#popupCuti .popup-content` | `366 x 676.2 px`, `padding: 0px`, `border-radius: 20px`, `color: rgb(67, 41, 22)`, `background-image: linear-gradient(rgba(255, 255, 255, 0.97), rgba(255, 248, 241, 0.98))` | Edge 159 + `css/account.css:L690-706, L1302-1306` |
| `#popupCuti .popup-title-modern` | `364 x 77 px`, `padding: 18px`, `border-radius: 0px`, `background-image: linear-gradient(135deg, rgb(90, 45, 18), rgb(122, 59, 18))`, `color: rgb(255, 255, 255)`, `font-size: 18px`, `font-weight: 900` | Edge 159 + `css/account.css:L715-730, L1323-1328` |
| `#popupCuti #cutiFormSection` | 1-col grid (`@media max-width:540px`), `padding: 18px; row-gap: 14px` | `css/account.css:L708-713, L1308-1321` |
| `#popupCuti select/input/textarea` | `select`/`input`: `328 x 44 px`, `padding: 11px 12px`, `border-radius: 10px`, `font-size: 14px`, `font-weight: 400`, `color: rgb(57, 43, 32)`, `bg: rgb(255, 255, 255)`; `textarea`: `328 x 100 px` | Edge 159 + `css/account.css:L745-768` |
| `#popupCuti #submitCuti`, `#btnShowCutiHistory` | `328 x 44 px`, `padding: 12px 14px`, `border-radius: 12px`, `background-image: linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 98, 7))`, `color: rgb(255, 255, 255)`, `font-size: 14px`, `font-weight: 700` | Edge 159 + `css/account.css:L780-806` |
| `#popupCuti #closeCuti` & `#btnBackToForm` | `#closeCuti`: `328 x 44 px`, `padding: 11px 18px`; `#btnBackToForm`: `328 x 44.9 px`, `padding: 12px 14px`; both `border-radius: 12px`, `background: rgb(247, 241, 235)`, `color: rgb(111, 53, 19)`, `font-size: 14px`, `font-weight: 700` | Edge 159 + `css/account.css:L813-825, L1330-1333` |
| `#popupCuti` history cards (<=540px) | `tr`: `328 x 247.3 px`, `padding: 8px 12px`, `border-radius: 14px`, `bg: rgb(255, 255, 255)`; `td`: `302 x 37 px`, `12px / 600`, `padding: 11px 8px`; `statusBadge`: `162.4 x 28.3 px`, `11px / 700`, `padding: 6px 9px`, `radius: 999px`, `color: rgb(128, 85, 21)`, `bg: rgb(255, 245, 223)`; `detailBtn`: `192 x 32 px`, `12px / 700`, `padding: 7px 10px`, `radius: 9px`, `color: rgb(111, 53, 19)`, `bg: rgb(255, 250, 245)` | Edge 159 + `css/account.css:L1364-1400` |
| `#popupCutiDetail .popup-content` & header & rows | `content`: `366 x 485 px`, `padding: 0px`, `border-radius: 20px`, `bg: rgb(255, 255, 255)`; `title`: `364 x 89 px`, `18px / 900`, `padding: 18px`; `row`: `328 x 50 px`, `14px / 400`, `padding: 14px 0px`, `color: rgb(98, 70, 47)`; `statusPill`: `196.3 x 70 px`, `14px / 600`, `padding: 6px 10px`, `radius: 999px`, `color: rgb(116, 84, 52)`, `bg: rgb(247, 241, 235)` | Edge 159 + `css/account.css:L1080-1106, L1422-1426` |
| `#popupCutiDetail #btnBatalCuti` & `#closeCutiDetail` | `#btnBatalCuti`: `328 x 55 px`, `14px / 900`, `padding: 12px 14px`, `border-radius: 14px`, `background-image: linear-gradient(135deg, rgb(153, 27, 27), rgb(239, 68, 68))` (`scan.html:L1989` `!important` gradient beats `account.css:L1247` `#94322b`); `#closeCutiDetail`: `328 x 55 px`, `14px / 700`, `padding: 11px 16px`, `border-radius: 12px`, `color: rgb(111, 53, 19)`, `bg: rgb(247, 241, 235)` | Edge 159 + `scan.html:L1989` + `css/account.css:L1224-1249` |

## Defects & API / UI-rule notes

- Chooser cancel button reads `"Cancel"` (`scan.html:L11627`); app must use `"Batal"` (`ui-design.md:L20`).
- Rust API endpoints: `GET /v1/leave/types`, `GET /v1/leave` (`requests` already newest first, returns `id, type, start_date, end_date, reason, status, rejection_reason, created_at`), `POST /v1/leave`, `POST /v1/leave/{id}/cancel` (`api-contract.md:L34-37`).
- Note: `#popupCutiDetail` in web (`L8740-8749`) does not display `reason` (only `type`, `start_date..end_date`, `status`, and `rejection_reason`); `reason` is available in `GET /v1/leave` if needed. Also API `status` is `"Menunggu"` (exact match for `#btnBatalCuti` visibility).
