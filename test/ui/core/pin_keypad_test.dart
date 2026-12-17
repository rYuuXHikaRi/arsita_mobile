import 'package:arsita_mobile/ui/core/widgets/pin_keypad.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_test_helpers.dart';

class _Calls {
  final digits = <String>[];
  int backspace = 0;
  int clear = 0;
  int feedback = 0;
}

PinKeypad _keypad(_Calls calls, {bool disabled = false}) => PinKeypad(
  disabled: disabled,
  onDigit: calls.digits.add,
  onBackspace: () => calls.backspace++,
  onClear: () => calls.clear++,
  onFeedback: () => calls.feedback++,
);

void main() {
  group('PinKeypad', () {
    testWidgets('shows keys 1-9, backspace, 0 and clear in order', (
      tester,
    ) async {
      await pumpKit(tester, _keypad(_Calls()));
      final labels = [
        for (final row in PinKeypad.layout)
          for (final key in row) key.face,
      ];
      expect(labels, [
        '1', '2', '3', '4', '5', '6', '7', '8', '9', '⌫', '0', 'C', //
      ]);
      for (final label in labels) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('each key triggers its action and feedback', (tester) async {
      final calls = _Calls();
      await pumpKit(tester, _keypad(calls));
      await tester.tap(find.text('7'));
      await tester.tap(find.text('0'));
      await tester.tap(find.text('⌫'));
      await tester.tap(find.text('C'));
      expect(calls.digits, ['7', '0']);
      expect(calls.backspace, 1);
      expect(calls.clear, 1);
      expect(calls.feedback, 4);
    });

    testWidgets('a disabled keypad ignores taps', (tester) async {
      final calls = _Calls();
      await pumpKit(tester, _keypad(calls, disabled: true));
      await tester.tap(find.text('5'));
      await tester.tap(find.text('⌫'));
      expect(calls.digits, isEmpty);
      expect(calls.backspace, 0);
      expect(calls.feedback, 0);
    });

    testWidgets('keys are named by what they do, not by their glyph', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, _keypad(_Calls()));
      expect(find.bySemanticsLabel('Angka 5'), findsOneWidget);
      expect(find.bySemanticsLabel('Hapus satu digit'), findsOneWidget);
      expect(find.bySemanticsLabel('Bersihkan PIN'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('every key is one button node, not two', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, _keypad(_Calls()));
      final nodes = find.bySemanticsLabel('Angka 5').evaluate();
      expect(nodes.length, 1);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Angka 5'))
            .hasFlag(SemanticsFlag.isButton),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('a disabled key is announced as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, _keypad(_Calls(), disabled: true));
      final node = tester.getSemantics(find.bySemanticsLabel('Angka 5'));
      expect(node.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(node.hasFlag(SemanticsFlag.isEnabled), isFalse);
      handle.dispose();
    });

    testWidgets('meets the tap target and label guidelines on a small phone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKitSmall(tester, _keypad(_Calls()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keys are at least 48 dp high', (tester) async {
      await pumpKit(tester, _keypad(_Calls()));
      final size = tester.getSize(
        find.ancestor(of: find.text('1'), matching: find.byType(InkWell)),
      );
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  group('PinDots', () {
    testWidgets('announces the progress as one label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, const PinDots(length: 6, filled: 2));
      expect(find.bySemanticsLabel('PIN 2 dari 6 digit'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('draws one dot per digit and fills the entered ones', (
      tester,
    ) async {
      await pumpKit(tester, const PinDots(length: 6, filled: 3));
      final dots = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(PinDots),
              matching: find.byType(Container),
            ),
          )
          .where(
            (c) =>
                c.decoration is BoxDecoration &&
                (c.decoration as BoxDecoration).shape == BoxShape.circle,
          )
          .toList();
      expect(dots.length, 6);
      final filled = dots
          .where(
            (c) => (c.decoration as BoxDecoration).color != Colors.transparent,
          )
          .length;
      expect(filled, 3);
    });

    testWidgets('fits a small screen', (tester) async {
      await pumpKitSmall(tester, const PinDots(length: 6, filled: 6));
    });
  });
}
