# Web behaviour: Slip Gaji (`scan.html`)

Source method: CSS/JS/HTML source + live headless **Microsoft Edge 159.0.4402.55** (`390x844`, `deviceScaleFactor: 3`, CDP `getComputedStyle()` / `getBoundingClientRect()`). Cross-checked against `.agents/Design/screenshots/payslip-*.png`.

## Element order

### 1. Period step (`#popupSlipgaji > #slipMenuStep`, `scan.html:L8551-8614`)
1. `<h3 class="slip-simple-title">` (`L8554-8559`): `.slip-simple-title-icon` (`fa-solid fa-file-invoice-dollar`) + `<span>Slip Gaji</span>`
2. `.slip-simple-subtitle` (`L8560-8562`): `Pilih periode slip gaji yang ingin diunduh`
3. `.slip-simple-form` (`L8564-8603`):
   1. Group 1 (`.slip-simple-group`, `L8566-8575`): `<label for="nipkar">` (`fa-regular fa-id-card` + `NIP`) + `<input type="text" id="nipkar" readonly>` (+ `<input type="hidden" id="jenispeg">`)
   2. Group 2 (`.slip-simple-group`, `L8577-8601`): `<label>` (`fa-regular fa-calendar` + `Bulan & Tahun`) + `.slip-simple-period` (2-col grid):
      - `<select id="slipBulan">` (`Januari`..`Desember`, values `"01"`..`"12"`)
      - `<select id="slipTahun">` (`currentYear` down to `currentYear - 3`, `L11736`)
4. `<button class="btn-arsita-primary slip-simple-download" id="submitSlipgaji">` (`L8605-8608`): `fa-solid fa-eye` + `Lihat Slip Gaji`
5. `<button class="btn-arsita-secondary slip-simple-close" id="closeSlipgaji">` (`L8610-8612`): `Tutup`

### 2. PIN step (`#popupSlipgaji > #slipPinStep`, `scan.html:L8617-8650`, hidden initially)
1. `<h3 class="slip-simple-title">`: `.slip-simple-title-icon` (`fa-solid fa-lock`) + `<span>Masukkan PIN</span>`
2. `#slipPinInfo.slip-simple-subtitle`: `Masukkan PIN untuk melihat slip gaji <Bulan> <Tahun>` (`L12698-12699`)
3. `.slip-simple-form` > `.slip-simple-group`:
   - `<label for="slipPin">` (`fa-solid fa-lock` + `PIN`)
   - `<input type="password" id="slipPin" inputmode="numeric" autocomplete="off" maxlength="72" placeholder="Masukkan PIN Anda">`
4. `<button id="submitSlipPin">`: `fa-solid fa-eye` + `Lanjutkan`
5. `<button id="cancelSlipPin">`: `Kembali`

### 3. Preview modal (`#popupSlipPreview`, `scan.html:L8654-8730`)
1. `.slip-preview-head` (`L8657-8679`):
   - Left (`.slip-preview-title`): `.slip-preview-title-icon` (`fa-file-invoice-dollar`), `<h3>Slip Gaji</h3>`, `<small id="slipPreviewPeriode">Periode -</small>`
   - Right (`.slip-preview-head-actions`): `#toggleSlipFullscreen` (`fa-expand` / `fa-compress`) + `#closeSlipPreviewTop` (`fa-xmark`)
2. `#slipPreviewZoomBar.slip-preview-zoom-bar` (`L8681-8701`, hidden until loaded):
   - Hint: `fa-magnifying-glass-plus` + `Cubit 2 jari atau gunakan + / − jika tulisan kurang terlihat`
   - Controls: `#slipZoomOut` (`fa-minus`), `#slipZoomReset` (`100%`), `#slipZoomIn` (`fa-plus`) (`0.8x` to `3.0x`, step `0.2`, `L11792-11795`)
3. Body (mutually exclusive):
   - `#slipPreviewLoading` (`L8703-8706`): `fa-spinner fa-spin` + `Memuat slip gaji...`
   - `#slipPreviewFrameWrap` (`L8708-8710`): `#slipPreviewPages` (PDF canvases via `pdf.js 4.10.38` + `"Halaman X dari Y"` if > 1 page, or `<img>` for PNG/JPEG/GIF/WEBP, `L12066-12207`)
   - `#slipPreviewFallback` (`L8712-8716`): `fa-file-circle-xmark`, `<b id="slipPreviewFallbackTitle">Slip gaji tidak ditemukan</b>`, `<small id="slipPreviewFallbackText">Slip gaji untuk periode ini belum tersedia.</small>`
