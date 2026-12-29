import '../models/user.dart';
import 'api_client.dart';

class AuthResult {
  final String token;
  final User user;
  const AuthResult(this.token, this.user);
}

class AuthService {
  final ApiClient _api;
  AuthService(this._api);

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _api.postJson('/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
    return AuthResult(data['token'] as String, User.fromJson(data['user'] as Map<String, dynamic>));
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.postJson('/api/auth/login', {
      'email': email,
      'password': password,
    });
    return AuthResult(data['token'] as String, User.fromJson(data['user'] as Map<String, dynamic>));
  }
}
