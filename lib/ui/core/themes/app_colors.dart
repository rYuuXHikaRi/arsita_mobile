import 'package:flutter/material.dart';

/// Design tokens for the ARSITA color palette (from `.agents/Design/foundations.md`).
abstract final class AppColors {
  // Brand browns
  static const Color primary = Color(0xFF7A3B12);
  static const Color primaryDark = Color(0xFF5A2D12);
  static const Color accentEnd = Color(0xFFA16207);
  static const Color accentWarmEnd = Color(0xFFA14D09);
  static const Color headerNavBase = Color(0xFF793B02);
  static const Color avatarBorder = Color(0xFF9B5A2D);

  // Body & muted ink
  static const Color bodyInk = Color(0xFF4B2A16);
  static const Color bodyInkAlt = Color(0xFF432916);
  static const Color bodyDark = Color(0xFF392B20);
  static const Color mutedText = Color(0xFF9A7256);
  static const Color mutedWarm = Color(0xFF62462F);
  static const Color mutedBrown = Color(0xFF806650);
  static const Color quoteText = Color(0xFF68310F);

  // Borders & surfaces
  static const Color fieldBorder = Color(0xFFDDC9B7);
  static const Color softBorder = Color(0xFFEAD8C7);
  static const Color quoteBorder = Color(0xFFEAD3C1);
  static const Color softFill = Color(0xFFF7F1EB);
  static const Color softFillAlt = Color(0xFFEFE7DF);
  static const Color surfaceWarm = Color(0xFFFFFAF5);
  static const Color surfaceCream = Color(0xFFFFF8F1);
  static const Color surfaceCardEnd = Color(0xFFFFF7EF);
  static const Color surfaceQuoteEnd = Color(0xFFFFF3EA);
  static const Color navDivider = Color(0xFFDDDDDD);

  // Status & actions
  static const Color successStart = Color(0xFF15803D);
  static const Color successEnd = Color(0xFF22C55E);
  static const Color lateStart = Color(0xFFC2410C);
  static const Color lateEnd = Color(0xFFFB923C);
  static const Color incompleteStart = Color(0xFF1D4ED8);
  static const Color incompleteEnd = Color(0xFF3B82F6);
  static const Color warningStart = Color(0xFFD97706);
  // F0 fix: was 0xFFF59B0B, a typo. No such value exists in scan.html.
  /// web scan.html:7919 "linear-gradient(135deg, #d97706, #f59e0b)"
  static const Color warningEnd = Color(0xFFF59E0B);
  static const Color destructiveStart = Color(0xFF991B1B);
  static const Color destructiveEnd = Color(0xFFEF4444);
  static const Color sundayRed = Color(0xFFDC2626);
  static const Color holidayRose = Color(0xFFBE123C);
  static const Color scanStartGreen = Color(0xFF008000);
  static const Color scanStopRed = Color(0xFFFF0000);
  static const Color disabledGrey = Color(0xFF808080);

  // Tiles & alerts
  static const Color masukTileBg = Color(0xFFECFDF5);
  static const Color pulangTileBg = Color(0xFFEFF6FF);
  static const Color amberCardBg = Color(0xFFFFFBEB);
  static const Color amberText = Color(0xFF8A4308);
  static const Color infoBlue = Color(0xFF007BFF);
  static const Color toastSuccess = Color(0xFF28A745);
  static const Color toastError = Color(0xFFDC3545);

  // Login palette
  static const Color loginBadgeStart = Color(0xFF8B5E3C);
  static const Color loginBadgeEnd = Color(0xFFA47148);
  static const Color loginLoader = Color(0xFF2563EB);
  static const Color loginSubtitle = Color(0xFF555555);
  static const Color loginPrompt = Color(0xFF222222);
  static const Color loginFieldBg = Color(0xFFF7F9FC);
  static const Color loginFieldBorder = Color(0xFFE6E9EF);
  static const Color loginKeyBorder = Color(0xFFE0E6F0);
  static const Color loginKeyText = Color(0xFF111111);

  // Overlays & camera scanner
  static const Color scrim = Color(0xB823140C);
  static const Color scannerSurface = Color(0xFF080808);
  static const Color scannerCard = Color(0xB8140E0A);
  static const Color scannerFeedbackCard = Color(0xE019120D);

