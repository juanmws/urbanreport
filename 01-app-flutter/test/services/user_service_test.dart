import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/user_service.dart';

UserService build(MockClient mock) =>
    UserService(ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x'));

void main() {
  test('me devuelve el perfil con conteos', () async {
    final mock = MockClient((req) async => http.Response(
          jsonEncode({
            'id': 1,
            'name': 'Ana',
            'email': 'ana@example.com',
            'role': 'citizen',
            'points': 45,
            'reports': {'pendiente': 1, 'en_proceso': 0, 'resuelto': 2, 'total': 3},
          }),
          200,
        ));
    final p = await build(mock).me();
    expect(p.name, 'Ana');
    expect(p.points, 45);
    expect(p.reports.total, 3);
    expect(p.reports.resuelto, 2);
  });

  test('ranking devuelve una lista ordenada', () async {
    final mock = MockClient((req) async => http.Response(
          jsonEncode([
            {'id': 1, 'name': 'Ana', 'points': 50},
            {'id': 2, 'name': 'Luis', 'points': 20},
          ]),
          200,
        ));
    final list = await build(mock).ranking();
    expect(list, hasLength(2));
    expect(list.first.name, 'Ana');
    expect(list.first.points, 50);
  });
}
