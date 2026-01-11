// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unified_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BusinessInfo _$BusinessInfoFromJson(Map<String, dynamic> json) => BusinessInfo(
  businessName: json['business_name'] as String,
  businessType: json['business_type'] as String,
  description: json['description'] as String,
  address: json['address'] as String,
  phone: json['phone'] as String,
  website: json['website'] as String?,
  businessHours: (json['business_hours'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, DayHours.fromJson(e as Map<String, dynamic>)),
  ),
  taxId: json['tax_id'] as String?,
  licenseNumber: json['license_number'] as String?,
);

Map<String, dynamic> _$BusinessInfoToJson(BusinessInfo instance) =>
    <String, dynamic>{
      'business_name': instance.businessName,
      'business_type': instance.businessType,
      'description': instance.description,
      'address': instance.address,
      'phone': instance.phone,
      'website': instance.website,
      'business_hours': instance.businessHours,
      'tax_id': instance.taxId,
      'license_number': instance.licenseNumber,
    };

DayHours _$DayHoursFromJson(Map<String, dynamic> json) => DayHours(
  isOpen: json['is_open'] as bool,
  openTime: json['open_time'] as String?,
  closeTime: json['close_time'] as String?,
  is24Hours: json['is_24_hours'] as bool? ?? false,
);

Map<String, dynamic> _$DayHoursToJson(DayHours instance) => <String, dynamic>{
  'is_open': instance.isOpen,
  'open_time': instance.openTime,
  'close_time': instance.closeTime,
  'is_24_hours': instance.is24Hours,
};

UnifiedUser _$UnifiedUserFromJson(Map<String, dynamic> json) => UnifiedUser(
  id: json['id'] as String,
  email: json['email'] as String,
  fullName: json['full_name'] as String,
  phoneNumber: json['phone_number'] as String?,
  profilePicture: json['profile_picture'] as String?,
  dateOfBirth: json['date_of_birth'] == null
      ? null
      : DateTime.parse(json['date_of_birth'] as String),
  gender: json['gender'] as String?,
  address: json['address'] == null
      ? null
      : Address.fromJson(json['address'] as Map<String, dynamic>),
  preferences: json['preferences'] == null
      ? const UserPreferences()
      : UserPreferences.fromJson(json['preferences'] as Map<String, dynamic>),
  notificationSettings: json['notification_settings'] == null
      ? const NotificationSettings()
      : NotificationSettings.fromJson(
          json['notification_settings'] as Map<String, dynamic>,
        ),
  isVerified: json['is_verified'] as bool? ?? false,
  role: json['role'] == null
      ? UserRole.customer
      : UnifiedUser._roleFromJson(json['role'] as String),
  businessInfo: json['business_info'] == null
      ? null
      : BusinessInfo.fromJson(json['business_info'] as Map<String, dynamic>),
  businessStatus: json['business_status'] as String?,
  verificationDocuments: (json['verification_documents'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  subscriptionPlan: json['subscription_plan'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$UnifiedUserToJson(UnifiedUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'full_name': instance.fullName,
      'phone_number': instance.phoneNumber,
      'profile_picture': instance.profilePicture,
      'date_of_birth': instance.dateOfBirth?.toIso8601String(),
      'gender': instance.gender,
      'address': instance.address,
      'preferences': instance.preferences,
      'notification_settings': instance.notificationSettings,
      'is_verified': instance.isVerified,
      'role': UnifiedUser._roleToJson(instance.role),
      'business_info': instance.businessInfo,
      'business_status': instance.businessStatus,
      'verification_documents': instance.verificationDocuments,
      'subscription_plan': instance.subscriptionPlan,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
