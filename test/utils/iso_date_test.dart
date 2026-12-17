import 'package:arsita_mobile/utils/iso_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IsoDate', () {
    test('of pads month and day', () {
      expect(IsoDate.of(DateTime(2026, 12, 5)), '2026-12-05');
      expect(IsoDate.of(DateTime(2026, 1, 31)), '2026-01-31');
    });

    test('month pads the month and the year', () {
      expect(IsoDate.month(2026, 3), '2026-03');
      expect(IsoDate.month(987, 11), '0987-11');
    });

    test('ignores the time of day', () {
      expect(IsoDate.of(DateTime(2026, 12, 5, 23, 59)), '2026-12-05');
    });
  });
}
