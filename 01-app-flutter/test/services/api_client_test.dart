import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/api_exception.dart';

void main() {
  test('get agrega el header Authorization cuando hay token y decodifica JSON', () async {
    String? seenAuth;
    final mock = MockClient((req) async {
      seenAuth = req.headers['authorization'];
      return http.Response(jsonEncode({'ok': true}), 200);
    });
    final api = ApiClient(httpClient: mock, tokenProvider: () => 'abc', baseUrl: 'http://x');
    final data = await api.get('/api/health');
    expect(seenAuth, 'Bearer abc');
    expect(data['ok'], true);
  });

  test('lanza ApiException con el mensaje del cuerpo en un error', () async {
    final mock = MockClient((req) async => http.Response(jsonEncode({'error': 'Correo invalido'}), 400));
    final api = ApiClient(httpClient: mock, tokenProvider: () => null, baseUrl: 'http://x');
    expect(
      () => api.postJson('/api/auth/register', {}),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 400).having((e) => e.message, 'message', 'Correo invalido')),
    );
  });

  test('invoca onUnauthorized ante un 401', () async {
    var called = false;
    final mock = MockClient((req) async => http.Response(jsonEncode({'error': 'Token invalido'}), 401));
    final api = ApiClient(httpClient: mock, tokenProvider: () => 'x', baseUrl: 'http://x')
      ..onUnauthorized = () => called = true;
    await expectLater(() => api.get('/api/users/me'), throwsA(isA<ApiException>()));
    expect(called, true);
  });

  test('delete acepta 204 sin cuerpo', () async {
    final mock = MockClient((req) async => http.Response('', 204));
    final api = ApiClient(httpClient: mock, tokenProvider: () => 'x', baseUrl: 'http://x');
    await api.delete('/api/reports/1');
  });

  test('multipart envia los campos y el archivo', () async {
    // Nota: se usa MockClient.streaming en lugar de MockClient porque el
    // constructor no-streaming de http 1.6.0 siempre reconstruye la
    // solicitud entrante como http.Request antes de invocarlo (ver
    // package:http/src/mock_client.dart), perdiendo el tipo original
    // MultipartRequest. MockClient.streaming reenvia el BaseRequest tal
    // cual, permitiendo verificar el tipo real que produce ApiClient.
    http.BaseRequest? seen;
    final mock = MockClient.streaming((req, bodyStream) async {
      seen = req;
      return http.StreamedResponse(
        Stream.value(utf8.encode(jsonEncode({'id': 1}))),
        201,
      );
    });
    final api = ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x');
    final data = await api.multipart('POST', '/api/reports',
        fields: {'title': 'Hola'}, fileBytes: [1, 2, 3], filename: 'p.png');
    expect(data['id'], 1);
    expect(seen, isA<http.MultipartRequest>());
  });
}
