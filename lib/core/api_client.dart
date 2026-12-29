import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'session_store.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic data;

  ApiException(this.statusCode, this.message, [this.data]);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  /// Live server URL
  static const String baseUrl =
      'http://ycm6pmbfsc7pwr1msq8gpzwr.187.124.97.12.sslip.io';
  static const String apiBaseUrl = '$baseUrl/api/v1';

  final http.Client _http = http.Client();
  Completer<bool>? _refreshCompleter;

  static String? resolveUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final p = path.trim();
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    return '$baseUrl${p.startsWith('/') ? '' : '/'}$p';
  }

  Uri _buildUri(String path, [Map<String, dynamic>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final full = '$apiBaseUrl$cleanPath';
    final uri = Uri.parse(full);
    if (query == null || query.isEmpty) return uri;
    final qp = <String, String>{};
    query.forEach((key, value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        qp[key] = value.toString();
      }
    });
    return uri.replace(queryParameters: qp.isEmpty ? null : qp);
  }

  Map<String, String> _headers({
    bool includeAuth = true,
    Map<String, String>? extra,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (includeAuth) {
      final token = SessionStore.instance.accessToken;
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Future<bool> _refreshTokens() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      final rt = SessionStore.instance.refreshToken;
      if (rt == null || rt.isEmpty) {
        completer.complete(false);
        return false;
      }

      final res = await _http
          .post(
            _buildUri('/app/auth/refresh'),
            headers: _headers(includeAuth: false),
            body: jsonEncode({'refreshToken': rt}),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final decoded = _tryDecode(res.body);
        final data = decoded is Map ? (decoded['data'] ?? decoded) : null;
        if (data is Map &&
            data['accessToken'] != null &&
            data['refreshToken'] != null) {
          await SessionStore.instance.updateTokens(
            accessToken: data['accessToken'].toString(),
            refreshToken: data['refreshToken'].toString(),
          );
          completer.complete(true);
          return true;
        }
      }
      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  dynamic _tryDecode(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    Map<String, String>? headers,
    bool auth = true,
    bool allowRetry = true,
  }) async {
    // Proactively refresh if the stored token is already expired before sending.
    if (auth &&
        allowRetry &&
        SessionStore.instance.accessToken != null &&
        SessionStore.instance.isTokenExpired()) {
      final ok = await _refreshTokens();
      if (!ok) {
        await SessionStore.instance.expireSession();
        throw ApiException(401, 'Session expired. Please login again.');
      }
    }

    final uri = _buildUri(path, query);
    final reqHeaders = _headers(includeAuth: auth, extra: headers);
    final encodedBody = body == null
        ? null
        : (body is String ? body : jsonEncode(body));

    http.Response res;
    try {
      switch (method.toUpperCase()) {
        case 'GET':
          res = await _http
              .get(uri, headers: reqHeaders)
              .timeout(const Duration(seconds: 25));
        case 'POST':
          res = await _http
              .post(uri, headers: reqHeaders, body: encodedBody)
              .timeout(const Duration(seconds: 25));
        case 'PUT':
          res = await _http
              .put(uri, headers: reqHeaders, body: encodedBody)
              .timeout(const Duration(seconds: 25));
        case 'PATCH':
          res = await _http
              .patch(uri, headers: reqHeaders, body: encodedBody)
              .timeout(const Duration(seconds: 25));
        case 'DELETE':
          res = await _http
              .delete(uri, headers: reqHeaders, body: encodedBody)
              .timeout(const Duration(seconds: 25));
        default:
          throw ApiException(500, 'Unsupported HTTP method: $method');
      }
    } on SocketException {
      throw ApiException(0, 'No internet connection. Please check network.');
    } on TimeoutException {
      throw ApiException(408, 'Request timed out. Please try again.');
    }

    if (res.statusCode == 401 && auth && allowRetry) {
      final hadToken = SessionStore.instance.accessToken != null;
      if (hadToken) {
        final refreshed = await _refreshTokens();
        if (refreshed) {
          return request(
            method,
            path,
            query: query,
            body: body,
            headers: headers,
            auth: auth,
            allowRetry: false,
          );
        }
        await SessionStore.instance.expireSession();
        throw ApiException(401, 'Session expired. Please login again.');
      }
    }

    final decoded = _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
        return decoded['data'];
      }
      return decoded;
    }

    String errMsg = 'Request failed (${res.statusCode})';
    if (decoded is Map) {
      if (decoded['error'] is String &&
          decoded['error'].toString().trim().isNotEmpty) {
        errMsg = decoded['error'].toString();
      } else if (decoded['error'] is Map &&
          decoded['error']['message'] != null) {
        errMsg = decoded['error']['message'].toString();
      } else if (decoded['message'] != null) {
        errMsg = decoded['message'].toString();
      }
    }
    throw ApiException(res.statusCode, errMsg, decoded);
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) => request('GET', path, query: query, auth: auth);

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
  }) => request(
    'POST',
    path,
    query: query,
    body: body,
    headers: headers,
    auth: auth,
  );

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) => request('PUT', path, query: query, body: body, auth: auth);

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) => request('PATCH', path, query: query, body: body, auth: auth);

  Future<dynamic> delete(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) => request('DELETE', path, query: query, body: body, auth: auth);

  Future<dynamic> uploadFile(
    String path,
    String filePath, {
    String fieldName = 'file',
    Map<String, dynamic>? query,
  }) async {
    final uri = _buildUri(path, query);
    final req = http.MultipartRequest('POST', uri);
    final token = SessionStore.instance.accessToken;
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode == 401) {
      final ok = await _refreshTokens();
      if (!ok) {
        await SessionStore.instance.expireSession();
        throw ApiException(401, 'Session expired. Please login again.');
      }
      return uploadFile(path, filePath, fieldName: fieldName, query: query);
    }
    final decoded = _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded is Map && decoded.containsKey('data')
          ? decoded['data']
          : decoded;
    }
    final msg = decoded is Map
        ? (decoded['error']?['message'] ??
              decoded['message'] ??
              'Upload failed')
        : 'Upload failed';
    throw ApiException(res.statusCode, msg.toString(), decoded);
  }
}
