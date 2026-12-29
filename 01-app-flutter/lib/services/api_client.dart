import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config.dart';
import 'api_exception.dart';

typedef TokenProvider = String? Function();

class ApiClient {
  final http.Client _http;
  final TokenProvider _tokenProvider;
  final String baseUrl;

  void Function()? onUnauthorized;

  ApiClient({
    http.Client? httpClient,
    required TokenProvider tokenProvider,
    String? baseUrl,
  })  : _http = httpClient ?? http.Client(),
        // ignore: prefer_initializing_formals
        _tokenProvider = tokenProvider,
        baseUrl = baseUrl ?? Config.apiBaseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    final token = _tokenProvider();
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  Future<dynamic> get(String path) =>
      _send(() => _http.get(_uri(path), headers: _headers(json: false)));

  Future<dynamic> postJson(String path, Map<String, dynamic> body) =>
      _send(() => _http.post(_uri(path), headers: _headers(), body: jsonEncode(body)));

  Future<dynamic> putJson(String path, Map<String, dynamic> body) =>
      _send(() => _http.put(_uri(path), headers: _headers(), body: jsonEncode(body)));

  Future<dynamic> patchJson(String path, Map<String, dynamic> body) =>
      _send(() => _http.patch(_uri(path), headers: _headers(), body: jsonEncode(body)));

  Future<void> delete(String path) async {
    await _send(() => _http.delete(_uri(path), headers: _headers(json: false)));
  }

  Future<dynamic> multipart(
    String method,
    String path, {
    required Map<String, String> fields,
    List<int>? fileBytes,
    String fileField = 'photo',
    String? filename,
    MediaType? contentType,
  }) {
    return _send(() async {
      final request = http.MultipartRequest(method, _uri(path));
      final token = _tokenProvider();
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      request.fields.addAll(fields);
      if (fileBytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: filename ?? 'photo.jpg',
          contentType: contentType,
        ));
      }
      final streamed = await _http.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  Future<dynamic> _send(Future<http.Response> Function() run) async {
    http.Response res;
    try {
      res = await run();
    } on SocketException {
      throw ApiException(0, 'No se pudo conectar con el servidor');
    } on http.ClientException {
      throw ApiException(0, 'No se pudo conectar con el servidor');
    }

    if (res.statusCode == 401) {
      onUnauthorized?.call();
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(res.bodyBytes));
    }

    var message = 'Error inesperado';
    try {
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is Map && decoded['error'] != null) {
        message = decoded['error'].toString();
      }
    } catch (_) {
      // cuerpo no JSON; se conserva el mensaje generico
    }
    throw ApiException(res.statusCode, message);
  }
}
