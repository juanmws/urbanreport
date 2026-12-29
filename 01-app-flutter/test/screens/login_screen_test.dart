import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/auth_service.dart';
import 'package:urbanreport/services/session.dart';
import 'package:urbanreport/screens/login_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget build(AuthService auth, Session session, {VoidCallback? onLoggedIn}) => MaterialApp(
        home: LoginScreen(
          authService: auth,
          session: session,
          onLoggedIn: onLoggedIn ?? () {},
          onGoToRegister: () {},
        ),
      );

  testWidgets('muestra error de validacion con correo vacio', (tester) async {
    final auth = AuthService(ApiClient(httpClient: MockClient((_) async => http.Response('', 200)), tokenProvider: () => null, baseUrl: 'http://x'));
    await tester.pumpWidget(build(auth, Session()));
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('El correo es obligatorio'), findsOneWidget);
  });

  testWidgets('login exitoso guarda sesion y llama onLoggedIn', (tester) async {
    final auth = AuthService(ApiClient(
      httpClient: MockClient((_) async => http.Response(
            jsonEncode({'token': 'tok', 'user': {'id': 1, 'name': 'Ana', 'email': 'ana@example.com', 'role': 'citizen', 'points': 0}}),
            200,
          )),
      tokenProvider: () => null,
      baseUrl: 'http://x',
    ));
    final session = Session();
    var loggedIn = false;
    await tester.pumpWidget(build(auth, session, onLoggedIn: () => loggedIn = true));
    await tester.enterText(find.byKey(const Key('login_email')), 'ana@example.com');
    await tester.enterText(find.byKey(const Key('login_password')), 'secret123');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(loggedIn, true);
    expect(session.isAuthenticated, true);
  });

  testWidgets('login fallido muestra SnackBar con el mensaje del servidor', (tester) async {
    final auth = AuthService(ApiClient(
      httpClient: MockClient((_) async => http.Response(jsonEncode({'error': 'Correo o contrasena incorrectos'}), 401)),
      tokenProvider: () => null,
      baseUrl: 'http://x',
    ));
    await tester.pumpWidget(build(auth, Session()));
    await tester.enterText(find.byKey(const Key('login_email')), 'ana@example.com');
    await tester.enterText(find.byKey(const Key('login_password')), 'mala');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Correo o contrasena incorrectos'), findsOneWidget);
  });
}
