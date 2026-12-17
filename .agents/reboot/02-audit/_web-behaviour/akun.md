# Web behaviour: Akun Menu, Profil, Reset PIN & Logout (`js/account.js`, `css/account.css`, `scan.html`)

Source method: CSS/JS/HTML source + live headless **Microsoft Edge 159.0.4402.55** (`390x844`, `deviceScaleFactor: 3`, CDP `getComputedStyle()` / `getBoundingClientRect()`). Cross-checked against `.agents/Design/screenshots/account-*.png`.

*Note:* `scan.html:L8798-8813` contains an unused legacy `#profileModal` (`menuProfile` is commented out at `L8980-8984`). The active flow is `window.openArsitaAccountSettings()` in `js/account.js`, triggered by `#navProfile` (`scan.html:L11647-11650`).

## Element order

### 1. Akun menu (`#arsitaAccountMenu`, `js/account.js:L167-187`)
1. `.arsita-account-header`:
   - `<h2>Pengaturan Akun</h2>` + `<p>Kelola profil dan keamanan akun Anda.</p>`
   - Close button `×` (`.arsita-account-close`)
2. `.arsita-account-menu-body`:
   1. `.arsita-account-name`: `localStorage.getItem("user_name") || "Akun Pegawai"` (`js/account.js:L900`)
   2. `#arsitaAccountEditButton`: `fa-user-pen` + `Edit Profil` / `Perbarui data diri dan kepegawaian` + `fa-chevron-right`
   3. `#arsitaAccountResetButton`: `fa-key` + `Reset PIN` / `Ubah PIN untuk masuk ke aplikasi` + `fa-chevron-right`
   4. `#arsitaAccountSimrsButton`: `fa-qrcode` + `Akses SIMRS` / `Pindai QR untuk masuk ke SIMRS` + `fa-chevron-right` (navigates to `scan_simrs.html`)
   5. `#arsitaAccountLogoutButton` (`.arsita-account-action--logout`): `fa-right-from-bracket` + `Logout` / `Keluar dari akun Anda` + `fa-chevron-right`

### 2. Edit Profil (`#arsitaAccountEdit`, `js/account.js:L189-355`)
1. `.arsita-account-header`: `Edit Profil` / `Perbarui data diri dan kepegawaian Anda.` + scroll-to-top button (`fa-arrow-up`) + close `×`.
2. `.arsita-account-tabs` (`role="tablist"`): `Data Diri` (`#arsitaAccountDataTab`) | `Foto Profil` (`#arsitaAccountPhotoTab`).
3. **Tab `Data Diri` (`#arsitaAccountDataPanel`)**:
   - `#arsitaAccountNotice` (`Memuat profil Anda...` / errors / success) + `#arsitaAccountRetry` (`Muat Ulang`, hidden unless load fails)
   - Fieldset `Data Diri` (`js/account.js:L4-11`): `Nama dengan Gelar *` (`nama`), `Nama tanpa Gelar` (`nama_asli`), `Tanggal Lahir` (`tgllahir`), `Jenis Kelamin` (`jeniskelamin`: `Laki-laki`/`Perempuan`), `Email` (`email`), `Telepon` (`telpon`), `NIK` (`nik`, hint `"Isi 16 digit angka atau kosongkan, lalu tekan Simpan Data."`)
   - Fieldset `Data Kepegawaian` (`L12-16`): `Jabatan`, `NIP`, `Divisi` (Select2), `Status Pegawai` (Select2), `Tipe Pegawai` (Select2)
   - Fieldset `SIP` (`#arsitaAccountSip`, hidden unless `requires_sip === true`, `L18-22, L788-825`): `Nomor SIP` (`nomor_sip`), `Tanggal Kedaluwarsa` (`sip_berlaku_sampai`), optional `Simpan Nomor SIP` / `Muat Ulang Profil` for SIMRS-linked doctors (`tipe_pegawai_id === 1`)
4. **Tab `Foto Profil` (`#arsitaAccountPhotoPanel`, `L225-265`)**:
   - Circular `96x96px` `.arsita-account-photo-preview` + copy (`"Foto Profil"`, `"Unggah foto atau ambil selfie, atur crop, lalu tekan Simpan Foto. Foto disimpan terpisah dari data profil (maksimal 200 KB)."`)
   - Buttons: `Unggah / Ambil Selfie`, `Simpan Foto` (hidden until cropped), `Batal` (hidden until cropped), `Hapus Foto` (hidden unless `user_photo`), `#arsitaAccountPhotoNotice`.
   - Sub-dialog `#arsitaPhotoCrop` (`L95-143`): `Atur Foto Profil`, `320x320` circular canvas, hint, `Zoom` range slider, `Pakai Foto` button.
