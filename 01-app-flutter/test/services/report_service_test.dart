import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urbanreport/services/api_client.dart';
import 'package:urbanreport/services/report_service.dart';

Map<String, dynamic> reportJson(Map<String, dynamic> overrides) => {
      'id': 1,
      'user_id': 2,
      'type': 'basura acumulada',
      'title': 'Titulo',
      'description': 'Desc',
      'photo_url': '/uploads/x.png',
      'latitude': 8.98,
      'longitude': -79.52,
      'address_ref': null,
      'status': 'pendiente',
      'created_at': '2026-07-14T10:00:00.000Z',
      'updated_at': '2026-07-14T10:00:00.000Z',
      'author_name': 'Ana',
      ...overrides,
    };

ReportService build(MockClient mock) =>
    ReportService(ApiClient(httpClient: mock, tokenProvider: () => 't', baseUrl: 'http://x'));

void main() {
  test('list arma el querystring con los filtros', () async {
    String? path;
    final mock = MockClient((req) async {
      path = req.url.toString();
      return http.Response(jsonEncode([reportJson({})]), 200);
    });
    final reports = await build(mock).list(type: 'basura acumulada', status: 'pendiente', mine: true);
    expect(reports, hasLength(1));
    expect(path, contains('type=basura'));
    expect(path, contains('status=pendiente'));
    expect(path, contains('mine=true'));
  });

  test('detail devuelve un Report', () async {
    final mock = MockClient((req) async => http.Response(jsonEncode(reportJson({'title': 'Detalle'})), 200));
    final r = await build(mock).detail(1);
    expect(r.title, 'Detalle');
  });

  test('create envia multipart y devuelve el reporte creado', () async {
    // NOTA: se usa MockClient.streaming en vez de MockClient plano.
    // MockClient (constructor simple) reconstruye cada request entrante en un
    // http.Request plano antes de invocar el handler (ver http 1.6.0,
    // lib/src/mock_client.dart), por lo que `seen is http.MultipartRequest`
    // nunca podria ser true con esa forma. MockClient.streaming entrega el
    // BaseRequest original (el http.MultipartRequest real) al handler, que es
    // lo que esta asercion necesita para ser una prueba valida.
    http.BaseRequest? seen;
    final mock = MockClient.streaming((req, bodyStream) async {
      seen = req;
      final bytes = utf8.encode(jsonEncode(reportJson({'id': 9})));
      return http.StreamedResponse(Stream.value(bytes), 201);
    });
    final r = await build(mock).create(
      type: 'basura acumulada',
      title: 'Nuevo',
      description: 'Desc',
      latitude: 8.98,
      longitude: -79.52,
      addressRef: 'Calle 50',
      photoBytes: [1, 2, 3],
      photoFilename: 'p.png',
    );
    expect(r.id, 9);
    expect(seen, isA<http.MultipartRequest>());
    expect(seen!.method, 'POST');
  });

  test('create fija el Content-Type del archivo segun los magic bytes (PNG)', () async {
    http.BaseRequest? seen;
    final mock = MockClient.streaming((req, bodyStream) async {
      seen = req;
      final bytes = utf8.encode(jsonEncode(reportJson({'id': 9})));
      return http.StreamedResponse(Stream.value(bytes), 201);
    });
    await build(mock).create(
      type: 'basura acumulada',
      title: 'Nuevo',
      description: 'Desc',
      latitude: 8.98,
      longitude: -79.52,
      photoBytes: const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
      photoFilename: 'p.png',
    );
    final file = (seen as http.MultipartRequest).files.first;
    expect(file.contentType.mimeType, 'image/png');
  });

  test('update con foto nueva envia PUT multipart y devuelve el reporte actualizado', () async {
    // Ver nota en el test de create: se necesita MockClient.streaming para que
    // `seen` conserve el http.MultipartRequest real.
    http.BaseRequest? seen;
    final mock = MockClient.streaming((req, bodyStream) async {
      seen = req;
      final bytes = utf8.encode(jsonEncode(reportJson({'id': 1, 'title': 'Editado'})));
      return http.StreamedResponse(Stream.value(bytes), 200);
    });
    final r = await build(mock).update(
      1,
      type: 'basura acumulada',
      title: 'Editado',
      description: 'Desc',
      addressRef: 'Calle 50',
      photoBytes: [1, 2, 3],
      photoFilename: 'p.png',
    );
    expect(r.id, 1);
    expect(r.title, 'Editado');
    expect(seen, isA<http.MultipartRequest>());
    expect(seen!.method, 'PUT');
  });

  test('update sin foto tambien envia PUT multipart (solo campos) y devuelve el reporte', () async {
    http.BaseRequest? seen;
    final mock = MockClient.streaming((req, bodyStream) async {
      seen = req;
      final bytes = utf8.encode(jsonEncode(reportJson({'id': 1, 'title': 'Sin foto'})));
      return http.StreamedResponse(Stream.value(bytes), 200);
    });
    final r = await build(mock).update(
      1,
      type: 'basura acumulada',
      title: 'Sin foto',
      description: 'Desc',
    );
    expect(r.id, 1);
    expect(r.title, 'Sin foto');
    expect(seen, isA<http.MultipartRequest>());
    expect(seen!.method, 'PUT');
    expect((seen as http.MultipartRequest).files, isEmpty);
  });

  test('changeStatus hace PATCH y devuelve el reporte', () async {
    final mock = MockClient((req) async => http.Response(jsonEncode(reportJson({'status': 'en_proceso'})), 200));
    final r = await build(mock).changeStatus(1, 'en_proceso');
    expect(r.status, 'en_proceso');
  });

  test('remove hace DELETE sin lanzar', () async {
    final mock = MockClient((req) async => http.Response('', 204));
    await build(mock).remove(1);
  });
}
