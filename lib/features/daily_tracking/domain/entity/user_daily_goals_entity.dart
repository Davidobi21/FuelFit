class UserDailyGoalsEntity {
  final String id;
  final String userId;
  final int dailyCalories;
  final int dailyProtein;
  final int dailyCarbs;
  final int dailyFats;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserDailyGoalsEntity({
    required this.id,
    required this.userId,
    required this.dailyCalories,
    required this.dailyProtein,
    required this.dailyCarbs,
    required this.dailyFats,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserDailyGoalsEntity.fromJson(Map<String, dynamic> json) {
    return UserDailyGoalsEntity(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      dailyCalories: json['daily_calories'] as int,
      dailyProtein: json['daily_protein'] as int,
      dailyCarbs: json['daily_carbs'] as int,
      dailyFats: json['daily_fats'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'daily_calories': dailyCalories,
      'daily_protein': dailyProtein,
      'daily_carbs': dailyCarbs,
      'daily_fats': dailyFats,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserDailyGoalsEntity copyWith({
    String? id,
    String? userId,
    int? dailyCalories,
    int? dailyProtein,
    int? dailyCarbs,
    int? dailyFats,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserDailyGoalsEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      dailyProtein: dailyProtein ?? this.dailyProtein,
      dailyCarbs: dailyCarbs ?? this.dailyCarbs,
      dailyFats: dailyFats ?? this.dailyFats,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
