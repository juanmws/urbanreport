import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/api_exception.dart';
import 'package:urbanreport/services/auth_service.dart';

AuthService buildService(MockClient mock) =>
    AuthService(ApiClient(httpClient: mock, tokenProvider: () => null, baseUrl: 'http://x'));

void main() {
  test('register devuelve token y usuario', () async {
    final mock = MockClient((req) async => http.Response(
          jsonEncode({
            'token': 'tok',
            'user': {'id': 1, 'name': 'Ana', 'email': 'ana@example.com', 'role': 'citizen', 'points': 0},
          }),
          201,
        ));
    final result = await buildService(mock).register(name: 'Ana', email: 'ana@example.com', password: 'secret123');
    expect(result.token, 'tok');
    expect(result.user.email, 'ana@example.com');
  });

  test('login devuelve token y usuario', () async {
    final mock = MockClient((req) async => http.Response(
          jsonEncode({
            'token': 'tok2',
            'user': {'id': 2, 'name': 'Luis', 'email': 'luis@example.com', 'role': 'citizen', 'points': 10},
          }),
          200,
        ));
    final result = await buildService(mock).login(email: 'luis@example.com', password: 'luis12345');
    expect(result.token, 'tok2');
    expect(result.user.name, 'Luis');
  });

  test('propaga ApiException en credenciales invalidas', () async {
    final mock = MockClient((req) async => http.Response(jsonEncode({'error': 'Correo o contrasena incorrectos'}), 401));
    expect(
      () => buildService(mock).login(email: 'x@y.com', password: 'mala'),
      throwsA(isA<ApiException>()),
    );
  });
}
