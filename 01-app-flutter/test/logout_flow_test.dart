import 'dart:convert';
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
    httpClient: MockClient((req) async {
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
      if (req.url.path.endsWith('/ranking')) {
        return http.Response(
          jsonEncode([
            {'id': 1, 'name': 'Ana Ciudadana', 'points': 45},
          ]),
          200,
        );
      }
      return http.Response(jsonEncode([]), 200);
    }),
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

  testWidgets('cerrar sesion desde el perfil vuelve al login sin errores', (tester) async {
    final session = Session();
    await session.save('t', const User(id: 1, name: 'Ana', email: 'a@b.com', role: 'citizen', points: 45));
    await tester.pumpWidget(buildApp(session));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Cerrar sesion'));
    await tester.tap(find.text('Cerrar sesion'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesion'), findsOneWidget);
  });
}
