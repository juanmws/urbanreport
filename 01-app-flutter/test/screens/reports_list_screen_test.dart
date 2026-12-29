import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/report_service.dart';
import 'package:urbanreport/services/session.dart';
import 'package:urbanreport/screens/reports_list_screen.dart';
import 'package:urbanreport/widgets/report_card.dart';

Map<String, dynamic> reportJson(int id, String title) => {
      'id': id,
      'user_id': 2,
      'type': 'basura acumulada',
      'title': title,
      'description': 'Desc',
      'photo_url': '/uploads/x.png',
      'latitude': 8.98,
      'longitude': -79.52,
      'address_ref': null,
      'status': 'pendiente',
      'created_at': '2026-07-14T10:00:00.000Z',
      'updated_at': '2026-07-14T10:00:00.000Z',
      'author_name': 'Ana',
    };

void main() {
  testWidgets('muestra las tarjetas de los reportes', (tester) async {
    final mock = MockClient((_) async => http.Response(jsonEncode([reportJson(1, 'Uno'), reportJson(2, 'Dos')]), 200));
    final service = ReportService(ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x'));
    await tester.pumpWidget(MaterialApp(
      home: ReportsListScreen(reportService: service, session: Session(), onOpenReport: (_) {}, onCreate: () {}),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ReportCard), findsNWidgets(2));
    expect(find.text('Uno'), findsOneWidget);
  });

  testWidgets('la tarjeta llama onOpenReport y no hay FAB (crear vive en la barra)', (tester) async {
    final mock = MockClient((_) async => http.Response(jsonEncode([reportJson(7, 'Uno')]), 200));
    final service = ReportService(ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x'));
    int? opened;
    await tester.pumpWidget(MaterialApp(
      home: ReportsListScreen(reportService: service, session: Session(), onOpenReport: (id) => opened = id, onCreate: () {}),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.byType(ReportCard));
    expect(opened, 7);
  });

  testWidgets('muestra el estado vacio cuando no hay reportes', (tester) async {
    final mock = MockClient((_) async => http.Response(jsonEncode([]), 200));
    final service = ReportService(ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x'));
    await tester.pumpWidget(MaterialApp(
      home: ReportsListScreen(reportService: service, session: Session(), onOpenReport: (_) {}, onCreate: () {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No hay reportes'), findsOneWidget);
  });
}
