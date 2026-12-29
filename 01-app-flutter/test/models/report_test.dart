import 'package:flutter_test/flutter_test.dart';
import 'package:urbanreport/models/report.dart';

void main() {
  final json = {
    'id': 7,
    'user_id': 2,
    'type': 'basura acumulada',
    'title': 'Basura en la esquina',
    'description': 'Se acumula basura',
    'photo_url': '/uploads/x.png',
    'latitude': 8.98,
    'longitude': -79.52,
    'address_ref': 'Calle 50',
    'status': 'pendiente',
    'created_at': '2026-07-14T10:00:00.000Z',
    'updated_at': '2026-07-14T10:00:00.000Z',
    'author_name': 'Ana',
    'history': [
      {
        'old_status': 'pendiente',
        'new_status': 'en_proceso',
        'changed_by_name': 'Muni',
        'changed_at': '2026-07-14T11:00:00.000Z',
      }
    ],
  };

  test('Report.fromJson mapea los campos y el historial', () {
    final r = Report.fromJson(json);
    expect(r.id, 7);
    expect(r.userId, 2);
    expect(r.type, 'basura acumulada');
    expect(r.photoUrl, '/uploads/x.png');
    expect(r.latitude, 8.98);
    expect(r.addressRef, 'Calle 50');
    expect(r.authorName, 'Ana');
    expect(r.history, hasLength(1));
    expect(r.history.first.newStatus, 'en_proceso');
    expect(r.history.first.changedByName, 'Muni');
  });

  test('Report.fromJson tolera history ausente y address_ref nulo', () {
    final r = Report.fromJson({
      ...json,
      'address_ref': null,
    }..remove('history'));
    expect(r.history, isEmpty);
    expect(r.addressRef, isNull);
  });
}
