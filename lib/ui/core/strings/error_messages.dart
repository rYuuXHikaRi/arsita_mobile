import '../../../data/services/api/api_exception.dart';

/// The one place that turns an API error code into Indonesian text.
///
/// View models call [ErrorMessages.forCode] and never write their own error
/// copy. The server's `message` is not shown, so wording stays consistent.
///
/// **Source of the wording.** `.agents/docs/api-contract.md` (error table)
/// gives the meaning and the app behaviour of each code in English. The web
/// has no per-code copy, because it shows the server message. The Indonesian
/// sentences below follow the contract's behaviour column. Where the web or the
/// app already had the sentence, it is reused unchanged and marked so. The
/// wording needs a human read (see the F0 report).
abstract final class ErrorMessages {
  /// Sentence for an unknown code and for "app bug" codes.
  static const String generic = 'Terjadi kesalahan. Silakan coba lagi.';

  static const String _unavailable =
      'Layanan sedang tidak tersedia. Silakan coba lagi.';

  /// Message for every code the app can meet. Templates with `{n}` need the
  /// number of seconds from `retry_after_seconds`; see [forCode].
  static const Map<String, String> byCode = {
    // Transport codes. Existing app copy (api_exception.dart), kept.
    ApiErrorCode.offline:
        'Tidak dapat terhubung ke server. Periksa koneksi internet atau jaringan RS Anda.',
    ApiErrorCode.timeout:
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
    ApiErrorCode.unreadableResponse: 'Respons dari server tidak dapat dibaca.',
    ApiErrorCode.missingConfiguration: generic,
    // The payslip answer was not a PDF, was too big, or was cut short. The only
    // caller of the document request is the payslip (plan 06b).
    ApiErrorCode.notADocument: 'Slip gaji tidak ditemukan',

    // contract: "Show message, fix the input"
    ApiErrorCode.invalidInput:
        'Data yang dimasukkan belum benar. Periksa lalu coba lagi.',
    // contract: "App bug: generic message"
    ApiErrorCode.invalidRequest: generic,
    // contract: "Clear session, go to login"
    ApiErrorCode.sessionExpired:
        'Sesi Anda telah berakhir. Silakan masuk kembali.',
    // contract: "Show on login or payslip; suggest contacting SDM"
    ApiErrorCode.invalidPin: 'PIN salah. Jika masalah berlanjut, hubungi SDM.',
    // contract: "Explain that the account is bound to another phone".
    // Sentence reused from login_viewmodel.dart.
    ApiErrorCode.deviceMismatch:
        'Akun ini terikat pada perangkat lain. Silakan hubungi Admin.',
    // contract: "QR is not an ARSITA code, allow rescan"
    ApiErrorCode.invalidQr: 'QR ini bukan kode ARSITA. Silakan scan ulang.',
    // contract: "Ask to move closer"
    ApiErrorCode.outsideRadius:
        'Anda berada di luar area presensi. Dekati lokasi lalu coba lagi.',
    // contract: "Show message"
    ApiErrorCode.locationInactive: 'Lokasi presensi ini sedang tidak aktif.',
    // contract: "Show message, contact SDM"
    ApiErrorCode.gpsBlocked:
        'Lokasi Anda tidak dapat diterima. Silakan hubungi Tim EDP.',
    // contract: "Refresh the list"
    ApiErrorCode.leaveNotPending:
        'Pengajuan ini sudah diproses dan tidak bisa dibatalkan. Muat ulang daftar.',
    // contract: "App bug: generic message"
    ApiErrorCode.notFound: generic,
    ApiErrorCode.methodNotAllowed: generic,
    ApiErrorCode.unsupportedMediaType: generic,
    // contract: "Reopen the camera for the next QR"
    ApiErrorCode.qrUsed:
        'QR ini sudah digunakan. Tunggu QR berikutnya lalu scan lagi.',
    ApiErrorCode.qrInactive:
        'QR ini sudah tidak aktif. Tunggu QR berikutnya lalu scan lagi.',
    // contract: "Countdown from retry_after_seconds".
    // web js/scan.js:793 "Tunggu ${remaining} detik sebelum bisa absen lagi."
    ApiErrorCode.scanCooldown: 'Tunggu {n} detik sebelum bisa absen lagi.',
    ApiErrorCode.minWork:
        'Belum waktunya absen pulang. Coba lagi dalam {n} detik.',
    // contract: "Show message, keep the form"
    ApiErrorCode.leaveOverlap:
        'Tanggal yang dipilih bertabrakan dengan pengajuan lain.',
    // contract: "Disable the keypad for retry_after_seconds"
    ApiErrorCode.pinLimit:
        'Terlalu banyak percobaan. Coba lagi dalam {n} detik.',
    // contract: "Slip gaji belum tersedia" (exact)
    ApiErrorCode.payrollPending: 'Slip gaji belum tersedia',
    // contract: "Show message, allow retry"
    ApiErrorCode.unavailable: _unavailable,
    // contract: READ_ONLY means the server has writes off, so a save is
    // refused (approved by the human 2026-12-17; was the generic _unavailable sentence).
    ApiErrorCode.readOnly:
        'Server sedang tidak menerima perubahan. Silakan coba lagi nanti.',
    ApiErrorCode.txDeadlock: _unavailable,
    ApiErrorCode.leaveSchemaPending: _unavailable,

    // ---- Added 2026-12-17 for T4 (profile, photo, PIN, payslip, SIMRS).
    // APPROVED by the human 2026-12-17 (server-side problems say "Tim EDP", employee-data problems say "SDM"); the
    // web shows the server's message and has no per-code copy. Sentences that
    // come from the web carry a cite.
    // contract: "Show the message at that field". The server's own message
    // says which rule failed; view models may show it instead of this text.
    ApiErrorCode.validationError:
        'Data belum sesuai. Periksa isian lalu coba lagi.',
    // contract: "App bug: the app never sends those"
    ApiErrorCode.fieldNotEditable: generic,
    // contract: "Account is not active. Show message"
    ApiErrorCode.notEligible: 'Akun Anda tidak aktif. Silakan hubungi SDM.',
    // contract: "Show message" (the server table is missing on develop)
    ApiErrorCode.profileSchemaPending:
        'Data ini belum dapat disimpan di server. Silakan hubungi Tim EDP.',
    // contract: "Ask for another PIN"
    ApiErrorCode.pinUnavailable:
        'PIN baru tidak dapat dipakai. Pilih PIN lain.',
    // contract: "Stay on the form, do not sign out"
    ApiErrorCode.oldPinMismatch:
        'PIN lama yang Anda masukkan salah. Periksa lalu coba lagi.',
    ApiErrorCode.pinSchemaPending:
        'Penggantian PIN belum tersedia di server. Silakan hubungi Tim EDP.',
    // contract: "Pick another photo"
    ApiErrorCode.photoRequired: 'Pilih foto terlebih dahulu.',
    // web js/account.js:630 "Foto tidak dapat dikompres di bawah 200 KB. Coba foto lain."
    ApiErrorCode.photoTooLarge:
        'Foto tidak dapat dikompres di bawah 200 KB. Coba foto lain.',
    // web js/account.js:563 "Foto tidak dapat dibaca. Pilih gambar lain."
    ApiErrorCode.photoInvalid: 'Foto tidak dapat dibaca. Pilih gambar lain.',
    // contract: "show the default avatar"; the text is only for a log or a toast
    ApiErrorCode.photoNotFound: 'Foto profil belum ada.',
    // contract: "The NIP is empty. Contact SDM"
    ApiErrorCode.nipMissing: 'NIP Anda belum terisi. Silakan hubungi SDM.',
    // contract: "waiting for admin verification"
    ApiErrorCode.slipNotVerified:
        'Slip gaji Anda belum diverifikasi. Silakan hubungi SDM.',
    // contract: "this employee type has no payslip"
    ApiErrorCode.slipTypeUnsupported:
        'Slip gaji tidak tersedia untuk jenis kepegawaian Anda.',
    // contract: "Payslip is not set up on the server yet". Same sentence as
    // PAYROLL_PENDING (contract: "Slip gaji belum tersedia").
    ApiErrorCode.slipSchemaPending: 'Slip gaji belum tersedia',
    ApiErrorCode.slipUnavailable: 'Slip gaji belum tersedia',
    // contract: "no slip for that period" (the payslip screen opens the preview's
    // "not found" state for this code, with the same sentence).
    ApiErrorCode.slipNotFound: 'Slip gaji tidak ditemukan',
    // contract: "the web refused the signed link (keys differ). Contact IT".
    // Server-side problem, so "Tim EDP".
    ApiErrorCode.slipUpstreamRefused:
        'Slip gaji belum dapat diambil. Silakan hubungi Tim EDP.',
    // contract: "web unreachable, too slow or not a PDF. Retry allowed"
    ApiErrorCode.slipUpstreamFailed:
        'Slip gaji belum dapat diambil. Silakan coba lagi.',
    // contract: "Needs the SIMRS database, not available"
    ApiErrorCode.simrsUnavailable:
        'Fitur ini belum tersedia di server. Silakan hubungi Tim EDP.',
    // contract: "Manual attendance is off"
    ApiErrorCode.manualDisabled:
        'Presensi manual tidak tersedia. Silakan hubungi Admin SDM.',
  };

