import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urbanreport/app.dart';
import 'package:urbanreport/models/user.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/auth_service.dart';
import 'package:urbanreport/services/report_service.dart';
import 'package:urbanreport/services/session.dart';
import 'package:urbanreport/services/user_service.dart';
import 'helpers/fakes.dart';

UrbanReportApp buildApp(Session session) {
  final api = ApiClient(
    httpClient: MockClient((_) async => http.Response(jsonEncode([]), 200)),
    tokenProvider: () => session.token,
    baseUrl: 'http://x',
  );
  return UrbanReportApp(
    session: session,
    authService: AuthService(api),
    reportService: ReportService(api),
    userService: UserService(api),
    photoSource: FakePhotoSource(null),
    locationSource: FakeLocationSource(null),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sin sesion muestra el login', (tester) async {
    await tester.pumpWidget(buildApp(Session()));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesion'), findsOneWidget);
  });

  testWidgets('con sesion muestra la lista de reportes', (tester) async {
    final session = Session();
    await session.save('t', const User(id: 1, name: 'Ana', email: 'a@b.com', role: 'citizen', points: 0));
    await tester.pumpWidget(buildApp(session));
    await tester.pumpAndSettle();
    expect(find.text('Reportes'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
