# Slip Gaji: choose period

Markup: `#popupSlipgaji`, `scan.html` 8524–8588. Logic: 11584–11685, 12578.

<img src="../screenshots/payslip-period.png" width="240" alt="Period"> <img src="../screenshots/payslip-unavailable.png" width="240" alt="Unavailable">

| Element | Spec |
| --- | --- |
| Dialog | 366px (max 430), radius 20px, padding 17px |
| Title | 34px icon tile + "Slip Gaji", 20px/900 |
| Subtitle | "Pilih periode slip gaji yang ingin diunduh", 9.5px |
| NIP | Read-only, 330×50, radius 14px, 15px/900; from the token |
| Bulan & Tahun | Two selects, 161×42; defaults to the current month; 4 years |
| "Lihat Slip Gaji" | Gradient, 44px, eye icon |
| "Tutup" | Cream, 38px |

The subtitle says "download", while the button says "view".

## States

| State | Alert |
| --- | --- |
| No period | "Pilih Periode" |
| Period chosen | Switches to a **PIN step** in the same popup (added after this document was measured) |

The PIN step ("Masukkan PIN", "Lanjutkan", "Kembali"), the ticket request with the PIN, its errors and the preview are
described, from the current web, in
[web behaviour: Slip Gaji](../../reboot/02-audit/_web-behaviour/slip-gaji.md). That file wins over this one.
Measurements above are for the period step only, which has not changed.
