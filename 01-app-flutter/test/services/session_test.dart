import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urbanreport/models/user.dart';
import 'package:urbanreport/services/session.dart';

void main() {
  const user = User(id: 1, name: 'Ana', email: 'ana@example.com', role: 'citizen', points: 10);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('empieza sin sesion', () async {
    final s = Session();
    await s.load();
    expect(s.isAuthenticated, false);
    expect(s.token, isNull);
  });

  test('save guarda token y usuario, y notifica', () async {
    final s = Session();
    var notified = 0;
    s.addListener(() => notified++);
    await s.save('tok123', user);
    expect(s.isAuthenticated, true);
    expect(s.token, 'tok123');
    expect(s.user!.email, 'ana@example.com');
    expect(notified, greaterThan(0));
  });

  test('load recupera la sesion persistida', () async {
    final s1 = Session();
    await s1.save('tok123', user);
    final s2 = Session();
    await s2.load();
    expect(s2.token, 'tok123');
    expect(s2.user!.name, 'Ana');
  });

  test('clear borra la sesion', () async {
    final s = Session();
    await s.save('tok123', user);
    await s.clear();
    expect(s.isAuthenticated, false);
    expect(s.user, isNull);
  });

  test('load no lanza si el usuario guardado tiene JSON corrupto', () async {
    SharedPreferences.setMockInitialValues({'token': 't', 'user': 'not-json'});
    final s = Session();
    await s.load();
    expect(s.isAuthenticated, false);
    expect(s.user, isNull);
  });
}
