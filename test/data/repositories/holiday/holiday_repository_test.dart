import 'package:arsita_mobile/data/repositories/holiday/asset_holiday_repository.dart';
import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/data/repositories/holiday/sitanala_config.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AssetHolidayRepository', () {
    test(
      'loads holidays for 2026 from bundled assets/data/holidays-id.json',
      () async {
        final repo = AssetHolidayRepository();
        final result = await repo.holidaysForYear(2026);
        final rows = (result as Ok<List<HolidayEntry>>).value;

        expect(rows, isNotEmpty);
        expect(rows.every((r) => r.date.startsWith('2026-')), isTrue);
        expect(
          rows.any(
            (r) =>
                r.date == '2026-12-24' &&
                r.isJoint &&
                r.name == 'Cuti Bersama Kelahiran Yesus Kristus',
          ),
          isTrue,
        );
        expect(
          rows.any(
            (r) =>
                r.date == '2026-12-25' &&
                !r.isJoint &&
                r.name.contains('Natal'),
          ),
          isTrue,
        );
        expect(() => rows.add(rows.first), throwsUnsupportedError);
      },
    );

    test('returns an empty list for a year outside the bundled file', () async {
      final repo = AssetHolidayRepository();
      final result2035 = await repo.holidaysForYear(2035);
      final result2024 = await repo.holidaysForYear(2024);

      expect((result2035 as Ok<List<HolidayEntry>>).value, isEmpty);
      expect((result2024 as Ok<List<HolidayEntry>>).value, isEmpty);
    });
  });

  group('SitanalaConfig', () {
    test('computes anniversary only for July after founding year 1951', () {
      final july2026 = SitanalaConfig.forMonth(year: 2026, month: 7);
      expect(july2026, isNotNull);
      expect(july2026!.date, '2026-07-28');
      expect(july2026.anniversary, 75);

      expect(SitanalaConfig.forMonth(year: 2026, month: 12), isNull);
      expect(SitanalaConfig.forMonth(year: 1951, month: 7), isNull);
      expect(SitanalaConfig.forMonth(year: 1950, month: 7), isNull);
    });
  });
}
