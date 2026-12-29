import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/user_service.dart';
import 'package:urbanreport/screens/profile_screen.dart';

UserService buildService() {
  final mock = MockClient((req) async {
    if (req.url.path.endsWith('/me')) {
      return http.Response(
        jsonEncode({
          'id': 1,
          'name': 'Ana Ciudadana',
          'email': 'ana@example.com',
          'role': 'citizen',
          'points': 45,
          'reports': {'pendiente': 1, 'en_proceso': 0, 'resuelto': 2, 'total': 3},
        }),
        200,
      );
    }
    return http.Response(
      jsonEncode([
        {'id': 1, 'name': 'Ana Ciudadana', 'points': 45},
        {'id': 2, 'name': 'Luis Vecino', 'points': 10},
      ]),
      200,
    );
  });
  return UserService(ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x'));
}

void main() {
  testWidgets('muestra el perfil y el ranking', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ProfileScreen(userService: buildService(), onLogout: () {})));
    await tester.pumpAndSettle();
    expect(find.text('Ana Ciudadana'), findsWidgets);
    expect(find.textContaining('45'), findsWidgets);
    expect(find.text('Luis Vecino'), findsOneWidget);
  });

  testWidgets('el boton de cerrar sesion llama onLogout', (tester) async {
    var logout = false;
    await tester.pumpWidget(MaterialApp(home: ProfileScreen(userService: buildService(), onLogout: () => logout = true)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cerrar sesion'));
    await tester.tap(find.text('Cerrar sesion'));
    expect(logout, true);
  });
}
