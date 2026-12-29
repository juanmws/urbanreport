import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urbanreport/models/user.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/report_service.dart';
import 'package:urbanreport/services/session.dart';
import 'package:urbanreport/screens/report_detail_screen.dart';

Map<String, dynamic> detailJson({String status = 'pendiente', int userId = 2}) => {
      'id': 5,
      'user_id': userId,
      'type': 'basura acumulada',
      'title': 'Basura en la esquina',
      'description': 'Hay mucha basura',
      'photo_url': '/uploads/x.png',
      'latitude': 8.98,
      'longitude': -79.52,
      'address_ref': 'Calle 50',
      'status': status,
      'created_at': '2026-07-14T10:00:00.000Z',
      'updated_at': '2026-07-14T10:00:00.000Z',
      'author_name': 'Ana',
      'history': [
        {'old_status': 'pendiente', 'new_status': 'en_proceso', 'changed_by_name': 'Muni', 'changed_at': '2026-07-14T11:00:00.000Z'}
      ],
    };

ReportService serviceReturning(Map<String, dynamic> json) => ReportService(
    ApiClient(httpClient: MockClient((_) async => http.Response(jsonEncode(json), 200)), tokenProvider: () => 't', baseUrl: 'http://x'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<Session> sessionWith({required int id, String role = 'citizen'}) async {
    final s = Session();
    await s.save('t', User(id: id, name: 'X', email: 'x@y.com', role: role, points: 0));
    return s;
  }

  testWidgets('muestra el detalle del reporte', (tester) async {
    final session = await sessionWith(id: 99);
    await tester.pumpWidget(MaterialApp(
      home: ReportDetailScreen(reportService: serviceReturning(detailJson()), session: session, reportId: 5, onEdit: (_) async {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Basura en la esquina'), findsOneWidget);
    expect(find.text('Hay mucha basura'), findsOneWidget);
  });

  testWidgets('el dueño de un reporte pendiente ve Editar y Eliminar', (tester) async {
    final session = await sessionWith(id: 2);
    await tester.pumpWidget(MaterialApp(
      home: ReportDetailScreen(reportService: serviceReturning(detailJson(userId: 2)), session: session, reportId: 5, onEdit: (_) async {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
  });

  testWidgets('un ciudadano ajeno no ve Editar ni Eliminar', (tester) async {
    final session = await sessionWith(id: 99);
    await tester.pumpWidget(MaterialApp(
      home: ReportDetailScreen(reportService: serviceReturning(detailJson(userId: 2)), session: session, reportId: 5, onEdit: (_) async {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Eliminar'), findsNothing);
  });

  testWidgets('el dueño ve Editar y Eliminar aunque el reporte no este pendiente', (tester) async {
    final session = await sessionWith(id: 2);
    await tester.pumpWidget(MaterialApp(
      home: ReportDetailScreen(
          reportService: serviceReturning(detailJson(status: 'resuelto', userId: 2)),
          session: session,
          reportId: 5,
          onEdit: (_) async {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
  });

  testWidgets('el admin ve Editar y Eliminar en un reporte ajeno aunque no este pendiente', (tester) async {
    final session = await sessionWith(id: 1, role: 'admin');
    await tester.pumpWidget(MaterialApp(
      home: ReportDetailScreen(
          reportService: serviceReturning(detailJson(status: 'en_proceso', userId: 2)),
          session: session,
          reportId: 5,
          onEdit: (_) async {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
  });

  testWidgets('el admin ve el boton de avanzar estado', (tester) async {
    final session = await sessionWith(id: 1, role: 'admin');
    await tester.pumpWidget(MaterialApp(
      home: ReportDetailScreen(reportService: serviceReturning(detailJson(status: 'pendiente')), session: session, reportId: 5, onEdit: (_) async {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Marcar como En proceso'), findsOneWidget);
  });
}
