import 'package:flutter/painting.dart';

/// Named text styles. Same citation format as `AppSpacing`.
///
/// Styles carry size, weight and line height only. Add the colour at the call
/// site with `copyWith(color: AppColors.…)`. The font family comes from
/// `AppTheme` (Inter), except [quote].
///
/// **Weights.** Only Inter 400, 600, 700 and 900 are bundled. Web weights 800,
/// 850 and 950 are written here as `w900`. This assumes the engine picks the
/// next heavier face for an 800 request, as CSS font matching does; it has
/// not been compared on a device.
///
/// **Sizes.** The web uses 7–10 sp in places; the app never goes below
/// [captionSize] (11 sp), a deliberate fix from `.agents/rules/ui-design.md`.
abstract final class AppText {
  /// Smallest text size in the app.
  /// rule .agents/rules/ui-design.md:18 "no text below 11 sp"
  /// web scan.html:1256 "font-size: 11px"
  static const double captionSize = 11;

  /// Dialog and popup heading.
  /// web scan.html:2113-2115 "font-size: 18px !important"
  /// web scan.html:2113-2115 "font-weight: 900 !important"
  /// web scan.html:2115 "line-height: 1.25"
  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w900,
    height: 1.25,
  );

  /// Large heading (account dialog, confirm dialog).
  /// web css/account.css:92-98 "font-size: 20px"
  /// web css/account.css:92-98 "font-weight: 800"
  /// web css/account.css:92-98 "line-height: 1.3"
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    height: 1.3,
  );

  /// Signed-in name in the header bar, at 390 px.
  /// web scan.html:518-520 "font-size: 16.5px !important"
  /// web scan.html:437 "font-weight: 900 !important"
  /// web scan.html:436 "line-height: 1.12"
  static const TextStyle heading = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w900,
    height: 1.12,
  );

  /// Greeting line above the daily quote.
  /// web scan.html:2301-2304 "font-size: 15px"
  /// web scan.html:2301-2304 "font-weight: 900"
  /// web scan.html:2301-2304 "line-height: 1.35"
  static const TextStyle greeting = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w900,
    height: 1.35,
  );

  /// Body text in cards and detail boxes.
  /// web scan.html:1532-1534 "font-size: 13px"
  /// web scan.html:1532-1534 "line-height: 1.45"
  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  /// Larger body text and text inside form fields.
  /// web css/account.css:759-760 "font-size: 14px"
  /// web css/account.css:759-760 "line-height: 1.4"
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Month and year in the calendar bar, upper case.
  /// web scan.html:4572-4578 "font-size: 15px"
  /// web scan.html:4572-4578 "font-weight: 900"
  /// web scan.html:4572-4578 "letter-spacing: .45px"
  static const TextStyle periodTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w900,
    letterSpacing: 0.45,
    height: 1,
  );

  /// Selected value in a select field of the period picker.
  /// web scan.html:4641-4642 "font-size: 14px"
  /// web scan.html:4641-4642 "font-weight: 800"
  static const TextStyle selectValue = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w900,
  );

  /// Small status chip text.
  /// web css/account.css:1019-1021 "font-size: 11px"
  /// web css/account.css:1019-1021 "font-weight: 700"
  /// web css/account.css:1019-1021 "line-height: 1.3"
  static const TextStyle chip = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  /// Status label on the day detail.
  /// web scan.html:1486-1487 "font-weight: 900"
  /// web scan.html:1486-1487 "font-size: 12px"
  static const TextStyle statusLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w900,
  );

  /// Strong body text: status line, time values.
  /// web scan.html:126-128 "font-size: 14px"
  /// web scan.html:126-128 "font-weight: 900"
  /// web scan.html:127 "line-height: 1.28"
  static const TextStyle bodyStrong = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w900,
    height: 1.28,
  );

  /// Field and group labels.
  /// web scan.html:1538-1540 "font-weight: 900"
  /// web scan.html:1532-1534 "font-size: 13px"
  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  /// Helper text, legends, navigation labels. Never below [captionSize].
  /// web scan.html:1256 "font-size: 11px"
  /// web scan.html:143 "font-weight: 700"
  /// web scan.html:142 "line-height: 1.25"
  static const TextStyle caption = TextStyle(
    fontSize: captionSize,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  /// Standard button label.
  /// web scan.html:3149-3153 "font-size: 14px"
  /// web scan.html:1510-1516 "font-weight: 800"
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w900,
  );

  /// Primary call-to-action label (Mulai Scan).
  /// web scan.html:197-199 "font-size: 15px"
  /// web scan.html:197-199 "font-weight: 900"
  static const TextStyle buttonLarge = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w900,
    letterSpacing: 0.15,
  );

  /// Big figure (Total Kehadiran).
  /// web scan.html:2812-2814 "font-size: 17px"
  /// web scan.html:2427-2433 "font-weight: 900"
  /// web scan.html:2427-2433 "line-height: 1"
  static const TextStyle number = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w900,
    height: 1,
  );

  /// Daily quote body. System serif, because Android has no Georgia.
  /// web scan.html:1596-1599 "font-size: 13px"
  /// web scan.html:1596-1599 "line-height: 1.58"
  /// web scan.html:1596-1599 "font-style: italic"
  /// web scan.html:1596-1599 "font-family: Georgia"
  static const TextStyle quote = TextStyle(
    fontFamily: 'serif',
    fontSize: 13,
    fontStyle: FontStyle.italic,
    height: 1.58,
  );

  /// Day number inside a calendar cell. The web picks the size from the number
  /// of week rows so that cells fit; [weekRows] is 4, 5 or 6.
  /// web scan.html:3100-3103 "font-size: 15px"
  /// web scan.html:3100-3103 "font-weight: 900"
  /// web scan.html:3105-3107 "font-size: 17px"
  /// web scan.html:3109-3111 "font-size: 16px"
  static TextStyle calendarDay(int weekRows) {
    final double size = switch (weekRows) {
      4 => 17,
      5 => 16,
      _ => 15,
    };
    return TextStyle(fontSize: size, fontWeight: FontWeight.w900);
  }

  /// Label on a PIN keypad key.
  /// web index.html:99-100 "font-size: 20px"
  /// web index.html:99-100 "font-weight: 600"
  static const TextStyle keypadKey = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  /// Toast message.
  /// UNSOURCED(kept): existing 13/w700. The web toast is 16 bold:
  /// web css/style.css:45-46 "font-size: 16px" (open question, see F0 report)
  static const TextStyle toast = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );

  /// Text of the DEMO banner.
  /// APP-ONLY(kept): the web has no demo banner.
  static const TextStyle banner = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );

  /// Title of an account dialog on a phone.
  /// web css/account.css:1272-1278 "font-size: 19px"
  /// web css/account.css:77-162 "font-weight: 800"
  /// web css/account.css:77-162 "line-height: 1.3"
  static const TextStyle accountTitle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w900,
    height: 1.3,
  );

  /// Line under the account dialog title.
  /// web css/account.css:77-162 "font-size: 13px"
  /// web css/account.css:77-162 "line-height: 1.5"
  static const TextStyle accountDescription = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// Employee name at the top of the account menu.
  /// web css/account.css:164-175 "font-size: 15px"
  /// web css/account.css:164-175 "font-weight: 700"
  static const TextStyle accountName = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );

  /// Title of an account action row.
  /// web css/account.css:114-116 "font-size: 14px"
  /// web css/account.css:114-116 "font-weight: 700"
  /// web css/account.css:114-116 "line-height: 1.35"
  static const TextStyle accountActionTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  /// Description under an account action title.
  /// web css/account.css:177-218 "font-size: 12px"
  /// web css/account.css:177-218 "font-weight: 400"
  /// web css/account.css:177-218 "line-height: 1.5"
  static const TextStyle accountActionDescription = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// The multiplication sign on the account dialog close button.
  /// web css/account.css:77-162 "font-size: 25px"
  /// web css/account.css:77-162 "font-weight: 700"
  /// web css/account.css:77-162 "line-height: 1"
  static const TextStyle accountCloseGlyph = TextStyle(
    fontSize: 25,
    fontWeight: FontWeight.w700,
    height: 1,
  );

  /// "ARSITA" badge on the login card.
  /// web index.html:156 "font-size: 36px", 155 "font-weight: 700",
  /// 159 "letter-spacing: 2.5px"
  static const TextStyle loginBadge = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.5,
  );

  /// "Masukkan PIN" prompt on the login card.
  /// web index.html:172 "font-size: 16px"; h3 is bold by default (700)
  static const TextStyle loginPrompt = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );
}
