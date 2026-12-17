import 'package:arsita_mobile/ui/core/strings/app_strings.dart';
import 'package:arsita_mobile/ui/core/widgets/calendar_month_bar.dart';
import 'package:arsita_mobile/ui/core/widgets/leave_type_style.dart';
import 'package:arsita_mobile/ui/core/widgets/month_calendar_grid.dart';
import 'package:arsita_mobile/ui/core/widgets/period_picker_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_test_helpers.dart';

Widget _grid({
  int year = 2026,
  int month = 12,
  ValueChanged<DateTime>? onDayTap,
  bool Function(DateTime)? isDayTappable,
  String? Function(DateTime, String?)? semanticLabelFor,
  List<DateTime>? built,
}) {
  return MonthCalendarGrid<String>(
    year: year,
    month: month,
    dataFor: (date) => date.day == 5 ? 'lima' : null,
    cellBuilder: (context, date, data) {
      built?.add(date);
      return Center(child: Text('${date.day}${data == null ? '' : '*'}'));
    },
    onDayTap: onDayTap,
    isDayTappable: isDayTappable,
    semanticLabelFor: semanticLabelFor,
  );
}

void main() {
  group('MonthCalendarGrid geometry', () {
    test('leading blanks are the weekday of the 1st, Sunday = 0', () {
      expect(MonthCalendarGrid.leadingBlanks(2026, 2), 0); // Sunday
      expect(MonthCalendarGrid.leadingBlanks(2026, 12), 2); // Tuesday
      expect(MonthCalendarGrid.leadingBlanks(2026, 8), 6); // Saturday
    });

    test('week rows are 4, 5 or 6 as in the web', () {
      expect(MonthCalendarGrid.weekRows(2026, 2), 4);
      expect(MonthCalendarGrid.weekRows(2026, 12), 5);
      expect(MonthCalendarGrid.weekRows(2026, 8), 6);
    });

    test('leap February works', () {
      expect(MonthCalendarGrid.weekRows(2024, 2), 5); // 29 days from Thursday
    });
  });

  group('MonthCalendarGrid widget', () {
    testWidgets('draws the weekday header Sunday first', (tester) async {
      await pumpKit(tester, _grid());
      final xs = [
        for (final name in AppStrings.weekdayShort)
          tester.getTopLeft(find.text(name)).dx,
      ];
      expect([...xs]..sort(), xs);
      expect(find.text('Min'), findsOneWidget);
      expect(find.text('Sab'), findsOneWidget);
    });

    testWidgets('builds each day exactly once and passes data', (tester) async {
      final built = <DateTime>[];
      await pumpKit(tester, _grid(built: built));
      expect(built.length, 31);
      expect(built.first, DateTime(2026, 12, 1));
      expect(built.last, DateTime(2026, 12, 31));
      expect(find.text('5*'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
    });

    testWidgets('the 1st sits in the column of its weekday', (tester) async {
      await pumpKit(tester, _grid());
      final first = tester.getTopLeft(find.text('1')).dx;
      final tuesday = tester.getTopLeft(find.text('Sel')).dx;
      final sunday = tester.getTopLeft(find.text('Min')).dx;
      expect((first - tuesday).abs(), lessThan(first - sunday));
    });

    testWidgets('leadingBlankBuilder fills only the cells before day 1', (
      tester,
    ) async {
      await pumpKit(
        tester,
        MonthCalendarGrid<String>(
          year: 2026,
          month: 12,
          dataFor: (date) => null,
          cellBuilder: (context, date, data) => Text('${date.day}'),
          leadingBlankBuilder: (context) =>
              const SizedBox(key: Key('leading-blank')),
        ),
      );
      // 1 December 2026 is a Tuesday, so two cells come before it.
      expect(find.byKey(const Key('leading-blank')), findsNWidgets(2));
    });

    testWidgets('tap reports the date', (tester) async {
      DateTime? tapped;
      await pumpKit(tester, _grid(onDayTap: (d) => tapped = d));
      await tester.tap(find.text('14'));
      expect(tapped, DateTime(2026, 12, 14));
    });

    testWidgets('isDayTappable blocks taps on other days', (tester) async {
      var taps = 0;
      await pumpKit(
        tester,
        _grid(onDayTap: (_) => taps++, isDayTappable: (d) => d.day <= 10),
      );
      await tester.tap(find.text('20'));
      expect(taps, 0);
      await tester.tap(find.text('9'));
      expect(taps, 1);
    });

    testWidgets('without onDayTap nothing reacts', (tester) async {
      await pumpKit(tester, _grid());
      await tester.tap(find.text('14'));
    });

    testWidgets('screen readers hear the date and the extra label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        _grid(
          onDayTap: (_) {},
          semanticLabelFor: (date, data) => data == null ? null : 'Lengkap',
        ),
      );
      expect(find.bySemanticsLabel('5 Desember 2026, Lengkap'), findsOneWidget);
      expect(find.bySemanticsLabel('6 Desember 2026'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a tappable day is announced as a button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        _grid(onDayTap: (_) {}, isDayTappable: (d) => d.day == 6),
      );
      final yes = tester.getSemantics(find.bySemanticsLabel('6 Desember 2026'));
      final no = tester.getSemantics(find.bySemanticsLabel('7 Desember 2026'));
      expect(yes.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(no.hasFlag(SemanticsFlag.isButton), isFalse);
      handle.dispose();
    });

    testWidgets('cells are at least 48 dp high in a six-row month', (
      tester,
    ) async {
      await pumpKit(tester, _grid(month: 8));
      final cell = tester.getSize(
        find.ancestor(of: find.text('10'), matching: find.byType(InkWell)),
      );
      expect(cell.height, greaterThanOrEqualTo(48));
    });

    testWidgets('a six-row month fits 320x568 at text scale 1.3', (
      tester,
    ) async {
      await pumpKitSmall(tester, SingleChildScrollView(child: _grid(month: 8)));
      expect(find.text('31'), findsOneWidget);
    });

    testWidgets('cells grow with the text scale', (tester) async {
      Widget tall() => _grid(month: 12);
      await pumpKit(tester, tall());
      final normal = tester.getSize(find.byType(MonthCalendarGrid<String>));
      await pumpKit(tester, tall(), textScale: 1.3);
      final scaled = tester.getSize(find.byType(MonthCalendarGrid<String>));
      expect(scaled.height, greaterThanOrEqualTo(normal.height));
    });
  });

  group('CalendarMonthBar', () {
    Widget bar({
      VoidCallback? onPrevious,
      VoidCallback? onNext,
      VoidCallback? onPick,
    }) => CalendarMonthBar(
      year: 2026,
      month: 12,
      onPrevious: onPrevious,
      onNext: onNext,
      onPickPeriod: onPick,
    );

    testWidgets('shows the month and year in capitals', (tester) async {
      await pumpKit(tester, bar(onPrevious: () {}, onNext: () {}));
      expect(find.text('DESEMBER 2026'), findsOneWidget);
    });

    testWidgets('buttons call back', (tester) async {
      var previous = 0, next = 0, pick = 0;
      await pumpKit(
        tester,
        bar(
          onPrevious: () => previous++,
          onNext: () => next++,
          onPick: () => pick++,
        ),
      );
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.tap(find.text('DESEMBER 2026'));
      expect([previous, next, pick], [1, 1, 1]);
    });

    testWidgets('a null callback disables its button', (tester) async {
      var next = 0;
      await pumpKit(tester, bar(onPrevious: null, onNext: () => next++));
      await tester.tap(find.byIcon(Icons.chevron_left));
      expect(next, 0);
    });

    testWidgets('every button is at least 48 dp', (tester) async {
      await pumpKit(
        tester,
        bar(onPrevious: () {}, onNext: () {}, onPick: () {}),
      );
      for (final finder in [
        find.ancestor(
          of: find.byIcon(Icons.chevron_left),
          matching: find.byType(InkWell),
        ),
        find.ancestor(
          of: find.byIcon(Icons.chevron_right),
          matching: find.byType(InkWell),
        ),
        find.ancestor(
          of: find.text('DESEMBER 2026'),
          matching: find.byType(InkWell),
        ),
      ]) {
        final size = tester.getSize(finder.first);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('has names for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        bar(onPrevious: () {}, onNext: () {}, onPick: () {}),
      );
      expect(find.bySemanticsLabel(AppStrings.previousMonth), findsOneWidget);
      expect(find.bySemanticsLabel(AppStrings.nextMonth), findsOneWidget);
      expect(
        find.bySemanticsLabel('Desember 2026, ${AppStrings.changePeriod}'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('fits 320x568 at text scale 1.3 with a long month', (
      tester,
    ) async {
      await pumpKitSmall(
        tester,
        CalendarMonthBar(
          year: 2026,
          month: 9,
          onPrevious: () {},
          onNext: () {},
          onPickPeriod: () {},
        ),
      );
    });
  });

  group('PeriodPickerDialog', () {
    test('year window follows the web formula', () {
      // web scan.html:14570-14571: min(now - 6, selected - 3) .. max(now + 6, selected + 3)
      expect(
        PeriodPickerDialog.yearOptions(currentYear: 2026, selectedYear: 2026),
        [for (var y = 2020; y <= 2032; y++) y],
      );
      expect(
        PeriodPickerDialog.yearOptions(currentYear: 2026, selectedYear: 2015),
        [for (var y = 2012; y <= 2032; y++) y],
      );
      expect(
        PeriodPickerDialog.yearOptions(currentYear: 2026, selectedYear: 2040),
        [for (var y = 2020; y <= 2043; y++) y],
      );
    });

    Future<PeriodSelection?> open(
      WidgetTester tester, {
      List<Future<PeriodSelection?>>? sink,
    }) async {
      late BuildContext captured;
      await pumpKit(
        tester,
        Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      );
      final result = PeriodPickerDialog.show(
        captured,
        title: AppStrings.pickPeriodRiwayat,
        initialMonth: 12,
        initialYear: 2026,
        currentYear: 2026,
      );
      sink?.add(result);
      await tester.pumpAndSettle();
      return null;
    }

    testWidgets('shows title, both fields and both buttons', (tester) async {
      await open(tester);
      expect(find.text('Pilih Periode Riwayat'), findsOneWidget);
      expect(find.text('Bulan'), findsOneWidget);
      expect(find.text('Tahun'), findsOneWidget);
      expect(find.text('Desember'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('Tampilkan'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
    });

    testWidgets('Tampilkan returns the chosen month and year', (tester) async {
      final sink = <Future<PeriodSelection?>>[];
      await open(tester, sink: sink);

      await tester.tap(find.text('Desember'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maret').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2024').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tampilkan'));
      await tester.pumpAndSettle();

      expect(await sink.single, (month: 3, year: 2024));
    });

    testWidgets('Batal returns null', (tester) async {
      final sink = <Future<PeriodSelection?>>[];
      await open(tester, sink: sink);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(await sink.single, isNull);
      expect(find.byType(PeriodPickerDialog), findsNothing);
    });

    testWidgets('fits 320x568 at text scale 1.3', (tester) async {
      tester.view.physicalSize = smallPhone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(largeTextScale)),
            child: app!,
          ),
          home: Scaffold(
            body: PeriodPickerDialog(
              title: AppStrings.pickPeriodJadwal,
              initialMonth: 9,
              initialYear: 2026,
              currentYear: 2026,
              onConfirm: (_) {},
              onCancel: () {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('LeaveTypeStyle', () {
    test('codes follow kodeCuti', () {
      const expected = {
        'Tahunan': 'CT',
        'Melahirkan': 'CM',
        'Sakit': 'CS',
        'Izin': 'CI',
        'Ijin': 'CI',
        'Haji': 'CH',
        'Umroh': 'CU',
        'Dinas Luar': 'DL',
      };
      expected.forEach((type, code) {
        expect(LeaveTypeStyle.of(type).code, code, reason: type);
      });
    });

    test('an unknown type falls back to the other style', () {
      final style = LeaveTypeStyle.of('Cuti Besar');
      expect(style.code, 'CK');
      expect(style.isFallback, isTrue);
      expect(LeaveTypeStyle.of('').isFallback, isTrue);
      expect(LeaveTypeStyle.of('Sakit').isFallback, isFalse);
    });

    test('the name is trimmed', () {
      expect(LeaveTypeStyle.of('  Sakit ').code, 'CS');
      expect(LeaveTypeStyle.of('  Sakit ').type, 'Sakit');
    });

    test('Tahunan has dark text, the others white on Riwayat', () {
      expect(LeaveTypeStyle.of('Tahunan').textColor, isNot(Colors.white));
      expect(LeaveTypeStyle.of('Sakit').textColor, const Color(0xFFFFFFFF));
    });

    test('Jadwal differs from Riwayat for the four later types only', () {
      for (final type in ['Tahunan', 'Melahirkan', 'Sakit', 'Izin']) {
        expect(
          LeaveTypeStyle.of(type, surface: LeaveSurface.jadwal).gradient,
          LeaveTypeStyle.of(type).gradient,
          reason: type,
        );
      }
      for (final type in ['Haji', 'Umroh', 'Dinas Luar', 'Cuti Besar']) {
        expect(
          LeaveTypeStyle.of(type, surface: LeaveSurface.jadwal).gradient,
          isNot(LeaveTypeStyle.of(type).gradient),
          reason: type,
        );
      }
    });

    test('every known type has its own gradient on Riwayat', () {
      final gradients = {
        for (final type in [
          'Tahunan',
          'Melahirkan',
          'Sakit',
          'Izin',
          'Haji',
          'Umroh',
          'Dinas Luar',
          'lainnya',
        ])
          LeaveTypeStyle.of(type).gradient,
      };
      expect(gradients.length, 8);
    });
  });
}
