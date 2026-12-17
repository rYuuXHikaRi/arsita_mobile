import 'package:arsita_mobile/ui/core/widgets/arsita_date_field.dart';
import 'package:arsita_mobile/ui/core/widgets/arsita_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_test_helpers.dart';

void main() {
  group('ArsitaTextField', () {
    testWidgets('shows the label and passes typing to the controller', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? changed;
      await pumpKit(
        tester,
        ArsitaTextField(
          label: 'Alasan Pengajuan',
          controller: controller,
          onChanged: (value) => changed = value,
        ),
      );

      expect(find.text('Alasan Pengajuan'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Sakit kepala');
      expect(controller.text, 'Sakit kepala');
      expect(changed, 'Sakit kepala');
    });

    testWidgets('shows an error text under the field', (tester) async {
      await pumpKit(
        tester,
        const ArsitaTextField(label: 'Alasan', errorText: 'Wajib diisi'),
      );
      expect(find.text('Wajib diisi'), findsOneWidget);
    });

    testWidgets('is at least 48 dp high', (tester) async {
      await pumpKit(tester, const ArsitaTextField(label: 'Alasan'));
      expect(
        tester.getSize(find.byType(TextField)).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('shows a focus ring while focused', (tester) async {
      await pumpKit(tester, const ArsitaTextField(label: 'Alasan'));
      List<BoxShadow>? shadows() {
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.byType(TextField),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).boxShadow;
      }

      expect(shadows(), isNull);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(shadows(), isNotEmpty);
    });

    testWidgets('is named by its label for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, const ArsitaTextField(label: 'Alasan Pengajuan'));
      expect(find.bySemanticsLabel('Alasan Pengajuan'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('fits 320x568 at text scale 1.3 with a multi-line field', (
      tester,
    ) async {
      await pumpKitSmall(
        tester,
        const ArsitaTextField(
          label: 'Alasan Pengajuan yang cukup panjang untuk membungkus',
          minLines: 3,
          maxLines: 5,
          errorText: 'Pesan kesalahan yang cukup panjang untuk membungkus',
        ),
      );
    });

    testWidgets('a password field stays one line', (tester) async {
      await pumpKit(
        tester,
        const ArsitaTextField(label: 'PIN', obscureText: true, maxLines: 4),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).maxLines, 1);
    });
  });

  group('ArsitaDateField', () {
    final first = DateTime(2026, 1, 1);
    final last = DateTime(2026, 12, 31);

    testWidgets('formats the value as dd/MM/yyyy', (tester) async {
      await pumpKit(
        tester,
        ArsitaDateField(
          label: 'Tanggal Mulai',
          value: DateTime(2026, 3, 5),
          firstDate: first,
          lastDate: last,
          onChanged: (_) {},
        ),
      );
      expect(find.text('05/03/2026'), findsOneWidget);
    });

    testWidgets('shows the hint while empty', (tester) async {
      await pumpKit(
        tester,
        ArsitaDateField(
          label: 'Tanggal Mulai',
          value: null,
          hint: 'Pilih tanggal',
          firstDate: first,
          lastDate: last,
          onChanged: (_) {},
        ),
      );
      expect(find.text('Pilih tanggal'), findsOneWidget);
    });

    testWidgets('picking a date reports it', (tester) async {
      DateTime? picked;
      await pumpKit(
        tester,
        ArsitaDateField(
          label: 'Tanggal Mulai',
          value: DateTime(2026, 3, 5),
          firstDate: first,
          lastDate: last,
          onChanged: (date) => picked = date,
        ),
      );

      await tester.tap(find.text('05/03/2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('12'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(picked, DateTime(2026, 3, 12));
    });

    testWidgets('does not open when disabled', (tester) async {
      await pumpKit(
        tester,
        ArsitaDateField(
          label: 'Tanggal Mulai',
          value: DateTime(2026, 3, 5),
          firstDate: first,
          lastDate: last,
          onChanged: (_) {},
          enabled: false,
        ),
      );
      await tester.tap(find.text('05/03/2026'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
    });

    testWidgets('is a button with label and value for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        ArsitaDateField(
          label: 'Tanggal Mulai',
          value: DateTime(2026, 3, 5),
          firstDate: first,
          lastDate: last,
          onChanged: (_) {},
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Tanggal Mulai'));
      expect(node.value, '5 Maret 2026');
      handle.dispose();
    });

    testWidgets('is at least 48 dp high and fits a small screen', (
      tester,
    ) async {
      await pumpKitSmall(
        tester,
        ArsitaDateField(
          label: 'Tanggal Selesai yang cukup panjang untuk membungkus',
          value: null,
          firstDate: first,
          lastDate: last,
          onChanged: (_) {},
          errorText:
              'Tanggal selesai tidak boleh lebih awal dari tanggal mulai',
        ),
      );
      expect(
        tester.getSize(find.byType(InkWell).first).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
