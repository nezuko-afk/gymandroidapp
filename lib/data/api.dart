import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int status; // 0 = network / offline
  final String message;
  final Object? body;
  const ApiException(this.status, this.message, [this.body]);

  bool get isOffline => status == 0;
  bool get isUnauthorized => status == 401;
  bool get isNotFound => status == 404;

  @override
  String toString() => 'ApiException($status): $message';
}

/// Thin JSON client for the bulkup_api Advanced I/O function.
/// Each request carries the signed-in user's Catalyst OAuth token.
class Api {
  Api({required this.baseUrl, required this.token, http.Client? client}) : _http = client ?? http.Client();

  final String baseUrl;
  final Future<String?> Function() token;
  final http.Client _http;
  static const _timeout = Duration(seconds: 20);

  Future<dynamic> get(String path, [Map<String, String>? query]) => _send('GET', path, query: query);
  Future<dynamic> post(String path, Object body) => _send('POST', path, body: body);
  Future<dynamic> patch(String path, Object body) => _send('PATCH', path, body: body);
  Future<dynamic> put(String path, Object body) => _send('PUT', path, body: body);

  Future<dynamic> _send(String method, String path, {Map<String, String>? query, Object? body}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final req = http.Request(method, uri)..headers['Accept'] = 'application/json';
    final t = await token();
    if (t != null) req.headers['Authorization'] = 'Zoho-oauthtoken $t';
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }

    final http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(req).timeout(_timeout));
    } on SocketException catch (e) {
      throw ApiException(0, 'You appear to be offline (${e.message})');
    } on TimeoutException {
      throw const ApiException(0, 'The server took too long to respond');
    } on http.ClientException catch (e) {
      throw ApiException(0, e.message);
    }

    final decoded = res.body.isEmpty ? null : _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
    final msg = decoded is Map && decoded['error'] is String ? decoded['error'] as String : 'HTTP ${res.statusCode}';
    throw ApiException(res.statusCode, msg, decoded);
  }

  static Object? _tryDecode(String s) {
    try {
      return jsonDecode(s);
    } on FormatException {
      return s;
    }
  }
}
