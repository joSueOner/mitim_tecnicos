import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/server_config.dart';

/// Cliente HTTP mínimo con Authorization JWT.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String path) {
    final base = apiBaseUrl.endsWith('/') ? apiBaseUrl : '$apiBaseUrl/';
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('$base$clean');
  }

  Map<String, String> _headers({String? token, bool jsonBody = true}) {
    return {
      if (jsonBody) 'content-type': 'application/json',
      'accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': token,
    };
  }

  Future<http.Response> post(
    String path, {
    Object? body,
    String? token,
  }) {
    return _client.post(
      _uri(path),
      headers: _headers(token: token),
      body: body == null
          ? null
          : body is String
              ? body
              : jsonEncode(body),
    );
  }

  /// POST form-urlencoded (como `negocio/change-status` en V2).
  Future<http.Response> postForm(
    String path, {
    required Map<String, String> body,
    String? token,
  }) {
    return _client.post(
      _uri(path),
      headers: {
        'accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': token,
      },
      body: body,
    );
  }

  Future<http.Response> put(
    String path, {
    Object? body,
    String? token,
  }) {
    return _client.put(
      _uri(path),
      headers: _headers(token: token),
      body: body == null
          ? null
          : body is String
              ? body
              : jsonEncode(body),
    );
  }

  Future<http.Response> patch(
    String path, {
    Object? body,
    String? token,
  }) {
    return _client.patch(
      _uri(path),
      headers: _headers(token: token),
      body: body == null
          ? null
          : body is String
              ? body
              : jsonEncode(body),
    );
  }

  Future<http.Response> get(String path, {String? token}) {
    return _client.get(
      _uri(path),
      headers: _headers(token: token, jsonBody: false),
    );
  }

  void close() => _client.close();
}
