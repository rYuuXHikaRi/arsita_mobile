/// How long a new PIN may be, from `GET /v1/config`.
///
/// The server follows the web's setting, so the numbers can change without an
/// app update. When the server does not answer (an older server answers `404`),
/// or answers something that makes no sense, the app uses [fallback].
final class PinPolicy {
  const PinPolicy({required this.minLength, required this.maxLength});

  /// 6 to 6, the web's default.
  static const PinPolicy fallback = PinPolicy(minLength: 6, maxLength: 6);

  /// The server never allows more than 20 digits.
  static const int _ceiling = 20;

  /// [PinPolicy] for the numbers the server sent, or [fallback] when they do
  /// not satisfy `6 <= min <= max <= 20`.
  factory PinPolicy.fromServer({required int min, required int max}) {
    final sensible = min >= 6 && min <= max && max <= _ceiling;
    return sensible ? PinPolicy(minLength: min, maxLength: max) : fallback;
  }

  final int minLength;
  final int maxLength;

  /// True when the PIN has exactly one allowed length.
  bool get isFixedLength => minLength == maxLength;

  @override
  bool operator ==(Object other) =>
      other is PinPolicy &&
      other.minLength == minLength &&
      other.maxLength == maxLength;

  @override
  int get hashCode => Object.hash(minLength, maxLength);
}
