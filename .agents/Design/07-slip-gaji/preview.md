# Slip Gaji: preview

In-app viewer. Markup: `#popupSlipPreview`, `scan.html` 8591–8667. Logic: 11690–12576.

<img src="../screenshots/payslip-preview.png" width="240" alt="Preview"> <img src="../screenshots/payslip-fullscreen.png" width="240" alt="Fullscreen">

The slip content is the employee's real payslip: the Rust API passes the PDF through (`POST /v1/payslip/pdf`) and the app draws it. The web's old fake one-line PDF is not copied. In demo mode the app shows a bundled fake PDF ("CONTOH SLIP GAJI").

## Layout

Scrim `rgba(24,15,10,.78)`, blur 4px; modal 378×690, radius 18px, `#f8f3ee`.

| Area | Spec |
| --- | --- |
| Header 54px | Brown gradient; "Slip Gaji" 15px/900, "Periode Desember 2026" 8.5px; fullscreen and close, 33px |
| Zoom bar | Hint 7.8px; − / percentage (tap to reset) / + at 27px |
| Page area | Grey `#d9d9d9`, scrollable; page white, radius 6px |
| Footer | "Download Slip Gaji" (278×39) · "Tutup" (78×39) |

## Behaviour

- Zoom 80%–300% in 20% steps, or pinch.
- Fullscreen enlarges the modal with CSS and keeps the zoom level.
- **Mobile:** the PDF is drawn by the `pdfx` package (Android system `PdfRenderer`), one page at a time, each page as a PNG at most 2048 px wide.
  One image per page, "Halaman N dari M" only when there is more than one. The pages sit in a grey area; below 100% they are narrower,
  above they scroll in both directions.
- **Zoom:** the − and + buttons (80% to 300%, 20% steps), tap the percentage to go back to 100%, or pinch with two fingers.
  Fullscreen keeps the zoom level.
- **Download** needs no second request and no PIN: it saves the bytes already in memory through the system file picker
  (`ACTION_CREATE_DOCUMENT`, suggested name `slip-gaji-<YYYY-MM>.pdf`). Closing the picker is not an error and shows nothing.
  A saved file shows the toast "Slip gaji disimpan."; a failure shows "Slip gaji tidak dapat disimpan. Silakan coba lagi."
- **Privacy:** while the preview is open the window is `FLAG_SECURE` (no screenshot, no screen recording, blank in the recents list).
  Closing drops the bytes and the page images. `pdfx` copies the PDF into the app's cache folder to open it; the app deletes those
  files (`clearPdfCache`) before opening and on closing.
- **Route:** `/slip-gaji-preview` is a sibling of the Slip Gaji dialog. The dialog replaces itself with it and passes the PDF in
  memory (router `extra`); opening the route without it goes back to Beranda. The PIN never leaves the dialog and is cleared
  after the request.
- Back leaves fullscreen first, then closes; tapping the scrim closes, as on the web (`ArsitaOverlayPage` is dismissible).

## States

| State | UI |
| --- | --- |
| Loading | Spinner "Memuat slip gaji..." |
| Failed or not a PDF | "Slip gaji tidak ditemukan" and "Berkas slip gaji tidak dapat dibuka."; modal shrinks, only "Tutup". Also used when the API answers 2xx with something that is not a PDF (`CLIENT_NOT_A_DOCUMENT`) |
