/// Entity representing a water intake log entry
class WaterIntakeEntity {
  final String id;
  final String userId;
  final double amountFlOz;
  final DateTime loggedAt;
  final DateTime loggedDate;

  const WaterIntakeEntity({
    required this.id,
    required this.userId,
    required this.amountFlOz,
    required this.loggedAt,
    required this.loggedDate,
  });

  /// Convert fluid ounces to cups (1 cup = 8 fl oz)
  double get amountCups => amountFlOz / 8.0;

  /// Convert fluid ounces to milliliters (1 fl oz ≈ 29.5735 ml)
  double get amountMl => amountFlOz * 29.5735;

  /// Convert fluid ounces to liters
  double get amountLiters => amountMl / 1000.0;

  /// Create entity from JSON
  factory WaterIntakeEntity.fromJson(Map<String, dynamic> json) {
    return WaterIntakeEntity(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amountFlOz: (json['amount_fl_oz'] as num).toDouble(),
      loggedAt: DateTime.parse(json['logged_at'] as String),
      loggedDate: DateTime.parse(json['logged_date'] as String),
    );
  }

  /// Convert entity to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount_fl_oz': amountFlOz,
      'logged_at': loggedAt.toIso8601String(),
      'logged_date': DateTime(loggedDate.year, loggedDate.month, loggedDate.day)
          .toIso8601String()
          .split('T')[0],
    };
  }

  @override
  String toString() {
    return 'WaterIntakeEntity(id: $id, amountFlOz: $amountFlOz, loggedAt: $loggedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is WaterIntakeEntity &&
        other.id == id &&
        other.userId == userId &&
        other.amountFlOz == amountFlOz &&
        other.loggedAt == loggedAt &&
        other.loggedDate == loggedDate;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        amountFlOz.hashCode ^
        loggedAt.hashCode ^
        loggedDate.hashCode;
  }
}
