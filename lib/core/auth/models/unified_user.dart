import 'package:json_annotation/json_annotation.dart';
import 'user.dart';
import 'user_role.dart';

part 'unified_user.g.dart';

@JsonSerializable()
class BusinessInfo {
  @JsonKey(name: 'business_name')
  final String businessName;
  @JsonKey(name: 'business_type')
  final String businessType;
  final String description;
  final String address;
  final String phone;
  final String? website;
  @JsonKey(name: 'business_hours')
  final Map<String, DayHours>? businessHours;
  @JsonKey(name: 'tax_id')
  final String? taxId;
  @JsonKey(name: 'license_number')
  final String? licenseNumber;

  const BusinessInfo({
    required this.businessName,
    required this.businessType,
    required this.description,
    required this.address,
    required this.phone,
    this.website,
    this.businessHours,
    this.taxId,
    this.licenseNumber,
  });

  factory BusinessInfo.fromJson(Map<String, dynamic> json) =>
      _$BusinessInfoFromJson(json);

  Map<String, dynamic> toJson() => _$BusinessInfoToJson(this);
}

@JsonSerializable()
class DayHours {
  @JsonKey(name: 'is_open')
  final bool isOpen;
  @JsonKey(name: 'open_time')
  final String? openTime;
  @JsonKey(name: 'close_time')
  final String? closeTime;
  @JsonKey(name: 'is_24_hours')
  final bool is24Hours;

  const DayHours({
    required this.isOpen,
    this.openTime,
    this.closeTime,
    this.is24Hours = false,
  });

  factory DayHours.fromJson(Map<String, dynamic> json) =>
      _$DayHoursFromJson(json);

  Map<String, dynamic> toJson() => _$DayHoursToJson(this);
}

@JsonSerializable()
class UnifiedUser {
  final String id;
  final String email;
  @JsonKey(name: 'full_name')
  final String fullName;
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  @JsonKey(name: 'profile_picture')
  final String? profilePicture;
  @JsonKey(name: 'date_of_birth')
  final DateTime? dateOfBirth;
  final String? gender;
  final Address? address;
  final UserPreferences preferences;
  @JsonKey(name: 'notification_settings')
  final NotificationSettings notificationSettings;
  @JsonKey(name: 'is_verified')
  final bool isVerified;
  @JsonKey(fromJson: _roleFromJson, toJson: _roleToJson)
  final UserRole role;
  @JsonKey(name: 'business_info')
  final BusinessInfo? businessInfo;
  @JsonKey(name: 'business_status')
  final String? businessStatus;
  @JsonKey(name: 'verification_documents')
  final List<String>? verificationDocuments;
  @JsonKey(name: 'subscription_plan')
  final String? subscriptionPlan;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const UnifiedUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.profilePicture,
    this.dateOfBirth,
    this.gender,
    this.address,
    this.preferences = const UserPreferences(),
    this.notificationSettings = const NotificationSettings(),
    this.isVerified = false,
    this.role = UserRole.customer,
    this.businessInfo,
    this.businessStatus,
    this.verificationDocuments,
    this.subscriptionPlan,
    required this.createdAt,
    required this.updatedAt,
  });

  static UserRole _roleFromJson(String role) => UserRole.fromString(role);
  static String _roleToJson(UserRole role) => role.value;

  factory UnifiedUser.fromJson(Map<String, dynamic> json) =>
      _$UnifiedUserFromJson(json);

  Map<String, dynamic> toJson() => _$UnifiedUserToJson(this);

  bool get isCustomer => role.isCustomer;
  bool get isMerchant => role.isMerchant;

  UnifiedUser copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? profilePicture,
    DateTime? dateOfBirth,
    String? gender,
    Address? address,
    UserPreferences? preferences,
    NotificationSettings? notificationSettings,
    bool? isVerified,
    UserRole? role,
    BusinessInfo? businessInfo,
    String? businessStatus,
    List<String>? verificationDocuments,
    String? subscriptionPlan,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UnifiedUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePicture: profilePicture ?? this.profilePicture,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      preferences: preferences ?? this.preferences,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      isVerified: isVerified ?? this.isVerified,
      role: role ?? this.role,
      businessInfo: businessInfo ?? this.businessInfo,
      businessStatus: businessStatus ?? this.businessStatus,
      verificationDocuments: verificationDocuments ?? this.verificationDocuments,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}