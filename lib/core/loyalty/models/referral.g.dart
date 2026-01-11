// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referral.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReferralCode _$ReferralCodeFromJson(Map<String, dynamic> json) => ReferralCode(
  code: json['code'] as String,
  userId: json['user_id'] as String,
  usesCount: (json['uses_count'] as num).toInt(),
  maxUses: (json['max_uses'] as num?)?.toInt(),
  rewardPoints: (json['reward_points'] as num).toInt(),
  refereeRewardPoints: (json['referee_reward_points'] as num).toInt(),
  isActive: json['is_active'] as bool? ?? true,
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ReferralCodeToJson(ReferralCode instance) =>
    <String, dynamic>{
      'code': instance.code,
      'user_id': instance.userId,
      'uses_count': instance.usesCount,
      'max_uses': instance.maxUses,
      'reward_points': instance.rewardPoints,
      'referee_reward_points': instance.refereeRewardPoints,
      'is_active': instance.isActive,
      'expires_at': instance.expiresAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

Referral _$ReferralFromJson(Map<String, dynamic> json) => Referral(
  id: json['id'] as String,
  referrerId: json['referrer_id'] as String,
  refereeId: json['referee_id'] as String,
  referralCode: json['referral_code'] as String,
  status: json['status'] as String,
  referrerPoints: (json['referrer_points'] as num).toInt(),
  refereePoints: (json['referee_points'] as num).toInt(),
  conversionEvent: json['conversion_event'] as String?,
  convertedAt: json['converted_at'] == null
      ? null
      : DateTime.parse(json['converted_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
  referrerName: json['referrer_name'] as String?,
  refereeName: json['referee_name'] as String?,
);

Map<String, dynamic> _$ReferralToJson(Referral instance) => <String, dynamic>{
  'id': instance.id,
  'referrer_id': instance.referrerId,
  'referee_id': instance.refereeId,
  'referral_code': instance.referralCode,
  'status': instance.status,
  'referrer_points': instance.referrerPoints,
  'referee_points': instance.refereePoints,
  'conversion_event': instance.conversionEvent,
  'converted_at': instance.convertedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'referrer_name': instance.referrerName,
  'referee_name': instance.refereeName,
};

ReferralStats _$ReferralStatsFromJson(Map<String, dynamic> json) =>
    ReferralStats(
      totalReferrals: (json['total_referrals'] as num).toInt(),
      successfulReferrals: (json['successful_referrals'] as num).toInt(),
      pendingReferrals: (json['pending_referrals'] as num).toInt(),
      totalPointsEarned: (json['total_points_earned'] as num).toInt(),
      thisMonthReferrals: (json['this_month_referrals'] as num).toInt(),
      conversionRate: (json['conversion_rate'] as num).toDouble(),
    );

Map<String, dynamic> _$ReferralStatsToJson(ReferralStats instance) =>
    <String, dynamic>{
      'total_referrals': instance.totalReferrals,
      'successful_referrals': instance.successfulReferrals,
      'pending_referrals': instance.pendingReferrals,
      'total_points_earned': instance.totalPointsEarned,
      'this_month_referrals': instance.thisMonthReferrals,
      'conversion_rate': instance.conversionRate,
    };

ReferralLeaderboard _$ReferralLeaderboardFromJson(Map<String, dynamic> json) =>
    ReferralLeaderboard(
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      profilePicture: json['profile_picture'] as String?,
      referralCount: (json['referral_count'] as num).toInt(),
      pointsEarned: (json['points_earned'] as num).toInt(),
      rank: (json['rank'] as num).toInt(),
    );

Map<String, dynamic> _$ReferralLeaderboardToJson(
  ReferralLeaderboard instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'user_name': instance.userName,
  'profile_picture': instance.profilePicture,
  'referral_count': instance.referralCount,
  'points_earned': instance.pointsEarned,
  'rank': instance.rank,
};
