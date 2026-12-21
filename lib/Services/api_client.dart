import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'session.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final String? code;

  ApiException(this.statusCode, this.message, [this.code]);

  bool get isNetwork => statusCode == 0;

  @override
  String toString() => message;
}

/// Thin JSON-over-HTTP client. Adds the bearer token, unwraps errors into
/// [ApiException] (with the server's human readable message) and signs the
/// user out when the token is rejected.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  /// Set from main.dart: called when the server says the session is invalid.
  static void Function()? onUnauthorized;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (Session.isLoggedIn) 'Authorization': 'Bearer ${Session.token}',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && '$v'.isNotEmpty) q[k] = '$v';
    });
    final base = Uri.parse('${ApiConfig.baseUrl}$path');
    return q.isEmpty ? base : base.replace(queryParameters: {...base.queryParameters, ...q});
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => http.get(_uri(path, query), headers: _headers));

  Future<Map<String, dynamic>> post(String path, {Object? body}) => _send(() => http.post(
        _uri(path),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body ?? {}),
      ));

  Future<Map<String, dynamic>> put(String path, {Object? body}) => _send(() => http.put(
        _uri(path),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body ?? {}),
      ));

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers));

  /// Uploads one file as multipart/form-data ("file" field). Returns the JSON body.
  Future<Map<String, dynamic>> upload(String path, String filePath, {String field = 'file'}) async {
    try {
      final req = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(_headers)
        ..files.add(await http.MultipartFile.fromPath(field, filePath));
      final streamed = await req.send().timeout(ApiConfig.uploadTimeout);
      final res = await http.Response.fromStream(streamed);
      return _handle(res);
    } on SocketException {
      throw ApiException(0, 'Unable to reach the server. Check your internet connection.');
    } on TimeoutException {
      throw ApiException(0, 'The upload timed out. Please try again.');
    } on http.ClientException {
      throw ApiException(0, 'Unable to reach the server. Check your internet connection.');
    }
  }

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(ApiConfig.timeout);
      return _handle(res);
    } on SocketException {
      throw ApiException(0, 'Unable to reach the server. Check your internet connection.');
    } on TimeoutException {
      throw ApiException(0, 'The server took too long to respond. Please try again.');
    } on http.ClientException {
      throw ApiException(0, 'Unable to reach the server. Check your internet connection.');
    }
  }

  Map<String, dynamic> _handle(http.Response res) {
    Map<String, dynamic> body = {};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map<String, dynamic>) body = decoded;
      } catch (_) {
        // non-JSON body (e.g. proxy error page)
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    final code = body['code'] as String?;
    final message = (body['message'] as String?) ?? 'Something went wrong (${res.statusCode})';
    final tokenRejected = res.statusCode == 401 || code == 'ACCOUNT_BLOCKED';
    if (tokenRejected && Session.isLoggedIn) {
      Session.clear().then((_) => onUnauthorized?.call());
    }
    throw ApiException(res.statusCode, message, code);
  }
}
