/// The profile photo state from `GET/POST/DELETE /v1/profile/photo`.
///
/// The picture itself is fetched separately from `/v1/profile/photo/file`
/// (it needs the session headers), only when [hasPhoto] is true.
final class ProfilePhoto {
  const ProfilePhoto({
    required this.hasPhoto,
    required this.defaultPhoto,
    this.userPhoto,
    this.message,
  });

  final bool hasPhoto;

  /// `icon_cewe.png` or `icon_cowo.png`: the web's default icons. The app shows
  /// its own asset for them.
  final String defaultPhoto;

  /// Stored file name; not needed by the app.
  final String? userPhoto;

  /// Server text after an upload or delete (for example "Foto profil
  /// berhasil diperbarui."). `null` after a plain read.
  final String? message;
}

/// What `POST /v1/pin/change` answers on success.
final class PinChangeResult {
  const PinChangeResult({
    required this.message,
    required this.revokedOtherSessions,
  });

  /// "PIN berhasil diperbarui".
  final String message;

  /// How many other Android sessions the server signed out. This session
  /// stays valid.
  final int revokedOtherSessions;
}
