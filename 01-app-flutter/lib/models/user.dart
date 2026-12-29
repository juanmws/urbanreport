class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final int points;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.points,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        role: (json['role'] ?? 'citizen') as String,
        points: (json['points'] ?? 0) as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'points': points,
      };
}
