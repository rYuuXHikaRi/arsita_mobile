/// Corner radii in dp. Same citation format as `AppSpacing`.
///
/// Dialog, card, button and field radii that widgets read from the theme live
/// in `ArsitaTheme`; this class holds the plain values behind them.
abstract final class AppRadii {
  /// Buttons in the calendar month bar.
  /// web scan.html:2767-2772 "border-radius: 9px"
  static const double r9 = 9;

  /// Legend dot.
  /// web scan.html:2891 "border-radius: 3px"
  static const double r3 = 3;

  /// A payslip page in the preview.
  /// Design/07-slip-gaji/preview.md "page white, radius 6px"
  static const double r6 = 6;

  /// web css/style.css:44 "border-radius: 8px"
  static const double r8 = 8;

  /// Form fields.
  /// web css/account.css:755 "border-radius: 10px"
  static const double r10 = 10;

  /// web scan.html:2764 "border-radius: 12px"
  static const double r12 = 12;

  /// web scan.html:946 "border-radius: 14px"
  static const double r14 = 14;

  /// web scan.html:81 "border-radius: 18px"
  static const double r18 = 18;

  /// Account dialog corners on a phone (540 px and narrower).
  /// web css/account.css:1266-1270 "border-radius: 20px"
  static const double r20 = 20;

  /// web scan.html:1278 "border-radius: 22px"
  static const double r22 = 22;

  /// web css/account.css:60 "border-radius: 24px"
  static const double r24 = 24;

  /// Fully rounded pill or badge.
  /// web scan.html:3120 "border-radius: 999px"
  static const double pill = 999;

  /// Login card corners.
  /// web index.html:59 "border-radius: 30px"
  static const double r30 = 30;
}
