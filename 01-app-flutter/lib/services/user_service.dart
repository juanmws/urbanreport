import 'api_client.dart';

class ProfileCounts {
  final int pendiente;
  final int enProceso;
  final int resuelto;
  final int total;

  const ProfileCounts({
    required this.pendiente,
    required this.enProceso,
    required this.resuelto,
    required this.total,
  });

  factory ProfileCounts.fromJson(Map<String, dynamic> j) => ProfileCounts(
        pendiente: (j['pendiente'] ?? 0) as int,
        enProceso: (j['en_proceso'] ?? 0) as int,
        resuelto: (j['resuelto'] ?? 0) as int,
        total: (j['total'] ?? 0) as int,
      );
}

class Profile {
  final int id;
  final String name;
  final String email;
  final String role;
  final int points;
  final ProfileCounts reports;

  const Profile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.points,
    required this.reports,
  });

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'] as int,
        name: j['name'] as String,
        email: j['email'] as String,
        role: (j['role'] ?? 'citizen') as String,
        points: (j['points'] ?? 0) as int,
        reports: ProfileCounts.fromJson((j['reports'] ?? const {}) as Map<String, dynamic>),
      );
}

class RankingEntry {
  final int id;
  final String name;
  final int points;

  const RankingEntry({required this.id, required this.name, required this.points});

  factory RankingEntry.fromJson(Map<String, dynamic> j) => RankingEntry(
        id: j['id'] as int,
        name: j['name'] as String,
        points: (j['points'] ?? 0) as int,
      );
}

class UserService {
  final ApiClient _api;
  UserService(this._api);

  Future<Profile> me() async {
    final data = await _api.get('/api/users/me');
    return Profile.fromJson(data as Map<String, dynamic>);
  }

  Future<List<RankingEntry>> ranking() async {
    final data = await _api.get('/api/users/ranking');
    return (data as List).map((e) => RankingEntry.fromJson(e as Map<String, dynamic>)).toList();
  }
}
