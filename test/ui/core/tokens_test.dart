import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/themes/app_motion.dart';
import 'package:arsita_mobile/ui/core/themes/app_radii.dart';
import 'package:arsita_mobile/ui/core/themes/app_sizes.dart';
import 'package:arsita_mobile/ui/core/themes/app_spacing.dart';
import 'package:arsita_mobile/ui/core/themes/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppText', () {
    final styles = <String, TextStyle>{
      'title': AppText.title,
      'titleLarge': AppText.titleLarge,
      'heading': AppText.heading,
      'greeting': AppText.greeting,
      'body': AppText.body,
      'bodyStrong': AppText.bodyStrong,
      'label': AppText.label,
      'caption': AppText.caption,
      'button': AppText.button,
      'buttonLarge': AppText.buttonLarge,
      'number': AppText.number,
      'quote': AppText.quote,
      'calendarDay4': AppText.calendarDay(4),
      'calendarDay5': AppText.calendarDay(5),
      'calendarDay6': AppText.calendarDay(6),
      'toast': AppText.toast,
      'banner': AppText.banner,
    };

    test('no style is smaller than 11 sp', () {
      styles.forEach((name, style) {
        expect(
          style.fontSize,
          greaterThanOrEqualTo(AppText.captionSize),
          reason: name,
        );
      });
    });

    test('only bundled Inter weights are used', () {
      const bundled = {
        FontWeight.w400,
        FontWeight.w600,
        FontWeight.w700,
        FontWeight.w900,
      };
      styles.forEach((name, style) {
        // `quote` has no explicit weight and inherits regular.
        final weight = style.fontWeight ?? FontWeight.w400;
        expect(bundled, contains(weight), reason: name);
      });
    });

    test('quote is serif italic', () {
      expect(AppText.quote.fontFamily, 'serif');
      expect(AppText.quote.fontStyle, FontStyle.italic);
    });

    test('calendar day number follows the number of week rows', () {
      expect(AppText.calendarDay(4).fontSize, 17);
      expect(AppText.calendarDay(5).fontSize, 16);
      expect(AppText.calendarDay(6).fontSize, 15);
    });
  });

  group('AppSizes', () {
    test('touch target is 48 dp', () {
      expect(AppSizes.minTouchTarget, 48);
    });

    test('calendar cells shrink as week rows grow', () {
      expect(
        AppSizes.calendarCellMin4Weeks,
        greaterThan(AppSizes.calendarCellMin5Weeks),
      );
      expect(
        AppSizes.calendarCellMin5Weeks,
        greaterThan(AppSizes.calendarCellMin6Weeks),
      );
    });
  });

  group('AppSpacing and AppRadii', () {
    test('spacing scale is strictly increasing', () {
      const scale = [
        AppSpacing.s2,
        AppSpacing.s4,
        AppSpacing.s6,
        AppSpacing.s8,
        AppSpacing.s10,
        AppSpacing.s12,
        AppSpacing.s14,
        AppSpacing.s16,
        AppSpacing.s18,
        AppSpacing.s20,
        AppSpacing.s24,
      ];
      for (var i = 1; i < scale.length; i++) {
        expect(scale[i], greaterThan(scale[i - 1]));
      }
    });

    test('radii are strictly increasing and pill is fully round', () {
      const scale = [
        AppRadii.r8,
        AppRadii.r12,
        AppRadii.r14,
        AppRadii.r18,
        AppRadii.r22,
        AppRadii.r24,
        AppRadii.pill,
      ];
      for (var i = 1; i < scale.length; i++) {
        expect(scale[i], greaterThan(scale[i - 1]));
      }
    });
  });

  group('AppMotion.of', () {
    Future<Duration> read(WidgetTester tester, {required bool disabled}) async {
      late Duration result;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: disabled),
          child: Builder(
            builder: (context) {
              result = AppMotion.of(context, AppMotion.quick);
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('keeps the duration when animations are on', (tester) async {
      expect(await read(tester, disabled: false), AppMotion.quick);
    });

    testWidgets('returns zero when animations are removed', (tester) async {
      expect(await read(tester, disabled: true), Duration.zero);
    });
  });

  group('AppColors', () {
    test('warning gradient ends at the web value #f59e0b', () {
      expect(AppColors.warningEnd, const Color(0xFFF59E0B));
    });
  });
}