5. Sticky `.arsita-account-footer`: `Kembali` (returns to Akun menu) + `Simpan Data` (hidden when `Foto Profil` tab is active, `L162`).

### 3. Reset PIN (`#popupResetPIN`, `scan.html:L8759-8795`)
1. `.popup-title-modern`: `fa-key` + `Reset PIN`
2. `PIN Lama` (`#oldPIN`, password, numeric, `Masukkan PIN saat ini`)
3. `PIN Baru` (`#newPIN`, password, numeric, `6 digit angka`)
4. `Konfirmasi PIN` (`#confirmPIN`, password, numeric, `Ulangi PIN`)
5. `<small>`: `PIN harus berupa angka minimal 6 digit`
6. `#submitResetPIN`: `Simpan PIN`
7. `#closeResetPIN`: `Batal` (returns to Akun menu if opened from Akun, `js/account.js:L1101-1106`)

### 4. Logout Confirmation (`js/app.js:L27-48`)
Themed SweetAlert2 (`.arsita-menu-swal`):
- Icon: `fa-right-from-bracket` (`#7a3b12`)
- Title: `Konfirmasi Logout`
- Text: `Anda akan keluar dari akun ini.`
- Buttons (`reverseButtons: true`): `Batal` (`.arsita-swal-cancel`) | `Ya, Logout` (`.arsita-swal-confirm`)

### 5. Profile Completion Reminder (`js/account.js:L1160-1195`)
On `scan.html` load, if login stored missing `tipe_pegawai_id` or `jeniskelamin` in `sessionStorage`:
- SweetAlert2 info (`Lengkapi Profil`, `"Data <...> belum lengkap. Silakan lengkapi profil Anda."`, `Lengkapi Profil` / `Nanti`).

## States, transitions, and validation

- **Edit Profil**: fetches `GET ../index.php/api/attendance/me` (`15s` timeout, `js/account.js:L933-996`), saves via `POST attendance/update_profile`. Validates `nama` non-empty, `telpon` `[-+().\d\s]*`, `nik` empty or 16 digits not all zeros (`L1036-1040`).
- **Reset PIN** (`scan.html:L10804-10909`): validates all 3 fields non-empty (`"Oops"`, `"PIN lama, PIN baru, dan konfirmasi wajib diisi"`), numeric (`"PIN Tidak Valid"`, `"PIN harus berupa angka"`), `>= 6` digits (`"PIN Terlalu Pendek"`, `"PIN minimal 6 digit"`), match (`"Konfirmasi Salah"`, `"Konfirmasi PIN tidak sama"`). Posts `POST auth/reset_pin` `{ old_pin, pin }`; on success clears `jwt` and redirects to `index.html`.
- **Logout** (`js/account.js:L178-184`, `js/app.js:L21-26`): confirms via `confirmLogout()`, then clears `jwt`, `profile_photo_url`, `profile_completion_notice` and redirects to `index.html`.

## Computed styles at 390x844 (Edge 159 live measurement + CSS)

Because 390 px <= 540 px and <= 560 px, `css/account.css` `@media (max-width: 560px)` (`L598-616`) and `@media (max-width: 540px)` (`L1261-1297`) apply. Live Edge 159 measurements at `390x844`:

