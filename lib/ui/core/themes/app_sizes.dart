/// Fixed sizes in dp. Same citation format as `AppSpacing`.
abstract final class AppSizes {
  /// Smallest touch target. Not from the web: it fixes a web defect.
  /// rule .agents/rules/ui-design.md:18 "touch targets at least 48 dp"
  static const double minTouchTarget = 48;

  /// Top bar height.
  /// web scan.html:356 "height: 60px"
  static const double headerHeight = 60;

  /// Bottom navigation height (without its 1 px top border).
  /// web scan.html:1219 "height: 55px"
  static const double bottomNavHeight = 55;

  /// Header avatar, outer box.
  /// web scan.html:395 "width: 48px"
  static const double avatar = 48;

  /// Bottom navigation icon.
  /// web scan.html:1251 "font-size: 18px"
  static const double navIcon = 18;

  /// Icon square in the scan status card.
  /// web scan.html:75 "grid-template-columns: 46px minmax(0, 1fr)"
  static const double statusIcon = 46;

  /// Icon square in the attendance time tiles.
  /// web scan.html:958 "width: 31px"
  static const double tileIcon = 31;

  /// Calendar day cell minimum height, month with 4 week rows.
  /// web scan.html:3089 "min-height: 57px"
  static const double calendarCellMin4Weeks = 57;

  /// Calendar day cell minimum height, month with 5 week rows.
  /// web scan.html:3093 "min-height: 49px"
  static const double calendarCellMin5Weeks = 49;

  /// Calendar day cell minimum height, month with 6 week rows.
  /// web scan.html:3097 "min-height: 40px"
  static const double calendarCellMin6Weeks = 40;

  /// Gap between calendar cells.
  /// web scan.html:3068 "gap: 5px"
  static const double calendarGap = 5;

  // Sizes below were kept from the first implementation. The web has no
  // counterpart (loading buttons, toasts with icons) or uses a slightly
  // different value; each one says which. They are listed in the F0 report.

  /// Spinner inside a loading button.
  /// APP-ONLY(kept): the web has no loading button.
  static const double buttonSpinner = 18;

  /// Icon inside a button.
  /// APP-ONLY(kept): the web buttons carry no leading icon widget.
  static const double buttonIcon = 18;

  /// Widest dialog.
  /// UNSOURCED(kept): the web uses 430 ("max-width: 430px" at scan.html:1277).
  static const double dialogMaxWidth = 420;

  /// Tallest dialog, as a share of the screen height.
  /// UNSOURCED(kept): the web uses "max-height: 90%" at scan.html:709.
  static const double dialogMaxHeightFactor = 0.88;

  /// Widest confirm dialog.
  /// UNSOURCED(kept): no web counterpart (SweetAlert default).
  static const double confirmMaxWidth = 340;

  /// Outer circle of the confirm dialog icon.
  /// UNSOURCED(kept): no web counterpart (SweetAlert default).
  static const double confirmIconCircle = 76;

  /// Glyph inside the confirm dialog circle.
  /// UNSOURCED(kept): no web counterpart (SweetAlert default).
  static const double confirmIcon = 36;

  /// Ring width of the confirm dialog circle.
  /// UNSOURCED(kept): no web counterpart (SweetAlert default).
  static const double confirmIconRing = 4;

  /// Widest toast.
  /// UNSOURCED(kept): the web toast has no maximum width.
  static const double toastMaxWidth = 360;

  /// Icon inside a toast.
  /// UNSOURCED(kept): the web toast icon is a 16 px glyph.
  static const double toastIcon = 20;

  /// Icon in empty and error views.
  /// UNSOURCED(kept): the web has no such views.
  static const double stateIcon = 48;

  /// Widest error view body.
  /// UNSOURCED(kept): the web has no such view.
  static const double errorViewMaxWidth = 360;

  /// Height of a PIN keypad key (14 px padding above and below a 20 px label).
  /// web index.html:98 "padding: 14px 0"
  static const double pinKeyHeight = 54;

  /// Height of the PIN field.
  /// web index.html:76 "height: 48px"
  static const double pinFieldHeight = 48;

  /// One filled or empty PIN dot.
  /// APP-ONLY(kept): the web field shows password characters, not dots.
  static const double pinDot = 14;

  /// Ring width of a PIN dot.
  /// APP-ONLY(kept): the web field shows password characters, not dots.
  static const double pinDotRing = 2;

  /// Widest period picker dialog.
  /// web scan.html:4583 "width: min(88vw, 350px) !important"
  static const double periodDialogMaxWidth = 350;

  /// Widest account dialog (menu).
  /// web css/account.css:51-71 "max-width: 440px"
  static const double accountDialogMaxWidth = 440;

  /// Space the account overlay leaves around its dialog on a phone.
  /// web css/account.css:1262-1264 "padding: 12px"
  static const double accountOverlayPadding = 12;

  /// Icon column of an account action row.
  /// web css/account.css:194-197 "width: 24px"
  static const double accountActionIconColumn = 24;

  /// Glyph size of an account action row.
  /// web css/account.css:194-197 "font-size: 21px"
  static const double accountActionIcon = 21;

  /// Login logo, width and height.
  /// web index.html:47 "width: 100px"
  static const double loginLogo = 100;

  /// Login card outer width: 320 + 2 x 22 padding + 2 x 1 border.
  /// web index.html:54 "width: 320px", 60 "padding: 22px", 65 "border: 1px"
  static const double loginCardMaxWidth = 366;

  /// Login loader circle.
  /// web index.html:121 "width: 30px"
  static const double loginLoader = 30;

  /// Footer buttons of the payslip preview stay side by side only when the
  /// width, divided by the text scale, is at least this many dp. Below it they
  /// stack, so "Download Slip Gaji" is never cut.
  /// APP-ONLY: the web footer is a fixed 278 + 78 px row.
  static const double previewFooterRowMinWidth = 270;

  /// Person icon in the header avatar.
  /// web scan.html:515 "font-size: 12px"
  static const double headerAvatarIcon = 12;
}
