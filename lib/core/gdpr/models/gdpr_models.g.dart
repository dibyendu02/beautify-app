// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gdpr_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GdprConsent _$GdprConsentFromJson(Map<String, dynamic> json) => GdprConsent(
  id: json['id'] as String,
  userId: json['userId'] as String,
  purpose: $enumDecode(_$ProcessingPurposeEnumMap, json['purpose']),
  status: $enumDecode(_$ConsentStatusEnumMap, json['status']),
  givenAt: DateTime.parse(json['givenAt'] as String),
  withdrawnAt: json['withdrawnAt'] == null
      ? null
      : DateTime.parse(json['withdrawnAt'] as String),
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
  version: json['version'] as String,
  metadata: json['metadata'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$GdprConsentToJson(GdprConsent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'purpose': _$ProcessingPurposeEnumMap[instance.purpose]!,
      'status': _$ConsentStatusEnumMap[instance.status]!,
      'givenAt': instance.givenAt.toIso8601String(),
      'withdrawnAt': instance.withdrawnAt?.toIso8601String(),
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'version': instance.version,
      'metadata': instance.metadata,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$ProcessingPurposeEnumMap = {
  ProcessingPurpose.essential: 'essential',
  ProcessingPurpose.analytics: 'analytics',
  ProcessingPurpose.marketing: 'marketing',
  ProcessingPurpose.personalization: 'personalization',
  ProcessingPurpose.communication: 'communication',
  ProcessingPurpose.location: 'location',
  ProcessingPurpose.socialMedia: 'social_media',
};

const _$ConsentStatusEnumMap = {
  ConsentStatus.pending: 'pending',
  ConsentStatus.given: 'given',
  ConsentStatus.withdrawn: 'withdrawn',
  ConsentStatus.expired: 'expired',
};

ConsentRequest _$ConsentRequestFromJson(Map<String, dynamic> json) =>
    ConsentRequest(
      purposes: (json['purposes'] as List<dynamic>)
          .map((e) => $enumDecode(_$ProcessingPurposeEnumMap, e))
          .toList(),
      version: json['version'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ConsentRequestToJson(ConsentRequest instance) =>
    <String, dynamic>{
      'purposes': instance.purposes
          .map((e) => _$ProcessingPurposeEnumMap[e]!)
          .toList(),
      'version': instance.version,
      'metadata': instance.metadata,
    };

DataRequest _$DataRequestFromJson(Map<String, dynamic> json) => DataRequest(
  id: json['id'] as String,
  userId: json['userId'] as String,
  type: $enumDecode(_$DataRequestTypeEnumMap, json['type']),
  status: $enumDecode(_$DataRequestStatusEnumMap, json['status']),
  description: json['description'] as String?,
  data: json['data'] as Map<String, dynamic>?,
  filePath: json['filePath'] as String?,
  submittedAt: DateTime.parse(json['submittedAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  rejectionReason: json['rejectionReason'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$DataRequestToJson(DataRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'type': _$DataRequestTypeEnumMap[instance.type]!,
      'status': _$DataRequestStatusEnumMap[instance.status]!,
      'description': instance.description,
      'data': instance.data,
      'filePath': instance.filePath,
      'submittedAt': instance.submittedAt.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
      'rejectionReason': instance.rejectionReason,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$DataRequestTypeEnumMap = {
  DataRequestType.access: 'access',
  DataRequestType.rectification: 'rectification',
  DataRequestType.erasure: 'erasure',
  DataRequestType.portability: 'portability',
  DataRequestType.restriction: 'restriction',
  DataRequestType.objection: 'objection',
};

const _$DataRequestStatusEnumMap = {
  DataRequestStatus.submitted: 'submitted',
  DataRequestStatus.inProgress: 'in_progress',
  DataRequestStatus.completed: 'completed',
  DataRequestStatus.rejected: 'rejected',
  DataRequestStatus.cancelled: 'cancelled',
};

DataRequestSubmission _$DataRequestSubmissionFromJson(
  Map<String, dynamic> json,
) => DataRequestSubmission(
  type: $enumDecode(_$DataRequestTypeEnumMap, json['type']),
  description: json['description'] as String?,
  data: json['data'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$DataRequestSubmissionToJson(
  DataRequestSubmission instance,
) => <String, dynamic>{
  'type': _$DataRequestTypeEnumMap[instance.type]!,
  'description': instance.description,
  'data': instance.data,
};

PrivacySettings _$PrivacySettingsFromJson(Map<String, dynamic> json) =>
    PrivacySettings(
      userId: json['userId'] as String,
      emailMarketing: json['emailMarketing'] as bool? ?? false,
      smsMarketing: json['smsMarketing'] as bool? ?? false,
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      dataProcessingAnalytics:
          json['dataProcessingAnalytics'] as bool? ?? false,
      dataProcessingPersonalization:
          json['dataProcessingPersonalization'] as bool? ?? false,
      locationTracking: json['locationTracking'] as bool? ?? false,
      socialMediaIntegration: json['socialMediaIntegration'] as bool? ?? false,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$PrivacySettingsToJson(PrivacySettings instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'emailMarketing': instance.emailMarketing,
      'smsMarketing': instance.smsMarketing,
      'pushNotifications': instance.pushNotifications,
      'dataProcessingAnalytics': instance.dataProcessingAnalytics,
      'dataProcessingPersonalization': instance.dataProcessingPersonalization,
      'locationTracking': instance.locationTracking,
      'socialMediaIntegration': instance.socialMediaIntegration,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

CookieConsent _$CookieConsentFromJson(Map<String, dynamic> json) =>
    CookieConsent(
      essential: json['essential'] as bool? ?? true,
      analytics: json['analytics'] as bool? ?? false,
      marketing: json['marketing'] as bool? ?? false,
      functional: json['functional'] as bool? ?? false,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$CookieConsentToJson(CookieConsent instance) =>
    <String, dynamic>{
      'essential': instance.essential,
      'analytics': instance.analytics,
      'marketing': instance.marketing,
      'functional': instance.functional,
      'timestamp': instance.timestamp.toIso8601String(),
    };

PrivacyPolicy _$PrivacyPolicyFromJson(Map<String, dynamic> json) =>
    PrivacyPolicy(
      id: json['id'] as String,
      version: json['version'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      effectiveDate: DateTime.parse(json['effectiveDate'] as String),
      expiryDate: json['expiryDate'] == null
          ? null
          : DateTime.parse(json['expiryDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$PrivacyPolicyToJson(PrivacyPolicy instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'title': instance.title,
      'content': instance.content,
      'effectiveDate': instance.effectiveDate.toIso8601String(),
      'expiryDate': instance.expiryDate?.toIso8601String(),
      'isActive': instance.isActive,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

AccountDeletionRequest _$AccountDeletionRequestFromJson(
  Map<String, dynamic> json,
) => AccountDeletionRequest(
  id: json['id'] as String,
  userId: json['userId'] as String,
  reason: json['reason'] as String,
  feedback: json['feedback'] as String?,
  status: $enumDecode(_$DataRequestStatusEnumMap, json['status']),
  submittedAt: DateTime.parse(json['submittedAt'] as String),
  scheduledAt: json['scheduledAt'] == null
      ? null
      : DateTime.parse(json['scheduledAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$AccountDeletionRequestToJson(
  AccountDeletionRequest instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'reason': instance.reason,
  'feedback': instance.feedback,
  'status': _$DataRequestStatusEnumMap[instance.status]!,
  'submittedAt': instance.submittedAt.toIso8601String(),
  'scheduledAt': instance.scheduledAt?.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