4. `.slip-preview-actions` (`L8718-8727`):
   - `#downloadSlipPreview`: `fa-download` + `Download Slip Gaji` (hidden in `.is-slip-empty`, `L5887-5889`)
   - `#closeSlipPreview`: `Tutup`

## States, transitions, and validation

1. **Open from `#navSlip`** (`scan.html:L11651-11697`):
   - Decodes JWT payload for `nipkar` (`karyawan_id`) and `jenispegawai`, populates `#nipkar` (or `""`) and `#jenispeg`.
   - Calls `arsitaForgetSlipPin()`, shows `#slipMenuStep`, sets `#slipBulan` and `#slipTahun` to current month/year (`L11696, L11744-11746`).
2. **Submit period (`#submitSlipgaji`)** (`L12679-12702`):
   - Validates `bulan` and `tahun` non-empty; else SweetAlert2 warning (`"Pilih Periode"`, `"Silakan pilih bulan dan tahun terlebih dahulu."`).
   - Clears any prior PIN, updates `#slipPinInfo` to `"Masukkan PIN untuk melihat slip gaji <Bulan Tahun>"`, switches to `#slipPinStep`, focuses `#slipPin`.
3. **Submit PIN (`#submitSlipPin` or Enter key)** (`L12704-12751`):
   - Guards `submit.disabled` (double-tap).
   - Validates `pin.trim()` non-empty; else SweetAlert2 warning (`"Masukkan PIN"`, `"PIN diperlukan untuk membuka slip gaji."`).
   - Stores `arsitaSlipPin` in memory only, calls `POST payroll/slip_ticket` `{ periode: "YYYY-MM", pin }` (`L12596-12627`).
   - **On error:** clears `arsitaSlipPin` & input; if `err.code !== "PIN_INVALID"`, returns to `#slipMenuStep`; shows SweetAlert2 error (`"Slip Gaji Tidak Dapat Dibuka"`, `err.message || "Gagal memproses slip gaji."`). *(Note: web does NOT auto-logout on invalid PIN.)*
   - **On success:** returns step to `"menu"` (keeps `#popupSlipgaji` underlying state reset), opens `#popupSlipPreview` (`arsitaOpenSlipPreview(urlDownload, periode)`), fetches blob, detects magic bytes/content-type (`pdf`, `png`, `jpeg`, `gif`, `webp`). If fetch fails or non-file -> shows `.is-slip-empty` fallback (`L12307-12314`).
4. **Fullscreen, Zoom, Download, Close**:
   - `#toggleSlipFullscreen` toggles `.slip-preview-fullscreen` (CSS viewport fullscreen, `L12475-12567`); `Escape` exits fullscreen first, then closes preview (`L12650-12665`).
   - `#downloadSlipPreview` requests a fresh `payroll/slip_ticket` with in-memory `arsitaSlipPin` and navigates `window.location.href = targetUrl` (`L12629-12647`).
   - Closing preview/PIN/menu clears `arsitaSlipPin`, revokes blob URL, resets zoom (`L11784-11789, L12036-12054`).

## Computed styles at 390x844 (Edge 159 live measurement + CSS)

Because 390 px <= 480 px and <= 390 px, `@media (max-width: 480px)` (`L5920`, `L6169`, `L7054`, `L7142`) and `@media (max-width: 390px)` (`L7123`, `L7191`) apply. Live Edge 159 measurements at `390x844`:

