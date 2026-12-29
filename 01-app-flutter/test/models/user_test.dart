import 'package:flutter_test/flutter_test.dart';
import 'package:urbanreport/models/user.dart';

void main() {
  test('User.fromJson mapea los campos y expone isAdmin', () {
    final u = User.fromJson({
      'id': 1,
      'name': 'Ana',
      'email': 'ana@example.com',
      'role': 'citizen',
      'points': 45,
    });
    expect(u.id, 1);
    expect(u.name, 'Ana');
    expect(u.email, 'ana@example.com');
    expect(u.role, 'citizen');
    expect(u.points, 45);
    expect(u.isAdmin, false);
  });

  test('isAdmin es true cuando el rol es admin', () {
    final u = User.fromJson({'id': 2, 'name': 'Muni', 'email': 'a@b.pa', 'role': 'admin', 'points': 0});
    expect(u.isAdmin, true);
  });

  test('toJson y fromJson son simetricos', () {
    const u = User(id: 3, name: 'Luis', email: 'l@e.com', role: 'citizen', points: 10);
    expect(User.fromJson(u.toJson()).email, 'l@e.com');
  });
}
