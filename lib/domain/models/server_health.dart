/// What `GET /health` says about the server before anyone signs in.
///
/// [writesEnabled] is false when the server runs read-only. Then every write,
/// login included, answers `503 READ_ONLY`.
final class ServerHealth {
  const ServerHealth({required this.writesEnabled});

  final bool writesEnabled;
}
