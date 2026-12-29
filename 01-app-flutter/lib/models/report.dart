class StatusChange {
  final String oldStatus;
  final String newStatus;
  final String? changedByName;
  final DateTime changedAt;

  const StatusChange({
    required this.oldStatus,
    required this.newStatus,
    this.changedByName,
    required this.changedAt,
  });

  factory StatusChange.fromJson(Map<String, dynamic> j) => StatusChange(
        oldStatus: j['old_status'] as String,
        newStatus: j['new_status'] as String,
        changedByName: j['changed_by_name'] as String?,
        changedAt: DateTime.parse(j['changed_at'] as String),
      );
}

class Report {
  final int id;
  final int userId;
  final String type;
  final String title;
  final String description;
  final String photoUrl;
  final double latitude;
  final double longitude;
  final String? addressRef;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? authorName;
  final List<StatusChange> history;

  const Report({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.description,
    required this.photoUrl,
    required this.latitude,
    required this.longitude,
    this.addressRef,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.authorName,
    this.history = const [],
  });

  factory Report.fromJson(Map<String, dynamic> j) => Report(
        id: j['id'] as int,
        userId: j['user_id'] as int,
        type: j['type'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        photoUrl: j['photo_url'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        addressRef: j['address_ref'] as String?,
        status: j['status'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
        authorName: j['author_name'] as String?,
        history: (j['history'] as List?)
                ?.map((e) => StatusChange.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