  /// Plain dimmed scrim behind the payslip preview (no blur: ui-design rules).
  /// Design/07-slip-gaji/preview.md "Scrim rgba(24,15,10,.78)": alpha .78 is 0xC7.
  static const Color previewScrim = Color(0xC7180F0A);

  /// Card of the payslip preview.
  /// Design/07-slip-gaji/preview.md "modal 378x690, radius 18px, #f8f3ee"
  static const Color previewSurface = Color(0xFFF8F3EE);

  /// Grey area the payslip pages sit on.
  /// Design/07-slip-gaji/preview.md "Page area Grey #d9d9d9"
  static const Color previewBackdrop = Color(0xFFD9D9D9);

  // Parity additions (F0). Each value cites the web rule it comes from.

  /// Plain white surface and text on dark.
  /// web scan.html:705 "background: #fff"
  static const Color white = Color(0xFFFFFFFF);

  // App-only colours (the web has no demo banner or toast shadow). Kept.
  /// APP-ONLY(kept): DEMO banner background.
  static const Color bannerBackground = Color(0xFFFFB300);

  /// APP-ONLY(kept): DEMO banner text.
  static const Color bannerInk = Color(0xDD000000);

  /// APP-ONLY(kept): toast drop shadow.
  static const Color toastShadow = Color(0x33000000);

  // Scan status card variants
  /// web scan.html:311 "linear-gradient(135deg, #475569, #64748b)"
  static const Color stoppedStart = Color(0xFF475569);

  /// web scan.html:311 "linear-gradient(135deg, #475569, #64748b)"
  static const Color stoppedEnd = Color(0xFF64748B);

  /// web scan.html:267 "linear-gradient(135deg, #b91c1c, #ef4444)"
  static const Color errorIconStart = Color(0xFFB91C1C);

  /// web scan.html:267 "linear-gradient(135deg, #b91c1c, #ef4444)"
  static const Color errorIconEnd = Color(0xFFEF4444);

  /// web scan.html:7857 "linear-gradient(135deg, #8a470f, #b86a06)"
  static const Color processingStart = Color(0xFF8A470F);

  /// web scan.html:7857 "linear-gradient(135deg, #8a470f, #b86a06)"
  static const Color processingEnd = Color(0xFFB86A06);

  /// Location error card, top-left of the gradient.
  /// web scan.html:7914 "linear-gradient(135deg, #fffaf0, #fff4df)"
  static const Color locationErrorStart = Color(0xFFFFFAF0);

  /// web scan.html:7914 "linear-gradient(135deg, #fffaf0, #fff4df)"
  static const Color locationErrorEnd = Color(0xFFFFF4DF);

  /// Helper text inside the location error card.
  /// web scan.html:7928 "color: #9a5b20 !important"
  static const Color locationErrorHint = Color(0xFF9A5B20);

  // Surfaces and text
  /// Page background behind the cards.
  /// web scan.html:26 "background: #f4f7fb"
  static const Color pageBackground = Color(0xFFF4F7FB);

  /// Bottom of the info box gradient.
  /// web scan.html:888 "linear-gradient(180deg, #ffffff, #fffaf6)"
  static const Color infoBoxEnd = Color(0xFFFFFAF6);

  /// Bottom of the detail-card gradient.
  /// web scan.html:3411 "linear-gradient(180deg, #fff, #fff9f6)"
  static const Color detailCardEnd = Color(0xFFFFF9F6);

  /// Opening and closing quotation marks around the daily quote.
  /// web scan.html:2354 "color: #b98a62"
  static const Color quoteMark = Color(0xFFB98A62);

  /// Secondary text in the attendance summary card.
  /// web scan.html:2411 "color: #8a684f"
  static const Color summaryMuted = Color(0xFF8A684F);

  /// Attendance summary card, gradient start.
  /// web scan.html:2373 "linear-gradient(135deg, #fff7ed, #ffedd5)"
  static const Color summaryStart = Color(0xFFFFF7ED);

