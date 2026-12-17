import 'package:arsita_mobile/data/repositories/holiday/holiday_repository.dart';
import 'package:arsita_mobile/ui/home/view_models/holiday_day_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_holiday_repository.dart';

void main() {
  group('HolidayDayLookup', () {
    test(
      'is false until the year has loaded, then true on a holiday',
      () async {
        final lookup = HolidayDayLookup(
          FakeHolidayRepository(
            initialByYear: {
              2026: const [
                HolidayEntry(
                  date: '2026-12-25',
                  name: 'Hari Raya Natal',
                  isJoint: false,
                ),
                HolidayEntry(
                  date: '2026-12-24',
                  name: 'Cuti Bersama Natal',
                  isJoint: true,
                ),
              ],
            },
          ),
        );
        final natal = DateTime.utc(2026, 12, 25, 1);

        expect(lookup.contains(natal), isFalse);
        await Future<void>.delayed(Duration.zero);

        expect(lookup.contains(natal), isTrue);
        expect(lookup.contains(DateTime.utc(2026, 12, 24, 1)), isTrue);
        expect(lookup.contains(DateTime.utc(2026, 12, 26, 1)), isFalse);
      },
    );

    test('reads the date in WIB, not UTC', () async {
      final lookup = HolidayDayLookup(
        FakeHolidayRepository(
          initialByYear: {
            2026: const [
              HolidayEntry(
                date: '2026-12-25',
                name: 'Hari Raya Natal',
                isJoint: false,
              ),
            ],
          },
        ),
      );
      lookup.contains(DateTime.utc(2026, 12, 25));
      await Future<void>.delayed(Duration.zero);

      // 24 Dec 18:00 UTC is already 25 Dec 01:00 in WIB.
      expect(lookup.contains(DateTime.utc(2026, 12, 24, 18)), isTrue);
      // 25 Dec 18:00 UTC is already 26 Dec in WIB.
      expect(lookup.contains(DateTime.utc(2026, 12, 25, 18)), isFalse);
    });

    test('a year with no data stays false', () async {
      final lookup = HolidayDayLookup(FakeHolidayRepository());
      lookup.contains(DateTime.utc(2030, 1, 1));
      await Future<void>.delayed(Duration.zero);
      expect(lookup.contains(DateTime.utc(2030, 1, 1, 1)), isFalse);
    });
  });
}
