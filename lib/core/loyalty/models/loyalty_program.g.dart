// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_program.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyTier _$LoyaltyTierFromJson(Map<String, dynamic> json) => LoyaltyTier(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  minPoints: (json['min_points'] as num).toInt(),
  maxPoints: (json['max_points'] as num?)?.toInt(),
  multiplier: (json['multiplier'] as num).toDouble(),
  color: json['color'] as String,
  icon: json['icon'] as String,
  benefits: (json['benefits'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$LoyaltyTierToJson(LoyaltyTier instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'min_points': instance.minPoints,
      'max_points': instance.maxPoints,
      'multiplier': instance.multiplier,
      'color': instance.color,
      'icon': instance.icon,
      'benefits': instance.benefits,
    };

LoyaltyPoints _$LoyaltyPointsFromJson(Map<String, dynamic> json) =>
    LoyaltyPoints(
      totalPoints: (json['total_points'] as num).toInt(),
      availablePoints: (json['available_points'] as num).toInt(),
      redeemedPoints: (json['redeemed_points'] as num).toInt(),
      pendingPoints: (json['pending_points'] as num).toInt(),
      lifetimePoints: (json['lifetime_points'] as num).toInt(),
    );

Map<String, dynamic> _$LoyaltyPointsToJson(LoyaltyPoints instance) =>
    <String, dynamic>{
      'total_points': instance.totalPoints,
      'available_points': instance.availablePoints,
      'redeemed_points': instance.redeemedPoints,
      'pending_points': instance.pendingPoints,
      'lifetime_points': instance.lifetimePoints,
    };

PointsTransaction _$PointsTransactionFromJson(Map<String, dynamic> json) =>
    PointsTransaction(
      id: json['id'] as String,
      type: json['type'] as String,
      points: (json['points'] as num).toInt(),
      description: json['description'] as String,
      bookingId: json['booking_id'] as String?,
      referralId: json['referral_id'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$PointsTransactionToJson(PointsTransaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'points': instance.points,
      'description': instance.description,
      'booking_id': instance.bookingId,
      'referral_id': instance.referralId,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
    };

Reward _$RewardFromJson(Map<String, dynamic> json) => Reward(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  pointsRequired: (json['points_required'] as num).toInt(),
  discountType: json['discount_type'] as String,
  discountValue: (json['discount_value'] as num).toDouble(),
  maxDiscount: (json['max_discount'] as num?)?.toDouble(),
  minOrderAmount: (json['min_order_amount'] as num?)?.toDouble(),
  validUntil: json['valid_until'] == null
      ? null
      : DateTime.parse(json['valid_until'] as String),
  usageLimit: (json['usage_limit'] as num?)?.toInt(),
  timesUsed: (json['times_used'] as num?)?.toInt() ?? 0,
  category: json['category'] as String,
  imageUrl: json['image_url'] as String?,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$RewardToJson(Reward instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'points_required': instance.pointsRequired,
  'discount_type': instance.discountType,
  'discount_value': instance.discountValue,
  'max_discount': instance.maxDiscount,
  'min_order_amount': instance.minOrderAmount,
  'valid_until': instance.validUntil?.toIso8601String(),
  'usage_limit': instance.usageLimit,
  'times_used': instance.timesUsed,
  'category': instance.category,
  'image_url': instance.imageUrl,
  'is_active': instance.isActive,
};

LoyaltyStatus _$LoyaltyStatusFromJson(Map<String, dynamic> json) =>
    LoyaltyStatus(
      currentTier: LoyaltyTier.fromJson(
        json['current_tier'] as Map<String, dynamic>,
      ),
      nextTier: json['next_tier'] == null
          ? null
          : LoyaltyTier.fromJson(json['next_tier'] as Map<String, dynamic>),
      pointsToNextTier: (json['points_to_next_tier'] as num?)?.toInt(),
      points: LoyaltyPoints.fromJson(json['points'] as Map<String, dynamic>),
      memberSince: DateTime.parse(json['member_since'] as String),
      tierExpiresAt: json['tier_expires_at'] == null
          ? null
          : DateTime.parse(json['tier_expires_at'] as String),
    );

Map<String, dynamic> _$LoyaltyStatusToJson(LoyaltyStatus instance) =>
    <String, dynamic>{
      'current_tier': instance.currentTier,
      'next_tier': instance.nextTier,
      'points_to_next_tier': instance.pointsToNextTier,
      'points': instance.points,
      'member_since': instance.memberSince.toIso8601String(),
      'tier_expires_at': instance.tierExpiresAt?.toIso8601String(),
    };
