import 'package:arsita_mobile/domain/models/pin_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PinPolicy.fromServer', () {
    test('keeps sensible numbers', () {
      final policy = PinPolicy.fromServer(min: 6, max: 8);
      expect(policy.minLength, 6);
      expect(policy.maxLength, 8);
      expect(policy.isFixedLength, isFalse);
    });

    test('6 to 6 is a fixed length', () {
      expect(PinPolicy.fromServer(min: 6, max: 6).isFixedLength, isTrue);
    });

    for (final bad in [
      (min: 5, max: 6),
      (min: 8, max: 6),
      (min: 6, max: 21),
      (min: 0, max: 0),
      (min: -1, max: 6),
    ]) {
      test('falls back to 6 to 6 for ${bad.min} to ${bad.max}', () {
        expect(
          PinPolicy.fromServer(min: bad.min, max: bad.max),
          PinPolicy.fallback,
        );
      });
    }
  });
}
