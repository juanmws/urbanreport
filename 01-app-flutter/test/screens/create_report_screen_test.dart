import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/models/report.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/media_sources.dart';
import 'package:urbanreport/services/report_service.dart';
import 'package:urbanreport/screens/create_report_screen.dart';
import '../helpers/fakes.dart';

Map<String, dynamic> reportJson() => {
      'id': 1,
      'user_id': 2,
      'type': 'basura acumulada',
      'title': 'Reporte precargado',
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

ReportService buildService(int status) => ReportService(ApiClient(
      httpClient: MockClient((_) async => http.Response(jsonEncode(reportJson()), status)),
      tokenProvider: () => 't',
      baseUrl: 'http://x',
    ));

void main() {
  testWidgets('crea un reporte y llama onSaved', (tester) async {
    var saved = false;
    await tester.pumpWidget(MaterialApp(
      home: CreateReportScreen(
        reportService: buildService(201),
        photoSource: FakePhotoSource(const PickedPhoto([1, 2, 3], 'p.png')),
        locationSource: FakeLocationSource((latitude: 8.98, longitude: -79.52)),
        onSaved: () => saved = true,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create_type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('basura acumulada').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('create_title')), 'Basura');
    await tester.enterText(find.byKey(const Key('create_description')), 'Mucha basura');
    await tester.ensureVisible(find.text('Galeria'));
    await tester.tap(find.text('Galeria'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Guardar reporte'));
    await tester.tap(find.text('Guardar reporte'));
    await tester.pumpAndSettle();
    expect(saved, true);
  });

  testWidgets('valida que el titulo es obligatorio', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: CreateReportScreen(
        reportService: buildService(201),
        photoSource: FakePhotoSource(null),
        locationSource: FakeLocationSource(null),
        onSaved: () {},
      ),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Guardar reporte'));
    await tester.tap(find.text('Guardar reporte'));
    await tester.pump();
    expect(find.text('El titulo es obligatorio'), findsOneWidget);
  });

  testWidgets('modo edicion precarga los datos y muestra Guardar cambios', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: CreateReportScreen(
        reportService: buildService(200),
        photoSource: FakePhotoSource(null),
        locationSource: FakeLocationSource(null),
        existing: Report.fromJson(reportJson()),
        onSaved: () {},
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Guardar cambios'), findsOneWidget);
    expect(find.text('Reporte precargado'), findsOneWidget);
  });
}