  /// `DEVICE_MISMATCH` sentences by the server's `reason` token. Never says whose
  /// account holds the phone. An unknown or missing reason uses [byCode].
  static const String boundOtherDevice = 'bound_other_device';
  static const String deviceUsedByOther = 'device_used_by_other';
  static const String invalidDeviceId = 'invalid_device_id';
  static const String sessionDeviceChanged = 'session_device_changed';

  static const Map<String, String> deviceMismatchByReason = {
    boundOtherDevice:
        'Akun ini sudah terikat ke perangkat lain. Hubungi Admin untuk melepas perangkat.',
    deviceUsedByOther:
        'Perangkat ini sudah terikat ke akun pegawai lain. Hubungi Admin untuk melepas perangkat ini.',
    invalidDeviceId:
        'ID perangkat tidak dapat dipakai. Pasang ulang aplikasi, atau hubungi Admin bila masih terjadi.',
    sessionDeviceChanged:
        'Perangkat tidak sesuai dengan sesi Anda. Silakan masuk kembali.',
  };

  /// Text shown when the countdown is unknown but the message needs one.
  static const String _unknownWait = 'beberapa saat';

  /// Indonesian text for [code].
  ///
  /// [retryAfterSeconds] fills `{n}` for `SCAN_COOLDOWN`, `MIN_WORK` and
  /// `PIN_LIMIT`. Without it those messages say "beberapa saat" instead.
  /// An unknown code returns [generic].
  static String forCode(String code, {int? retryAfterSeconds}) {
    final template = byCode[code] ?? generic;
    if (!template.contains('{n}')) return template;
    if (retryAfterSeconds == null || retryAfterSeconds < 0) {
      return template
          .replaceAll('{n} detik', _unknownWait)
          .replaceAll('{n}', _unknownWait);
    }
    return template.replaceAll('{n}', '$retryAfterSeconds');
  }

  /// Convenience for an [ApiException].
  ///
  /// A `DEVICE_MISMATCH` with a known `reason` gets its own sentence; any other
  /// error, or an unknown or missing reason, uses [forCode].
  static String forException(ApiException error) {
    if (error.code == ApiErrorCode.deviceMismatch) {
      final byReason = deviceMismatchByReason[error.reason];
      if (byReason != null) return byReason;
    }
    return forCode(error.code, retryAfterSeconds: error.retryAfterSeconds);
  }
}