| Element | Computed style at 390x844 | Source |
| --- | --- | --- |
| `#popupSlipgaji` | `background: rgba(35,20,12,.68) !important`, `backdrop-filter: blur(3px)`, `padding: 12px` | `scan.html:L4691-4697, L5200-5204` |
| `#popupSlipgaji .slip-gaji-simple` | Period step: `366 x 349.8 px`; PIN step: `366 x 269.8 px`; `padding: 17px`, `border-radius: 20px`, `background-image: linear-gradient(rgb(255, 255, 255), rgb(255, 249, 243))` | Edge 159 + `scan.html:L5206-5219, L7143-7147` |
| `.slip-simple-title` | `330 x 34 px`, `font-size: 20px`, `font-weight: 900`, `color: rgb(90, 45, 18)` | Edge 159 + `scan.html:L5425-5438` |
| `.slip-simple-title-icon` | `34x34px`, `border-radius: 11px`, `background: linear-gradient(135deg, #7a3b12, #a14d09)`, `font-size: 14px`, `color: #fff` | `scan.html:L5440-5455` |
| `.slip-simple-subtitle` | `330 x 12.8 px`, `color: rgb(154, 114, 86)`, `font-size: 9.5px`, `font-weight: 700` | Edge 159 + `scan.html:L5230-5237` |
| `.slip-simple-group label` | `gap: 6px; margin-bottom: 6px; color: #6b3b1d; font-size: 11px; font-weight: 900` (`i`: `#a16207`, `11px`) | `scan.html:L5249-5267` |
| `#nipkar` | `330 x 50 px`, `padding: 0px 15px`, `border-radius: 14px`, `background: rgb(255, 255, 255)`, `color: rgb(75, 42, 22)`, `font-size: 15px`, `font-weight: 900` | Edge 159 + `scan.html:L5463-5484` |
| `#slipPin` | `330 x 42 px`, `padding: 0px 12px`, `border-radius: 12px`, `background: rgb(255, 255, 255)`, `color: rgb(75, 42, 22)`, `font-size: 16px`, `font-weight: 800` | Edge 159 + `scan.html:L5293-5313` |
| `.slip-simple-period` (`#slipBulan` / `#slipTahun`) | `161 x 42 px` each, `padding: 0px 10px`, `border-radius: 12px`, `background: rgb(255, 255, 255)`, `font-size: 12px`, `font-weight: 800`, `color: rgb(90, 45, 18)` | Edge 159 + `scan.html:L5320-5348` |
| `#submitSlipgaji`, `#submitSlipPin` | `330 x 44 px`, `padding: 10px 14px`, `border-radius: 13px`, `background-image: linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 77, 9))`, `color: rgb(255, 255, 255)`, `font-size: 12.5px`, `font-weight: 900` | Edge 159 + `scan.html:L5356-5378` |
| `#closeSlipgaji`, `#cancelSlipPin` | `330 x 38 px`, `padding: 8px 12px`, `border-radius: 12px`, `background: rgb(243, 233, 223)`, `color: rgb(107, 66, 39)`, `font-size: 11.5px`, `font-weight: 900` | Edge 159 + `scan.html:L5384-5401` |
| `#popupSlipPreview .slip-preview-modal` (`.is-slip-empty`) | `378 x 287 px` (empty/fallback state), `padding: 0px`, `border-radius: 18px`, `background: rgb(248, 243, 238)`; non-empty loaded PDF modal CSS sets `height: min(82dvh, 690px) !important; min-height: 360px !important` | Edge 159 (empty state) + `scan.html:L5525-5544, L5870-5874, L7154-7163, L7192-7196` |
| `.slip-preview-head` & `#slipPreviewFallback` | `head`: `376 x 54 px`, `padding: 8px 9px 8px 11px`, `background-image: linear-gradient(135deg, rgb(113, 52, 7), rgb(152, 71, 10))`, `color: rgb(255, 255, 255)`; `fallback`: `376 x 175 px`, `padding: 24px 16px`, `color: rgb(107, 66, 39)`, `background: rgb(255, 250, 245)` | Edge 159 + `scan.html:L5546-5559, L5934-5937` |
| `.slip-preview-zoom-bar` | CSS: `padding: 6px 7px; gap: 5px; background: #fffaf5; border-bottom: 1px solid #ead9c8`; hint `7.5px` (`@media max-width:390px`), buttons `27x27px`, value `min-width: 42px`, `8.5px` | `scan.html:L6061-6194, L7204-7206` |
| `.slip-preview-actions` (`#closeSlipPreview` in `.is-slip-empty`) | `close`: `360 x 39 px`, `padding: 8px 10px`, `border-radius: 12px`, `font-size: 10.5px`, `font-weight: 900`, `color: rgb(107, 66, 39)`, `background: rgb(239, 229, 220)`; loaded state splits `minmax(0, 1fr) 76px` | Edge 159 (empty state) + `scan.html:L5696-5738, L5947-5968` |

## Defects & API / UI-rule notes

- Sub-11sp text (`9.5px` subtitle, `8.5px`–`10.5px` in preview header/zoom/actions) and `< 48 dp` buttons (`38px` close, `27px` zoom) must meet `.agents/rules/ui-design.md` minimums.
- Rust API: `POST /v1/payslip` `{period: "YYYY-MM", pin}` currently returns **501 `PAYROLL_PENDING`** (`api-contract.md:L38, L86`). Per Decision D5, T4 implements period + PIN flow (using NIP from `/v1/me` and shared `PinKeypad` or 6-digit PIN entry) and handles 501 `PAYROLL_PENDING` ("Slip gaji belum tersedia") + 401 `INVALID_PIN` (without logging out) + 429 `PIN_LIMIT`.
