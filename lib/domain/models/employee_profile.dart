/// One choice of a profile dropdown (`options.divisions`, `options.employee_types`).
final class ProfileChoice {
  const ProfileChoice({required this.id, required this.name});

  final int id;
  final String name;
}

/// The dropdown lists that come with `GET /v1/me` (`options`).
///
/// [employeeTypes] is empty while the server table `tipe_pegawai` is missing
/// (the develop server today), so a form must cope with an empty list.
final class ProfileOptions {
  const ProfileOptions({
    this.divisions = const [],
    this.employeeTypes = const [],
    this.employmentStatuses = const [],
  });

  static const ProfileOptions empty = ProfileOptions();

  final List<ProfileChoice> divisions;
  final List<ProfileChoice> employeeTypes;
  final List<String> employmentStatuses;
}

/// Immutable employee profile domain model returned by `/v1/me`.
///
/// The server sends every text field as `null` when it is empty, so all of
/// them except [id] and [active] can be missing. [name] and [nip] are `''`
/// then, to keep the places that only show them simple.
final class EmployeeProfile {
  const EmployeeProfile({
    required this.id,
    required this.name,
    required this.nip,
    required this.active,
    required this.divisionId,
    required this.divisionName,
    required this.deviceBound,
    this.boundDeviceId,
    this.realName,
    this.email,
    this.phone,
    this.birthDate,
    this.gender,
    this.position,
    this.nik,
    this.employmentStatus,
    this.employeeTypeId,
    this.employeeTypeName,
    this.sipRequired = false,
    this.sipNumber,
    this.sipValidUntil,
    this.options = ProfileOptions.empty,
  });

  final int id;
  final String name;
  final String nip;
  final bool active;
  final int? divisionId;
  final String? divisionName;
  final bool deviceBound;
  final String? boundDeviceId;

  /// "Nama tanpa Gelar".
  final String? realName;
  final String? email;
  final String? phone;

  /// Date only (no time zone): read `year`, `month` and `day` and nothing else.
  final DateTime? birthDate;

  /// `L`, `P` or `null`.
  final String? gender;
  final String? position;
  final String? nik;
  final String? employmentStatus;
  final int? employeeTypeId;
  final String? employeeTypeName;

  /// Whether this employee type has a SIP section (`sip.required`).
  final bool sipRequired;
  final String? sipNumber;
  final DateTime? sipValidUntil;
  final ProfileOptions options;
}
