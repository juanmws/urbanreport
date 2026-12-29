import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/auth_service.dart';
import 'package:urbanreport/services/session.dart';
import 'package:urbanreport/screens/register_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget build(AuthService auth, Session session, {VoidCallback? onRegistered}) => MaterialApp(
        home: RegisterScreen(authService: auth, session: session, onRegistered: onRegistered ?? () {}),
      );

  testWidgets('valida contrasenas que no coinciden', (tester) async {
    final auth = AuthService(ApiClient(httpClient: MockClient((_) async => http.Response('', 200)), tokenProvider: () => null, baseUrl: 'http://x'));
    await tester.pumpWidget(build(auth, Session()));
    await tester.enterText(find.byKey(const Key('reg_name')), 'Ana');
    await tester.enterText(find.byKey(const Key('reg_email')), 'ana@example.com');
    await tester.enterText(find.byKey(const Key('reg_password')), 'secret123');
    await tester.enterText(find.byKey(const Key('reg_confirm')), 'otradistinta');
    await tester.tap(find.text('Registrarme'));
    await tester.pump();
    expect(find.text('Las contrasenas no coinciden'), findsOneWidget);
  });

  testWidgets('registro exitoso guarda sesion y llama onRegistered', (tester) async {
    final auth = AuthService(ApiClient(
      httpClient: MockClient((_) async => http.Response(
            jsonEncode({'token': 'tok', 'user': {'id': 1, 'name': 'Ana', 'email': 'ana@example.com', 'role': 'citizen', 'points': 0}}),
            201,
          )),
      tokenProvider: () => null,
      baseUrl: 'http://x',
    ));
    final session = Session();
    var done = false;
    await tester.pumpWidget(build(auth, session, onRegistered: () => done = true));
    await tester.enterText(find.byKey(const Key('reg_name')), 'Ana');
    await tester.enterText(find.byKey(const Key('reg_email')), 'ana@example.com');
    await tester.enterText(find.byKey(const Key('reg_password')), 'secret123');
    await tester.enterText(find.byKey(const Key('reg_confirm')), 'secret123');
    await tester.tap(find.text('Registrarme'));
    await tester.pumpAndSettle();
    expect(done, true);
    expect(session.isAuthenticated, true);
  });

  testWidgets('correo duplicado muestra el mensaje del servidor', (tester) async {
    final auth = AuthService(ApiClient(
      httpClient: MockClient((_) async => http.Response(jsonEncode({'error': 'El correo ya esta registrado'}), 409)),
      tokenProvider: () => null,
      baseUrl: 'http://x',
    ));
    await tester.pumpWidget(build(auth, Session()));
    await tester.enterText(find.byKey(const Key('reg_name')), 'Ana');
    await tester.enterText(find.byKey(const Key('reg_email')), 'dup@example.com');
    await tester.enterText(find.byKey(const Key('reg_password')), 'secret123');
    await tester.enterText(find.byKey(const Key('reg_confirm')), 'secret123');
    await tester.tap(find.text('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.text('El correo ya esta registrado'), findsOneWidget);
  });
}
