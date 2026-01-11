import 'package:json_annotation/json_annotation.dart';

part 'loyalty_program.g.dart';

@JsonSerializable()
class LoyaltyTier {
  final String id;
  final String name;
  final String description;
  @JsonKey(name: 'min_points')
  final int minPoints;
  @JsonKey(name: 'max_points')
  final int? maxPoints;
  final double multiplier;
  final String color;
  final String icon;
  final List<String> benefits;

  const LoyaltyTier({
    required this.id,
    required this.name,
    required this.description,
    required this.minPoints,
    this.maxPoints,
    required this.multiplier,
    required this.color,
    required this.icon,
    required this.benefits,
  });

  factory LoyaltyTier.fromJson(Map<String, dynamic> json) =>
      _$LoyaltyTierFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyTierToJson(this);
}

@JsonSerializable()
class LoyaltyPoints {
  @JsonKey(name: 'total_points')
  final int totalPoints;
  @JsonKey(name: 'available_points')
  final int availablePoints;
  @JsonKey(name: 'redeemed_points')
  final int redeemedPoints;
  @JsonKey(name: 'pending_points')
  final int pendingPoints;
  @JsonKey(name: 'lifetime_points')
  final int lifetimePoints;

  const LoyaltyPoints({
    required this.totalPoints,
    required this.availablePoints,
    required this.redeemedPoints,
    required this.pendingPoints,
    required this.lifetimePoints,
  });

  factory LoyaltyPoints.fromJson(Map<String, dynamic> json) =>
      _$LoyaltyPointsFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyPointsToJson(this);
}

@JsonSerializable()
class PointsTransaction {
  final String id;
  final String type;
  final int points;
  final String description;
  @JsonKey(name: 'booking_id')
  final String? bookingId;
  @JsonKey(name: 'referral_id')
  final String? referralId;
  final String status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;

  const PointsTransaction({
    required this.id,
    required this.type,
    required this.points,
    required this.description,
    this.bookingId,
    this.referralId,
    required this.status,
    required this.createdAt,
    this.expiresAt,
  });

  factory PointsTransaction.fromJson(Map<String, dynamic> json) =>
      _$PointsTransactionFromJson(json);

  Map<String, dynamic> toJson() => _$PointsTransactionToJson(this);

  bool get isEarned => type == 'earned';
  bool get isRedeemed => type == 'redeemed';
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
}

@JsonSerializable()
class Reward {
  final String id;
  final String name;
  final String description;
  @JsonKey(name: 'points_required')
  final int pointsRequired;
  @JsonKey(name: 'discount_type')
  final String discountType;
  @JsonKey(name: 'discount_value')
  final double discountValue;
  @JsonKey(name: 'max_discount')
  final double? maxDiscount;
  @JsonKey(name: 'min_order_amount')
  final double? minOrderAmount;
  @JsonKey(name: 'valid_until')
  final DateTime? validUntil;
  @JsonKey(name: 'usage_limit')
  final int? usageLimit;
  @JsonKey(name: 'times_used')
  final int timesUsed;
  final String category;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'is_active')
  final bool isActive;

  const Reward({
    required this.id,
    required this.name,
    required this.description,
    required this.pointsRequired,
    required this.discountType,
    required this.discountValue,
    this.maxDiscount,
    this.minOrderAmount,
    this.validUntil,
    this.usageLimit,
    this.timesUsed = 0,
    required this.category,
    this.imageUrl,
    this.isActive = true,
  });

  factory Reward.fromJson(Map<String, dynamic> json) =>
      _$RewardFromJson(json);

  Map<String, dynamic> toJson() => _$RewardToJson(this);

  bool get isAvailable => 
      isActive && 
      (usageLimit == null || timesUsed < usageLimit!) &&
      (validUntil == null || DateTime.now().isBefore(validUntil!));

  String get formattedDiscount {
    if (discountType == 'percentage') {
      return '${discountValue.toInt()}% OFF';
    } else {
      return '\$${discountValue.toStringAsFixed(2)} OFF';
    }
  }
}

@JsonSerializable()
class LoyaltyStatus {
  @JsonKey(name: 'current_tier')
  final LoyaltyTier currentTier;
  @JsonKey(name: 'next_tier')
  final LoyaltyTier? nextTier;
  @JsonKey(name: 'points_to_next_tier')
  final int? pointsToNextTier;
  final LoyaltyPoints points;
  @JsonKey(name: 'member_since')
  final DateTime memberSince;
  @JsonKey(name: 'tier_expires_at')
  final DateTime? tierExpiresAt;

  const LoyaltyStatus({
    required this.currentTier,
    this.nextTier,
    this.pointsToNextTier,
    required this.points,
    required this.memberSince,
    this.tierExpiresAt,
  });

  factory LoyaltyStatus.fromJson(Map<String, dynamic> json) =>
      _$LoyaltyStatusFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyStatusToJson(this);

  double get progressToNextTier {
    if (nextTier == null || pointsToNextTier == null) return 1.0;
    final currentTierPoints = points.availablePoints - currentTier.minPoints;
    final totalTierGap = nextTier!.minPoints - currentTier.minPoints;
    return (currentTierPoints / totalTierGap).clamp(0.0, 1.0);
  }
}