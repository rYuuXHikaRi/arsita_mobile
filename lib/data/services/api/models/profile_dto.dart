import '../../../../domain/models/employee_profile.dart';
import '../../../../domain/models/profile_photo.dart';
import 'json_helpers.dart';

/// `GET /v1/me` and the answer of `PATCH /v1/me` (`src/profile.rs` `view`).
///
/// Strict about the fields the app depends on (`id`, `active`, `device`) and
/// forgiving about everything the server may send as `null`.
final class MeResponseDto {
  const MeResponseDto(this.profile);

  factory MeResponseDto.fromJson(Map<String, dynamic> json) {
    final division = JsonHelpers.requireMap(json, 'division');
    final device = JsonHelpers.requireMap(json, 'device');
    final type = _optionalMap(json, 'employee_type');
    final sip = _optionalMap(json, 'sip');
    final options = _optionalMap(json, 'options');
    return MeResponseDto(
      EmployeeProfile(
        id: JsonHelpers.requireInt(json, 'id'),
        name: JsonHelpers.optionalString(json, 'name') ?? '',
        nip: JsonHelpers.optionalString(json, 'nip') ?? '',
        active: JsonHelpers.requireBool(json, 'active'),
        divisionId: JsonHelpers.optionalInt(division, 'id'),
        divisionName: JsonHelpers.optionalString(division, 'name'),
        deviceBound: JsonHelpers.requireBool(device, 'bound'),
        boundDeviceId: JsonHelpers.optionalString(device, 'id'),
        realName: JsonHelpers.optionalString(json, 'real_name'),
        email: JsonHelpers.optionalString(json, 'email'),
        phone: JsonHelpers.optionalString(json, 'phone'),
        birthDate: _optionalDate(json, 'birth_date'),
        gender: JsonHelpers.optionalString(json, 'gender'),
        position: JsonHelpers.optionalString(json, 'position'),
        nik: JsonHelpers.optionalString(json, 'nik'),
        employmentStatus: JsonHelpers.optionalString(json, 'employment_status'),
        employeeTypeId: type == null
            ? null
            : JsonHelpers.optionalInt(type, 'id'),
        employeeTypeName: type == null
            ? null
            : JsonHelpers.optionalString(type, 'name'),
        sipRequired: sip != null && sip['required'] == true,
        sipNumber: sip == null
            ? null
            : JsonHelpers.optionalString(sip, 'number'),
        sipValidUntil: sip == null ? null : _optionalDate(sip, 'valid_until'),
        options: options == null ? ProfileOptions.empty : _options(options),
      ),
    );
  }

  final EmployeeProfile profile;

  static Map<String, dynamic>? _optionalMap(
    Map<String, dynamic> json,
    String key,
  ) {
    if (json[key] == null) return null;
    return JsonHelpers.requireMap(json, key);
  }

  /// `YYYY-MM-DD` as a date-only value. Never goes through a time zone.
  static DateTime? _optionalDate(Map<String, dynamic> json, String key) {
    final raw = JsonHelpers.optionalString(json, key);
    if (raw == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw);
    if (match == null) throw FormatException('Invalid date "$key"');
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static ProfileOptions _options(Map<String, dynamic> json) {
    List<ProfileChoice> choices(String key) {
      if (json[key] == null) return const [];
      return JsonHelpers.requireObjectList(
        json,
        key,
        (item) => ProfileChoice(
          id: JsonHelpers.requireInt(item, 'id'),
          name: JsonHelpers.optionalString(item, 'name') ?? '',
        ),
      );
    }

    return ProfileOptions(
      divisions: choices('divisions'),
      employeeTypes: choices('employee_types'),
      employmentStatuses: json['employment_statuses'] == null
          ? const []
          : JsonHelpers.requireStringList(json, 'employment_statuses'),
    );
  }
}

/// Answer of `GET/POST/DELETE /v1/profile/photo` (`src/photo.rs` `body`).
final class PhotoResponseDto {
  const PhotoResponseDto(this.photo);

  factory PhotoResponseDto.fromJson(Map<String, dynamic> json) {
    return PhotoResponseDto(
      ProfilePhoto(
        hasPhoto: JsonHelpers.requireBool(json, 'has_photo'),
        defaultPhoto: JsonHelpers.requireString(json, 'default_photo'),
        userPhoto: JsonHelpers.optionalString(json, 'user_photo'),
        message: JsonHelpers.optionalString(json, 'message'),
      ),
    );
  }

  final ProfilePhoto photo;
}

/// Answer of `POST /v1/pin/change` (`src/auth.rs` `change_pin`).
final class PinChangeResponseDto {
  const PinChangeResponseDto(this.result);

  factory PinChangeResponseDto.fromJson(Map<String, dynamic> json) {
    return PinChangeResponseDto(
      PinChangeResult(
        message: JsonHelpers.requireString(json, 'message'),
        revokedOtherSessions: JsonHelpers.requireInt(
          json,
          'revoked_other_sessions',
        ),
      ),
    );
  }

  final PinChangeResult result;
}

/// Answer of `GET /v1/config` (no login needed).
final class PinPolicyDto {
  const PinPolicyDto({required this.minLength, required this.maxLength});

  factory PinPolicyDto.fromJson(Map<String, dynamic> json) {
    return PinPolicyDto(
      minLength: JsonHelpers.requireInt(json, 'pin_min_length'),
      maxLength: JsonHelpers.requireInt(json, 'pin_max_length'),
    );
  }

  final int minLength;
  final int maxLength;
}
