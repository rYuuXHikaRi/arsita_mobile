import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';
import 'api_exception.dart';

typedef TokenProvider = FutureOr<String?> Function();
typedef DeviceIdProvider = FutureOr<String?> Function();
typedef SessionLostCallback = void Function(ApiException error);

/// HTTP transport over the ARSITA REST API.
///
/// Stateless aside from syncing [ServerClock] from HTTP `Date` headers.
/// Never retries automatically and never logs tokens, PINs, or bodies.
class ApiClient {
  ApiClient({
    required Uri baseUri,
    http.Client? client,
    TokenProvider? tokenProvider,
    DeviceIdProvider? deviceIdProvider,
    SessionLostCallback? onSessionLost,
    ServerClock? serverClock,
    this.timeout = const Duration(seconds: 10),
    this.userAgent = 'ARSITA-Mobile/0.1.0',
  }) : _baseUri = baseUri,
       _client = client ?? http.Client(),
       _ownsClient = client == null,
       _tokenProvider = tokenProvider,
       _deviceIdProvider = deviceIdProvider,
       _onSessionLost = onSessionLost,
       _serverClock = serverClock;

  final Uri _baseUri;
  final http.Client _client;
  final bool _ownsClient;
  final TokenProvider? _tokenProvider;
  final DeviceIdProvider? _deviceIdProvider;
  final SessionLostCallback? _onSessionLost;
  final ServerClock? _serverClock;
  final Duration timeout;
  final String userAgent;

  Future<Result<T>> get<T>(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = true,
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      authenticated: authenticated,
      fromJson: fromJson,
    );
  }

  Future<Result<T>> post<T>(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
      fromJson: fromJson,
    );
  }

  /// `PATCH` with a JSON body (profile save).
  Future<Result<T>> patch<T>(
    String path, {
    required Map<String, dynamic> body,
    bool authenticated = true,
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    return _send(
      method: 'PATCH',
      path: path,
      body: body,
      authenticated: authenticated,
      fromJson: fromJson,
    );
  }

  /// `POST multipart/form-data` with one file part (profile photo).
  ///
  /// The file is held in memory, so keep it small (the server allows 200 KB).
  /// No part content type is sent: the server checks the JPEG markers, not the
  /// header (README §Foto profil), and `http_parser` is not a direct dependency.
  Future<Result<T>> postFile<T>(
    String path, {
    required String field,
    required Uint8List bytes,
    required String filename,
    bool authenticated = true,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    final request = http.MultipartRequest('POST', _buildUri(path, null))
      ..headers.addAll(await _headers(authenticated))
      ..files.add(
        http.MultipartFile.fromBytes(field, bytes, filename: filename),
      );
    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on Exception catch (error) {
      return Result.error(_transportError(error));
    }
    return _decode(response, authenticated: authenticated, fromJson: fromJson);
  }

  /// `GET` that returns the raw body (the profile photo is a JPEG, not JSON).
  /// An error answer is still JSON and becomes an [ApiException].
  Future<Result<Uint8List>> getBytes(
    String path, {
    bool authenticated = true,
  }) async {
    final headers = await _headers(authenticated);
    headers['Accept'] = 'image/jpeg, application/json';
    final http.Response response;
    try {
      response = await _client
          .get(_buildUri(path, null), headers: headers)
          .timeout(timeout);
    } on Exception catch (error) {
      return Result.error(_transportError(error));
    }
    _serverClock?.syncFromHttpDateHeader(response.headers['date']);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Result.ok(response.bodyBytes);
    }
    return _decode<Uint8List>(
      response,
      authenticated: authenticated,
      fromJson: (_) => Uint8List(0),
    );
  }

  Future<Result<T>> delete<T>(
    String path, {
    bool authenticated = true,
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      authenticated: authenticated,
      fromJson: fromJson,
    );
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final basePath = _baseUri.path == '/' ? '' : _baseUri.path;
    return _baseUri.replace(
      path: '$basePath$normalizedPath',
      queryParameters: (queryParameters == null || queryParameters.isEmpty)
          ? null
          : queryParameters,
    );
  }

  Future<Map<String, String>> _headers(bool authenticated) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'User-Agent': userAgent,
    };
    if (authenticated) {
      final token = await _tokenProvider?.call();
      final deviceId = await _deviceIdProvider?.call();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
      if (deviceId != null && deviceId.isNotEmpty) {
        headers['X-Device-Id'] = deviceId;
      }
    }
    return headers;
  }

  ApiException _transportError(Object error) {
    return error is TimeoutException
        ? const ApiException.timeout()
        : const ApiException.offline();
  }

  Future<Result<T>> _send<T>({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
    required bool authenticated,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = await _headers(authenticated);

    String? encodedBody;
    if (body != null || method == 'POST' || method == 'PATCH') {
      headers['Content-Type'] = 'application/json';
      if (body != null) {
        encodedBody = jsonEncode(body);
      }
    }

    final http.Response response;
    try {
      response = await switch (method) {
        'GET' => _client.get(uri, headers: headers).timeout(timeout),
        'POST' =>
          _client
              .post(uri, headers: headers, body: encodedBody)
              .timeout(timeout),
        'PATCH' =>
          _client
              .patch(uri, headers: headers, body: encodedBody)
              .timeout(timeout),
        'DELETE' => _client.delete(uri, headers: headers).timeout(timeout),
        _ => throw ArgumentError.value(method, 'method'),
      };
    } on Exception catch (error) {
      return Result.error(_transportError(error));
    }

    return _decode(response, authenticated: authenticated, fromJson: fromJson);
  }

  Result<T> _decode<T>(
    http.Response response, {
    required bool authenticated,
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    _serverClock?.syncFromHttpDateHeader(response.headers['date']);

    final Object? decoded;
    try {
      final bodyText = utf8.decode(response.bodyBytes);
      decoded = jsonDecode(bodyText);
    } on FormatException {
      return Result.error(
        ApiException.unreadableResponse(httpStatus: response.statusCode),
      );
    }

    if (decoded is! Map) {
      return Result.error(
        ApiException.unreadableResponse(httpStatus: response.statusCode),
      );
    }
    final jsonMap = Map<String, dynamic>.from(decoded);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return Result.ok(fromJson(jsonMap));
      } on FormatException {
        return Result.error(
          ApiException.unreadableResponse(httpStatus: response.statusCode),
        );
      } on TypeError {
        return Result.error(
          ApiException.unreadableResponse(httpStatus: response.statusCode),
        );
      }
    }

    final code = jsonMap['code'];
    final message = jsonMap['message'];
    final retryAfter = jsonMap['retry_after_seconds'];
    if (code is! String || code.isEmpty || message is! String) {
      return Result.error(
        ApiException.unreadableResponse(httpStatus: response.statusCode),
      );
    }

    final exception = ApiException(
      code: code,
      message: message,
      retryAfterSeconds: retryAfter is int ? retryAfter : null,
      httpStatus: response.statusCode,
      field: jsonMap['field'] is String ? jsonMap['field'] as String : null,
      reason: jsonMap['reason'] is String ? jsonMap['reason'] as String : null,
    );

    if (authenticated && exception.isSessionLost) {
      _onSessionLost?.call(exception);
    }

    return Result.error(exception);
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
