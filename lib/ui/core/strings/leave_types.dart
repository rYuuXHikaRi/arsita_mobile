/// Leave type names as the API sends them (`GET /v1/leave/types`) and the
/// short code the web draws on calendar cells. Data, not screen text.
///
/// The seven names are in `.agents/docs/api-contract.md`. "Ijin" is an old
/// spelling the web also accepts.
abstract final class LeaveTypes {
  static const String tahunan = 'Tahunan';
  static const String melahirkan = 'Melahirkan';
  static const String sakit = 'Sakit';
  static const String izin = 'Izin';
  static const String izinOldSpelling = 'Ijin';
  static const String haji = 'Haji';
  static const String umroh = 'Umroh';
  static const String dinasLuar = 'Dinas Luar';

  /// Codes from web scan.html:11568-11582 `kodeCuti`.
  /// web scan.html:11572-11579 "return"
  static const String codeTahunan = 'CT';
  static const String codeMelahirkan = 'CM';
  static const String codeSakit = 'CS';
  static const String codeIzin = 'CI';
  static const String codeHaji = 'CH';
  static const String codeUmroh = 'CU';
  static const String codeDinasLuar = 'DL';

  /// Code for any other type.
  /// web scan.html:11580 "default"
  static const String codeOther = 'CK';
}