| Element | Computed style at 390x844 | Source |
| --- | --- | --- |
| `.arsita-account-overlay` | `z-index: 20000; padding: 12px; background: rgba(39,24,15,.48); backdrop-filter: blur(5px)` | `css/account.css:L9-21, L1262-1264` |
| `.arsita-account-dialog` (`#arsitaAccountMenu` / `--edit`) | Menu: `366 x 507.6 px`; Edit: `366 x 820 px`; both `padding: 0px`, `border-radius: 20px`, `color: rgb(67, 41, 22)`, `background: rgb(255, 255, 255)` | Edge 159 + `css/account.css:L51-71, L1266-1270` |
| `.arsita-account-header` | `364 x 89 px`, `padding: 19px 18px 16px`, `background-image: linear-gradient(135deg, rgb(90, 45, 18), rgb(122, 59, 18))`; `h2`: `274 x 24.7 px`, `19px`, `800`, `rgb(255, 255, 255)`; close `×`: `42 x 43 px`, `25px / 700`, `padding: 8px`, `border-radius: 12px`, `background: rgba(255, 255, 255, 0.12)` | Edge 159 + `css/account.css:L77-162, L1272-1278` |
| `.arsita-account-menu-body` | `padding: 18px`; `.arsita-account-name`: `328 x 19 px`, `font-size: 15px`, `font-weight: 700`, `color: rgb(67, 41, 22)` | Edge 159 + `css/account.css:L164-175, L1280-1283` |
| `.arsita-account-action` & `--logout` | `328 x 74.9 px`, `padding: 16px`, `border-radius: 12px`, `background-image: linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 98, 7))`, `color: rgb(255, 255, 255)`, `font-size: 14px`, `font-weight: 700`; `--logout`: `328 x 74.9 px`, `background: rgb(122, 59, 18)` | Edge 159 + `css/account.css:L107-117, L177-218` |
| `.arsita-account-tabs` & tab | `tabs`: `328 x 64.9 px`, `padding: 5px`, `border-radius: 14px`, `background: rgb(247, 241, 235)`; active tab: `154 x 42.9 px`, `padding: 11px 16px`, `border-radius: 10px`, `font-size: 14px`, `font-weight: 700`, `color: rgb(111, 53, 19)`, `background: rgb(255, 255, 255)` | Edge 159 + `css/account.css:L233-258` |
| `.arsita-account-grid` & input | `grid-template-columns: 1fr; gap: 14px` (`@media max-width:540px`); `input`: `328 x 44 px`, `padding: 11px 12px`, `border-radius: 10px`, `font-size: 14px`, `font-weight: 400`, `color: rgb(57, 43, 32)`, `bg: rgb(255, 255, 255)` | Edge 159 + `css/account.css:L508-512, L1285-1288` |
| `.arsita-account-footer` & save btn | `footer`: `364 x 81 px`, `padding: 14px 18px`, `background: rgb(255, 255, 255)`; `saveBtn`: `159 x 42 px`, `padding: 11px 16px`, `border-radius: 12px`, `font-size: 14px`, `font-weight: 700`, `color: rgb(255, 255, 255)`, `bgImg: linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 98, 7))` | Edge 159 + `css/account.css:L653-671, L1290-1296` |
| `#popupResetPIN .popup-content` | `358.8 x 470 px`, `padding: 14px`, `border-radius: 22px`, `color: rgb(75, 42, 22)`, `background-image: linear-gradient(rgba(255, 255, 255, 0.97), rgba(255, 248, 241, 0.98))` | Edge 159 + `scan.html:L1681-1698, L2250-2259` |
| `#popupResetPIN input` | `328.8 x 40 px`, `padding: 11px 12px`, `border-radius: 14px`, `font-size: 14px`, `font-weight: 400`, `color: rgb(75, 42, 22)`, `bg: rgb(255, 255, 255)` | Edge 159 + `scan.html:L1930-1945` |
| `#popupResetPIN small` | `328.8 x 36 px`, `background: rgb(255, 247, 237)`, `color: rgb(122, 59, 18)`, `border-radius: 12px`, `padding: 9px`, `font-size: 13px`, `font-weight: 400` | Edge 159 + `scan.html:L2170-2178, L8783` |
| `#submitResetPIN` / `#closeResetPIN` | `submit`: `328.8 x 43 px`, `13.3333px / 900`, `padding: 12px 14px`, `border-radius: 14px`, `bgImg: linear-gradient(135deg, rgb(122, 59, 18), rgb(161, 98, 7))`; `close`: `328.8 x 41 px`, `13.3333px / 900`, `padding: 11px 18px`, `border-radius: 14px`, `bg: rgb(122, 59, 18)` | Edge 159 + `scan.html:L1960-1976, L2232-2246` |

## Defects & API / UI-rule notes

- **Major API gap (Decision D4 & `.agents/docs/api-requirements.md:L10-13`):**
  - `GET /v1/me` only returns `{id, name, nip, active, division:{id,name}, device:{bound,id}}` (`api-contract.md:L27`).
  - There is NO API for profile photo, editing profile/SIP, changing/resetting PIN, or Akses SIMRS.
  - Per D4: Profile screen shows read-only data from `/v1/me` (no edit/photo tabs); Reset PIN opens an honest "Hubungi SDM" dialog; Akses SIMRS is hidden or opens an honest "Hubungi SDM" dialog; Logout calls `DELETE /v1/session` (`api-contract.md:L26`) and clears local session.
- Unthemed SweetAlert2 warnings in Reset PIN validation (`scan.html:L10812-10845`) must use themed `ArsitaDialog` (`ui-design.md:L20`).