  /// Attendance summary card, gradient end.
  /// web scan.html:2373 "linear-gradient(135deg, #fff7ed, #ffedd5)"
  static const Color summaryEnd = Color(0xFFFFEDD5);

  /// Attendance summary card border.
  /// web scan.html:2374 "border: 1px solid #e8cdb5"
  static const Color summaryBorder = Color(0xFFE8CDB5);

  /// Border of select fields in the period picker.
  /// web scan.html:4636 "border: 1px solid #e4cdb9"
  static const Color periodFieldBorder = Color(0xFFE4CDB9);

  /// Solid destructive button (cancel a leave request).
  /// web css/account.css:1247 "background: #94322b"
  static const Color destructiveSolid = Color(0xFF94322B);

  /// Login spinner track.
  /// web index.html:118 "border: 4px solid #f3f3f3"
  static const Color spinnerTrack = Color(0xFFF3F3F3);

  /// Border of the plain (no header) dialog card.
  /// web scan.html:1473 "border: 1px solid rgba(121, 59, 2, .16)"
  static const Color plainDialogBorder = Color(0x29793B02);

  /// Shadow of the plain dialog card.
  /// web scan.html:1474 "box-shadow: 0 18px 45px rgba(40, 20, 8, .30)"
  static const Color plainDialogShadow = Color(0x4D281408);

  // Attendance status labels (day detail)
  /// web scan.html:1490-1493 "background: #dcfce7"
  static const Color statusCompleteBg = Color(0xFFDCFCE7);

  /// web scan.html:1490-1493 "color: #166534"
  static const Color statusCompleteText = Color(0xFF166534);

  /// web scan.html:1495-1498 "background: #ffedd5"
  static const Color statusLateBg = summaryEnd;

  /// web scan.html:1495-1498 "color: #9a3412"
  static const Color statusLateText = Color(0xFF9A3412);

  /// web scan.html:3751-3754 "background: #dbeafe !important" (overrides
  /// 1500-1503 "#fee2e2"; kit-v1.1 CR-T2-2)
  static const Color statusIncompleteBg = Color(0xFFDBEAFE);

  /// web scan.html:3751-3754 "color: #1e40af !important" (overrides
  /// 1500-1503 "#991b1b"; kit-v1.1 CR-T2-2)
  static const Color statusIncompleteText = Color(0xFF1E40AF);

  /// web scan.html:1505-1508 "background: #efe7df"
  static const Color statusEmptyBg = softFillAlt;

  /// web scan.html:1505-1508 "color: #5a2d12"
  static const Color statusEmptyText = primaryDark;

  // Leave request status chips
  /// web css/account.css:1015 "border: 1px solid #ead8c7"
  static const Color chipBorder = softBorder;

  /// web css/account.css:1017-1018 "color: #745434"
  static const Color chipNeutralText = Color(0xFF745434);

  /// web css/account.css:1028-1030 "border-color: #cce8d1"
  static const Color chipApprovedBorder = Color(0xFFCCE8D1);

  /// web css/account.css:1028-1030 "background: #edf6ec"
  static const Color chipApprovedBg = Color(0xFFEDF6EC);

  /// web css/account.css:1028-1030 "color: #346743"
  static const Color chipApprovedText = Color(0xFF346743);

  /// web css/account.css:1035-1037 "border-color: #f0c8c2"
  static const Color chipRejectedBorder = Color(0xFFF0C8C2);

  /// web css/account.css:1035-1037 "background: #ffefeb"
  static const Color chipRejectedBg = Color(0xFFFFEFEB);

  /// web css/account.css:1035-1037 "color: #94322b"
  static const Color chipRejectedText = destructiveSolid;

  /// web css/account.css:1042-1044 "background: #fff5df"
  static const Color chipPendingBg = Color(0xFFFFF5DF);

  /// web css/account.css:1042-1044 "color: #805515"
  static const Color chipPendingText = Color(0xFF805515);

  // Forms and dialogs
  /// Focus ring of text fields.
  /// web css/account.css:775 "outline: 3px solid rgba(197, 139, 85, .28)"
  static const Color fieldFocusRing = Color(0x47C58B55);

  /// Cancel button text in the period picker.
  /// web scan.html:4668 "color: #6b4227 !important"
  static const Color periodCancelText = Color(0xFF6B4227);

