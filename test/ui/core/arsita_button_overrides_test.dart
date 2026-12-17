import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_test_helpers.dart';

BoxDecoration _decoration(WidgetTester tester) {
  final ink = tester.widget<Ink>(find.byType(Ink));
  return ink.decoration! as BoxDecoration;
}

Color? _textColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.color;

void main() {
  testWidgets('a gradient override replaces the variant gradient', (
    tester,
  ) async {
    await pumpKit(
      tester,
      ArsitaButton(
        label: 'Tampilkan',
        gradient: AppColors.periodConfirmGradient,
        onPressed: () {},
      ),
    );
    final decoration = _decoration(tester);
    expect(decoration.gradient, AppColors.periodConfirmGradient);
    expect(decoration.color, isNull);
    expect(decoration.boxShadow, isNotEmpty);
  });

  testWidgets('a foreground override changes the label colour', (tester) async {
    await pumpKit(
      tester,
      ArsitaButton(
        label: 'Batal',
        variant: ArsitaButtonVariant.dismissSoft,
        flatColor: AppColors.softFillAlt,
        foregroundColor: AppColors.periodCancelText,
        onPressed: () {},
      ),
    );
    expect(_textColor(tester, 'Batal'), AppColors.periodCancelText);
    expect(_decoration(tester).color, AppColors.softFillAlt);
  });

  testWidgets('the override colour survives the disabled state', (
    tester,
  ) async {
    await pumpKit(
      tester,
      const ArsitaButton(
        label: 'Batal',
        variant: ArsitaButtonVariant.dismissSoft,
        foregroundColor: AppColors.periodCancelText,
        onPressed: null,
      ),
    );
    expect(_textColor(tester, 'Batal'), AppColors.periodCancelText);
  });

  testWidgets('without overrides the variant look is unchanged', (
    tester,
  ) async {
    await pumpKit(tester, ArsitaButton(label: 'Simpan', onPressed: () {}));
    expect(_decoration(tester).gradient, isNotNull);
    expect(_textColor(tester, 'Simpan'), AppColors.white);
  });

  testWidgets('a long label stays one line on a small screen', (tester) async {
    await pumpKitSmall(
      tester,
      ArsitaButton(
        label: 'Tampilkan periode yang dipilih sekarang',
        gradient: AppColors.periodConfirmGradient,
        onPressed: () {},
      ),
    );
    expect(tester.getSize(find.byType(Ink)).height, greaterThanOrEqualTo(48));
  });
}
