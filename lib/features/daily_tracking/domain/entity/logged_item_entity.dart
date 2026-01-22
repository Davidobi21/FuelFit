enum LoggedItemType {
  food,
  workout;

  String toJson() => name;

  static LoggedItemType fromJson(String value) {
    return LoggedItemType.values.firstWhere((e) => e.name == value);
  }
}

class LoggedItemEntity {
  final String id;
  final String userId;
  final LoggedItemType itemType;
  final String itemName;
  final int calories;

  // For foods only
  final int? protein;
  final int? carbs;
  final int? fats;

  // For workouts only
  final String? intensity;
  final int? durationMinutes;

  // Common fields
  final DateTime loggedAt;
  final DateTime loggedDate;
  final DateTime createdAt;

  const LoggedItemEntity({
    required this.id,
    required this.userId,
    required this.itemType,
    required this.itemName,
    required this.calories,
    this.protein,
    this.carbs,
    this.fats,
    this.intensity,
    this.durationMinutes,
    required this.loggedAt,
    required this.loggedDate,
    required this.createdAt,
  });

  bool get isFood => itemType == LoggedItemType.food;
  bool get isWorkout => itemType == LoggedItemType.workout;

  factory LoggedItemEntity.fromJson(Map<String, dynamic> json) {
    return LoggedItemEntity(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      itemType: LoggedItemType.fromJson(json['item_type'] as String),
      itemName: json['item_name'] as String,
      calories: json['calories'] as int,
      protein: json['protein'] as int?,
      carbs: json['carbs'] as int?,
      fats: json['fats'] as int?,
      intensity: json['intensity'] as String?,
      durationMinutes: json['duration_minutes'] as int?,
      loggedAt: DateTime.parse(json['logged_at'] as String),
      loggedDate: DateTime.parse(json['logged_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'item_type': itemType.toJson(),
      'item_name': itemName,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'intensity': intensity,
      'duration_minutes': durationMinutes,
      'logged_at': loggedAt.toIso8601String(),
      'logged_date': loggedDate.toIso8601String().split('T')[0], // Date only
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Factory for creating a food log
  factory LoggedItemEntity.food({
    required String id,
    required String userId,
    required String itemName,
    required int calories,
    required int protein,
    required int carbs,
    required int fats,
    DateTime? loggedAt,
    DateTime? loggedDate,
  }) {
    final now = DateTime.now();
    return LoggedItemEntity(
      id: id,
      userId: userId,
      itemType: LoggedItemType.food,
      itemName: itemName,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fats: fats,
      loggedAt: loggedAt ?? now,
      loggedDate: loggedDate ?? DateTime(now.year, now.month, now.day),
      createdAt: now,
    );
  }

  // Factory for creating a workout log
  factory LoggedItemEntity.workout({
    required String id,
    required String userId,
    required String itemName,
    required int calories,
    required String intensity,
    required int durationMinutes,
    DateTime? loggedAt,
    DateTime? loggedDate,
  }) {
    final now = DateTime.now();
    return LoggedItemEntity(
      id: id,
      userId: userId,
      itemType: LoggedItemType.workout,
      itemName: itemName,
      calories: calories,
      intensity: intensity,
      durationMinutes: durationMinutes,
      loggedAt: loggedAt ?? now,
      loggedDate: loggedDate ?? DateTime(now.year, now.month, now.day),
      createdAt: now,
    );
  }
}