  /// Hairline border of cards and legend chips.
  /// web scan.html:80 "border: 1px solid rgba(121, 59, 2, .12)"
  static const Color hairline = Color(0x1F793B02);

  /// Dashed separator between detail rows.
  /// web scan.html:1548 "border-top: 1px dashed #ead9c8"
  static const Color detailDivider = calendarEmptyBorder;

  /// Month bar button fill on the brown bar.
  /// web scan.html:1312 "background: rgba(255, 255, 255, .18)"
  static const Color onDarkFill = Color(0x2EFFFFFF);

  /// Month bar period trigger fill on the brown bar.
  /// web scan.html:4539 "background: rgba(255, 255, 255, .10)"
  static const Color onDarkFillSoft = Color(0x1AFFFFFF);

  /// Month bar period trigger border on the brown bar.
  /// web scan.html:4540 "border: 1px solid rgba(255, 255, 255, .12)"
  static const Color onDarkBorder = Color(0x1FFFFFFF);

  /// Period picker confirm button gradient.
  /// web scan.html:4662 "linear-gradient(135deg, #7a3b12, #a14d09)"
  static const LinearGradient periodConfirmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accentWarmEnd],
  );

  // Calendar day states
  /// Future day: text.
  /// web scan.html:1428 "color: #a58a76 !important"
  static const Color calendarFutureText = Color(0xFFA58A76);

  /// Past day without records: border.
  /// web scan.html:1436 "border: 1px solid #ead9c8"
  static const Color calendarEmptyBorder = Color(0xFFEAD9C8);

  /// Sunday without records: background.
  /// web scan.html:3567 "background: #fffafa !important"
  static const Color calendarSundayBg = Color(0xFFFFFAFA);

  /// Late and incomplete: orange end of the three-stop gradient.
  /// web scan.html:3734 "#f97316 100%"
  static const Color incompleteLateEnd = Color(0xFFF97316);

  /// Schedule work-day dot and cell: light end of the blue gradient.
  /// web scan.html:1772 "linear-gradient(135deg, #1d4ed8, #60a5fa)"
  static const Color scheduleBlueEnd = Color(0xFF60A5FA);

  /// Legend "empty" dot border.
  /// web scan.html:1369 "border: 1px solid #bfa894"
  static const Color legendEmptyBorder = Color(0xFFBFA894);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accentEnd],
  );

  static const LinearGradient dialogHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [successStart, successEnd],
  );

  static const LinearGradient destructiveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [destructiveStart, destructiveEnd],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warningStart, warningEnd],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white, surfaceCardEnd],
  );

  static const LinearGradient quoteGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceWarm, surfaceQuoteEnd],
  );

  static const LinearGradient loginBadgeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [loginBadgeStart, loginBadgeEnd],
  );

  // Leave-type gradients as drawn on the Riwayat calendar, 135 degrees.
  // web scan.html:2546-2600 "linear-gradient(135deg, #d97706, #fde047)"
  static const LinearGradient leaveTahunan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD97706), Color(0xFFFDE047)],
  );
  static const LinearGradient leaveMelahirkan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFBE185D), Color(0xFFF9A8D4)],
  );
  static const LinearGradient leaveSakit = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF991B1B), Color(0xFFFCA5A5)],
  );
  static const LinearGradient leaveIzin = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E40AF), Color(0xFF93C5FD)],
  );
  static const LinearGradient leaveHaji = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF047857), Color(0xFF6EE7B7)],
  );
  static const LinearGradient leaveUmroh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6D28D9), Color(0xFFC4B5FD)],
  );
  static const LinearGradient leaveDinasLuar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0369A1), Color(0xFF67E8F9)],
  );
  static const LinearGradient leaveOther = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF475569), Color(0xFFCBD5E1)],
  );
  // Leave-type gradients as drawn on the Jadwal calendar. They match Riwayat
  // for Tahunan, Melahirkan, Sakit and Izin and differ for the other four.
  /// web scan.html:4226-4231 "linear-gradient(135deg, #bae6fd, #67e8f9)"
  static const LinearGradient leaveJadwalDinasLuar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFBAE6FD), Color(0xFF67E8F9)],
  );

  /// web scan.html:4235-4236 "linear-gradient(135deg, #d1fae5, #6ee7b7)"
  static const LinearGradient leaveJadwalHaji = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD1FAE5), Color(0xFF6EE7B7)],
  );

  /// web scan.html:4242-4243 "linear-gradient(135deg, #ede9fe, #c4b5fd)"
  static const LinearGradient leaveJadwalUmroh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDE9FE), Color(0xFFC4B5FD)],
  );

  /// web scan.html:4249-4250 "linear-gradient(135deg, #e2e8f0, #cbd5e1)"
  static const LinearGradient leaveJadwalOther = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
  );

  // Text on Riwayat leave cells: dark only for Tahunan, white for the rest.
  /// web scan.html:2546-2551 "color: #5a2d12"
  static const Color leaveTahunanText = primaryDark;

  // Text on Jadwal leave cells that use the light gradients above.
  /// web scan.html:4228 "color: #0c4a6e !important"
  static const Color leaveJadwalDinasLuarText = Color(0xFF0C4A6E);

  /// web scan.html:4236 "color: #065f46 !important"
  static const Color leaveJadwalHajiText = Color(0xFF065F46);

  /// web scan.html:4243 "color: #5b21b6 !important"
  static const Color leaveJadwalUmrohText = Color(0xFF5B21B6);

  /// web scan.html:4250 "color: #334155 !important"
  static const Color leaveJadwalOtherText = Color(0xFF334155);

  // Account dialogs (Pengaturan Akun, Edit Profil). css/account.css styles
  // them on its own, apart from the Beranda popups.

  /// Dimmed scrim behind the account dialogs. No blur in the app.
  /// web css/account.css:9-21 "background: rgba(39, 24, 15, .48)"
  static const Color accountScrim = Color(0x7A27180F);

  /// 1 px border of an account dialog.
  /// web css/account.css:51-71 "border: 1px solid #a87954"
  static const Color accountDialogBorder = Color(0xFFA87954);

  /// Close button fill on the account header.
  /// web css/account.css:77-162 "background: rgba(255, 255, 255, .12)"
  static const Color accountCloseFill = Color(0x1FFFFFFF);

  /// Close button border on the account header.
  /// web css/account.css:77-162 "border: 1px solid rgba(255, 255, 255, .45)"
  static const Color accountCloseBorder = Color(0x73FFFFFF);

  /// Drop shadow of an account dialog.
  /// web css/account.css:51-71 "box-shadow: 0 22px 70px rgba(51, 28, 13, .25)"
  static const List<BoxShadow> accountDialogShadow = [
    BoxShadow(color: Color(0x40331C0D), blurRadius: 70, offset: Offset(0, 22)),
  ];

  // ---- kit-v1.1: CR-T2-1 Riwayat holiday, Sitanala and leave pills ----

  /// Riwayat holiday cell, gradient start.
  /// web scan.html:3353 "background: linear-gradient(135deg, #fff1f2"
  static const Color holidayCellStart = Color(0xFFFFF1F2);

  /// Riwayat holiday cell, gradient end.
  /// web scan.html:3580 "#ffe4e6"
  static const Color holidayCellEnd = Color(0xFFFFE4E6);

  /// Riwayat holiday cell border (selected).
  /// web scan.html:3582 "border: 1.5px solid rgba(225, 29, 72, .34)"
  static const Color holidayCellBorder = Color(0x57E11D48);

  /// Holiday banner, gradient end.
  /// web scan.html:3324 "linear-gradient(135deg, #fff, #fff7f7)"
  static const Color holidayBannerEnd = Color(0xFFFFF7F7);

  /// Holiday banner border.
  /// web scan.html:3322 "border: 1px solid rgba(190, 24, 93, .15)"
  static const Color holidayBannerBorder = Color(0x26BE185D);

  /// Holiday title and today border in dark red.
  /// web scan.html:3369 "#7f1d1d"
  static const Color holidayTitleDark = Color(0xFF7F1D1D);

  /// Holiday note, gradient end.
  /// web scan.html:3804 "linear-gradient(135deg, #fff1f2, #fff8f5)"
  static const Color holidayNoteEnd = Color(0xFFFFF8F5);

  /// Holiday note on a day with attendance, gradient end.
  /// web scan.html:3812 "linear-gradient(135deg, #fff7ed, #fffdf8)"
  static const Color holidayNoteAttendanceEnd = Color(0xFFFFFDF8);

  /// Cuti bersama (joint leave) row fill.
  /// web scan.html:3477 "background: #fffaf3"
  static const Color holidayJointBg = Color(0xFFFFFAF3);

  /// Cuti bersama date and name text.
  /// web scan.html:3518 "color: #b45309"
  static const Color holidayJointDate = Color(0xFFB45309);

  /// Holiday detail icon backgrounds per theme.
  /// web scan.html:3766-3795 ".detail-libur-item.theme-NAME .detail-libur-icon"
  static const Color holidayIconIslam = Color(0xFFECFDF5);
  static const Color holidayIconChristian = Color(0xFFEFF6FF);
  static const Color holidayIconHindu = Color(0xFFFFF7ED);
  static const Color holidayIconBuddhist = Color(0xFFFFFBEB);
  static const Color holidayIconChinese = Color(0xFFFFF1F2);
  static const Color holidayIconNational = Color(0xFFFEF2F2);
  static const Color holidayIconNewYear = Color(0xFFFAF5FF);
  static const Color holidayIconJoint = Color(0xFFF8FAFC);

  /// HUT Sitanala banner, gradient end.
  /// web scan.html:3968 "linear-gradient(135deg, #fff, #fff8ee)"
  static const Color sitanalaBannerEnd = Color(0xFFFFF8EE);

  /// HUT Sitanala banner border.
  /// web scan.html:3908 "border: 1px solid rgba(234, 88, 12, .17)"
  static const Color sitanalaBorder = Color(0x2BEA580C);

  /// Dashed border of an empty (gray) calendar cell.
  /// web scan.html:1429 "border: 1px dashed #d5c5b6"
  static const Color calendarGrayBorder = Color(0xFFD5C5B6);

  /// Leave status pill, pending ("Menunggu").
  /// web scan.html:2711 "background: #fef3c7" and "color: #92400e"
  static const Color statusLeavePendingBg = Color(0xFFFEF3C7);
  static const Color statusLeavePendingText = Color(0xFF92400E);

  /// Leave status pill, cancelled ("Dibatalkan").
  /// web scan.html:2721 "background: #e2e8f0" and "color: #475569"
  static const Color statusLeaveCancelledBg = Color(0xFFE2E8F0);
  static const Color statusLeaveCancelledText = Color(0xFF475569);

  // ---- kit-v1.1: CR-T1-1 ----

  /// Scan status card (success), gradient start.
  /// web scan.html:317 "linear-gradient(135deg, #f0fdf4, #ecfdf5)"
  static const Color statusSuccessStart = Color(0xFFF0FDF4);

  // ---- kit-v1.1: CR-T5-1 login and header ----

  /// Dim layer on the login background photo.
  /// UNSOURCED(kept): the web has no dark overlay (index.html:21-24). The app
  /// dims the photo at 35 % of [scrim] instead of blurring it (ui-design.md:23).
  static const Color loginScrim = Color(0x5923140C);

  /// Login card fill.
  /// UNSOURCED(kept): web index.html:55 "rgba(255, 255, 255, 0.25)" with
  /// blur(10px); the app has no blur, so it uses 88 % white (ui-design.md:23).
  static const Color loginCardBg = Color(0xE0FFFFFF);

  /// Login card border.
  /// UNSOURCED(kept): web index.html:65 "rgba(255, 255, 255, 0.3)"; 60 % white
  /// to match [loginCardBg].
  static const Color loginCardBorder = Color(0x99FFFFFF);

  /// Header date and time pill.
  /// web scan.html:456 "background: rgba(0, 0, 0, .14)"
  static const Color headerMetaBg = Color(0x24000000);

  /// Header avatar circle fill.
  /// web scan.html:405 "background: rgba(255, 255, 255, .16)"
  static const Color headerAvatarBg = Color(0x29FFFFFF);
}
