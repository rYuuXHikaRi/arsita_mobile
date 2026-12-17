/// Spacing scale in dp. The web is measured at 390 px, so 1 CSS px = 1 dp
/// (`.agents/rules/ui-design.md`). The name is the value.
///
/// Every constant cites the web rule it was read from in the form
/// `web <file>:<lines> "<css text>"`, relative to `../Web/client_web/`.
abstract final class AppSpacing {
  /// web scan.html:1009 "margin-top: 2px"
  static const double s2 = 2;

  /// web scan.html:2763 "padding: 4px 6px"
  static const double s4 = 4;

  /// web scan.html:2763 "padding: 4px 6px"
  static const double s6 = 6;

  /// web css/account.css:739 "margin-bottom: 7px"
  static const double s7 = 7;

  /// web scan.html:940 "gap: 8px"
  static const double s8 = 8;

  /// web scan.html:4607 "gap: 9px"
  static const double s9 = 9;

  /// web scan.html:2110 "gap: 10px"
  static const double s10 = 10;

  /// web scan.html:183 "margin: 12px auto 0"
  static const double s12 = 12;

  /// web scan.html:71 "padding: 12px 14px"
  static const double s14 = 14;

  /// web scan.html:2111 "margin: 2px 0 16px"
  static const double s16 = 16;

  /// web scan.html:184 "padding: 12px 18px"
  static const double s18 = 18;

  /// Top padding of the account dialog header on a phone.
  /// web css/account.css:1272-1278 "padding: 19px 18px 16px"
  static const double s19 = 19;

  /// web scan.html:706 "padding: 20px"
  static const double s20 = 20;

  /// web css/account.css:77-85 "padding: 22px 24px 19px"
  static const double s24 = 24;

  /// Login card padding.
  /// web index.html:60 "padding: 22px"
  static const double s22 = 22;
}
