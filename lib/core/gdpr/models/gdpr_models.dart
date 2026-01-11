import 'package:json_annotation/json_annotation.dart';

part 'gdpr_models.g.dart';

/// GDPR consent status
enum ConsentStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('given')
  given,
  @JsonValue('withdrawn')
  withdrawn,
  @JsonValue('expired')
  expired,
}

/// Types of data processing purposes
enum ProcessingPurpose {
  @JsonValue('essential')
  essential,
  @JsonValue('analytics')
  analytics,
  @JsonValue('marketing')
  marketing,
  @JsonValue('personalization')
  personalization,
  @JsonValue('communication')
  communication,
  @JsonValue('location')
  location,
  @JsonValue('social_media')
  socialMedia,
}

/// Data request types
enum DataRequestType {
  @JsonValue('access')
  access,
  @JsonValue('rectification')
  rectification,
  @JsonValue('erasure')
  erasure,
  @JsonValue('portability')
  portability,
  @JsonValue('restriction')
  restriction,
  @JsonValue('objection')
  objection,
}

/// Data request status
enum DataRequestStatus {
  @JsonValue('submitted')
  submitted,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('rejected')
  rejected,
  @JsonValue('cancelled')
  cancelled,
}

/// GDPR consent record
@JsonSerializable()
class GdprConsent {
  final String id;
  final String userId;
  final ProcessingPurpose purpose;
  final ConsentStatus status;
  final DateTime givenAt;
  final DateTime? withdrawnAt;
  final DateTime? expiresAt;
  final String version;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GdprConsent({
    required this.id,
    required this.userId,
    required this.purpose,
    required this.status,
    required this.givenAt,
    this.withdrawnAt,
    this.expiresAt,
    required this.version,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GdprConsent.fromJson(Map<String, dynamic> json) =>
      _$GdprConsentFromJson(json);

  Map<String, dynamic> toJson() => _$GdprConsentToJson(this);

  bool get isActive => status == ConsentStatus.given && 
      (expiresAt == null || expiresAt!.isAfter(DateTime.now()));
}

/// Consent request model
@JsonSerializable()
class ConsentRequest {
  final List<ProcessingPurpose> purposes;
  final String version;
  final Map<String, dynamic>? metadata;

  const ConsentRequest({
    required this.purposes,
    required this.version,
    this.metadata,
  });

  factory ConsentRequest.fromJson(Map<String, dynamic> json) =>
      _$ConsentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentRequestToJson(this);
}

/// Data request model
@JsonSerializable()
class DataRequest {
  final String id;
  final String userId;
  final DataRequestType type;
  final DataRequestStatus status;
  final String? description;
  final Map<String, dynamic>? data;
  final String? filePath;
  final DateTime submittedAt;
  final DateTime? completedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DataRequest({
    required this.id,
    required this.userId,
    required this.type,
    required this.status,
    this.description,
    this.data,
    this.filePath,
    required this.submittedAt,
    this.completedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DataRequest.fromJson(Map<String, dynamic> json) =>
      _$DataRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DataRequestToJson(this);
}

/// Data request submission model
@JsonSerializable()
class DataRequestSubmission {
  final DataRequestType type;
  final String? description;
  final Map<String, dynamic>? data;

  const DataRequestSubmission({
    required this.type,
    this.description,
    this.data,
  });

  factory DataRequestSubmission.fromJson(Map<String, dynamic> json) =>
      _$DataRequestSubmissionFromJson(json);

  Map<String, dynamic> toJson() => _$DataRequestSubmissionToJson(this);
}

/// Privacy settings model
@JsonSerializable()
class PrivacySettings {
  final String userId;
  final bool emailMarketing;
  final bool smsMarketing;
  final bool pushNotifications;
  final bool dataProcessingAnalytics;
  final bool dataProcessingPersonalization;
  final bool locationTracking;
  final bool socialMediaIntegration;
  final DateTime updatedAt;

  const PrivacySettings({
    required this.userId,
    this.emailMarketing = false,
    this.smsMarketing = false,
    this.pushNotifications = true,
    this.dataProcessingAnalytics = false,
    this.dataProcessingPersonalization = false,
    this.locationTracking = false,
    this.socialMediaIntegration = false,
    required this.updatedAt,
  });

  factory PrivacySettings.fromJson(Map<String, dynamic> json) =>
      _$PrivacySettingsFromJson(json);

  Map<String, dynamic> toJson() => _$PrivacySettingsToJson(this);

  PrivacySettings copyWith({
    String? userId,
    bool? emailMarketing,
    bool? smsMarketing,
    bool? pushNotifications,
    bool? dataProcessingAnalytics,
    bool? dataProcessingPersonalization,
    bool? locationTracking,
    bool? socialMediaIntegration,
    DateTime? updatedAt,
  }) {
    return PrivacySettings(
      userId: userId ?? this.userId,
      emailMarketing: emailMarketing ?? this.emailMarketing,
      smsMarketing: smsMarketing ?? this.smsMarketing,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      dataProcessingAnalytics: dataProcessingAnalytics ?? this.dataProcessingAnalytics,
      dataProcessingPersonalization: dataProcessingPersonalization ?? this.dataProcessingPersonalization,
      locationTracking: locationTracking ?? this.locationTracking,
      socialMediaIntegration: socialMediaIntegration ?? this.socialMediaIntegration,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Cookie consent model
@JsonSerializable()
class CookieConsent {
  final bool essential;
  final bool analytics;
  final bool marketing;
  final bool functional;
  final DateTime timestamp;

  const CookieConsent({
    this.essential = true,
    this.analytics = false,
    this.marketing = false,
    this.functional = false,
    required this.timestamp,
  });

  factory CookieConsent.fromJson(Map<String, dynamic> json) =>
      _$CookieConsentFromJson(json);

  Map<String, dynamic> toJson() => _$CookieConsentToJson(this);

  CookieConsent copyWith({
    bool? essential,
    bool? analytics,
    bool? marketing,
    bool? functional,
    DateTime? timestamp,
  }) {
    return CookieConsent(
      essential: essential ?? this.essential,
      analytics: analytics ?? this.analytics,
      marketing: marketing ?? this.marketing,
      functional: functional ?? this.functional,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

/// Privacy policy model
@JsonSerializable()
class PrivacyPolicy {
  final String id;
  final String version;
  final String title;
  final String content;
  final DateTime effectiveDate;
  final DateTime? expiryDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PrivacyPolicy({
    required this.id,
    required this.version,
    required this.title,
    required this.content,
    required this.effectiveDate,
    this.expiryDate,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PrivacyPolicy.fromJson(Map<String, dynamic> json) =>
      _$PrivacyPolicyFromJson(json);

  Map<String, dynamic> toJson() => _$PrivacyPolicyToJson(this);
}

/// Account deletion request model
@JsonSerializable()
class AccountDeletionRequest {
  final String id;
  final String userId;
  final String reason;
  final String? feedback;
  final DataRequestStatus status;
  final DateTime submittedAt;
  final DateTime? scheduledAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AccountDeletionRequest({
    required this.id,
    required this.userId,
    required this.reason,
    this.feedback,
    required this.status,
    required this.submittedAt,
    this.scheduledAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AccountDeletionRequest.fromJson(Map<String, dynamic> json) =>
      _$AccountDeletionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AccountDeletionRequestToJson(this);
}