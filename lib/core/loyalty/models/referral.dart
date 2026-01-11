import 'package:json_annotation/json_annotation.dart';

part 'referral.g.dart';

@JsonSerializable()
class ReferralCode {
  final String code;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'uses_count')
  final int usesCount;
  @JsonKey(name: 'max_uses')
  final int? maxUses;
  @JsonKey(name: 'reward_points')
  final int rewardPoints;
  @JsonKey(name: 'referee_reward_points')
  final int refereeRewardPoints;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const ReferralCode({
    required this.code,
    required this.userId,
    required this.usesCount,
    this.maxUses,
    required this.rewardPoints,
    required this.refereeRewardPoints,
    this.isActive = true,
    this.expiresAt,
    required this.createdAt,
  });

  factory ReferralCode.fromJson(Map<String, dynamic> json) =>
      _$ReferralCodeFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralCodeToJson(this);

  bool get canBeUsed =>
      isActive &&
      (maxUses == null || usesCount < maxUses!) &&
      (expiresAt == null || DateTime.now().isBefore(expiresAt!));

  int get remainingUses => maxUses != null ? maxUses! - usesCount : -1;
}

@JsonSerializable()
class Referral {
  final String id;
  @JsonKey(name: 'referrer_id')
  final String referrerId;
  @JsonKey(name: 'referee_id')
  final String refereeId;
  @JsonKey(name: 'referral_code')
  final String referralCode;
  final String status;
  @JsonKey(name: 'referrer_points')
  final int referrerPoints;
  @JsonKey(name: 'referee_points')
  final int refereePoints;
  @JsonKey(name: 'conversion_event')
  final String? conversionEvent;
  @JsonKey(name: 'converted_at')
  final DateTime? convertedAt;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'referrer_name')
  final String? referrerName;
  @JsonKey(name: 'referee_name')
  final String? refereeName;

  const Referral({
    required this.id,
    required this.referrerId,
    required this.refereeId,
    required this.referralCode,
    required this.status,
    required this.referrerPoints,
    required this.refereePoints,
    this.conversionEvent,
    this.convertedAt,
    required this.createdAt,
    this.referrerName,
    this.refereeName,
  });

  factory Referral.fromJson(Map<String, dynamic> json) =>
      _$ReferralFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralToJson(this);

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isExpired => status == 'expired';
}

@JsonSerializable()
class ReferralStats {
  @JsonKey(name: 'total_referrals')
  final int totalReferrals;
  @JsonKey(name: 'successful_referrals')
  final int successfulReferrals;
  @JsonKey(name: 'pending_referrals')
  final int pendingReferrals;
  @JsonKey(name: 'total_points_earned')
  final int totalPointsEarned;
  @JsonKey(name: 'this_month_referrals')
  final int thisMonthReferrals;
  @JsonKey(name: 'conversion_rate')
  final double conversionRate;

  const ReferralStats({
    required this.totalReferrals,
    required this.successfulReferrals,
    required this.pendingReferrals,
    required this.totalPointsEarned,
    required this.thisMonthReferrals,
    required this.conversionRate,
  });

  factory ReferralStats.fromJson(Map<String, dynamic> json) =>
      _$ReferralStatsFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralStatsToJson(this);
}

@JsonSerializable()
class ReferralLeaderboard {
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'user_name')
  final String userName;
  @JsonKey(name: 'profile_picture')
  final String? profilePicture;
  @JsonKey(name: 'referral_count')
  final int referralCount;
  @JsonKey(name: 'points_earned')
  final int pointsEarned;
  final int rank;

  const ReferralLeaderboard({
    required this.userId,
    required this.userName,
    this.profilePicture,
    required this.referralCount,
    required this.pointsEarned,
    required this.rank,
  });

  factory ReferralLeaderboard.fromJson(Map<String, dynamic> json) =>
      _$ReferralLeaderboardFromJson(json);

  Map<String, dynamic> toJson() => _$ReferralLeaderboardToJson(this);
}