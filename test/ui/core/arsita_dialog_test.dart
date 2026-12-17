import 'package:arsita_mobile/ui/core/widgets/arsita_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_test_helpers.dart';

Widget _dialog({
  ArsitaDialogStyle style = ArsitaDialogStyle.headered,
  bool fullScreen = false,
  Widget? footer,
  Widget? body,
  VoidCallback? onClose,
  String? subtitle,
}) {
  return ArsitaDialog(
    title: 'Judul',
    subtitle: subtitle,
    style: style,
    fullScreen: fullScreen,
    footer: footer,
    onClose: onClose,
    body: body ?? const Text('Isi dialog'),
  );
}

void main() {
  group('ArsitaDialog', () {
    testWidgets('headered style shows title, subtitle and a close action', (
      tester,
    ) async {
      var closed = 0;
      await pumpKit(tester, _dialog(subtitle: 'Sub', onClose: () => closed++));

      expect(find.text('Judul'), findsOneWidget);
      expect(find.text('Sub'), findsOneWidget);
      expect(find.text('Isi dialog'), findsOneWidget);
      // Close icon in the header and the default footer button.
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      expect(closed, 1);
    });

    testWidgets('plain style has no header band and no close icon', (
      tester,
    ) async {
      await pumpKit(
        tester,
        _dialog(style: ArsitaDialogStyle.plain, onClose: () {}),
      );

      expect(find.text('Judul'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      // The only gradient is the footer button's, not a header band.
      final gradients = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .where((box) => (box.decoration as BoxDecoration).gradient != null);
      expect(gradients.length, lessThanOrEqualTo(1));
    });

    testWidgets('fullScreen fills the screen', (tester) async {
      await pumpKit(
        tester,
        _dialog(fullScreen: true, onClose: () {}),
        size: const Size(390, 844),
      );

      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(ArsitaDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(box.width, 390);
      expect(box.height, greaterThan(700));
    });

    testWidgets('is announced as a named route scope', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, _dialog(onClose: () {}));

      final node = tester.getSemantics(find.byType(ArsitaDialog));
      expect(node.hasFlag(SemanticsFlag.scopesRoute), isTrue);
      expect(node.hasFlag(SemanticsFlag.namesRoute), isTrue);
      expect(node.label, contains('Judul'));
      handle.dispose();
    });

    testWidgets('footer stays visible while a long body scrolls', (
      tester,
    ) async {
      await pumpKitSmall(
        tester,
        _dialog(
          onClose: () {},
          footer: const Text('FOOTER'),
          body: Column(children: List.generate(60, (i) => Text('Baris $i'))),
        ),
      );

      expect(find.text('FOOTER'), findsOneWidget);
      final footerBottom = tester.getBottomLeft(find.text('FOOTER')).dy;
      expect(footerBottom, lessThanOrEqualTo(568));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(tester.getBottomLeft(find.text('FOOTER')).dy, footerBottom);
    });

    testWidgets('both styles fit 320x568 at text scale 1.3', (tester) async {
      for (final style in ArsitaDialogStyle.values) {
        await pumpKitSmall(
          tester,
          _dialog(
            style: style,
            subtitle: 'Sub judul yang agak panjang',
            onClose: () {},
          ),
        );
        expect(find.text('Judul'), findsOneWidget, reason: '$style');
      }
    });

    testWidgets('close icon meets the 48 dp touch target', (tester) async {
      await pumpKit(tester, _dialog(onClose: () {}));
      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
