// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Conversation _$ConversationFromJson(Map<String, dynamic> json) => Conversation(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  customerName: json['customerName'] as String,
  customerAvatar: json['customerAvatar'] as String?,
  merchantId: json['merchantId'] as String,
  merchantName: json['merchantName'] as String,
  merchantAvatar: json['merchantAvatar'] as String?,
  lastMessage: json['lastMessage'] == null
      ? null
      : Message.fromJson(json['lastMessage'] as Map<String, dynamic>),
  lastActivity: DateTime.parse(json['lastActivity'] as String),
  unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
  isOnline: json['isOnline'] as bool? ?? false,
  lastSeen: json['lastSeen'] == null
      ? null
      : DateTime.parse(json['lastSeen'] as String),
  isArchived: json['isArchived'] as bool? ?? false,
  isBlocked: json['isBlocked'] as bool? ?? false,
  bookingId: json['bookingId'] as String?,
  serviceName: json['serviceName'] as String?,
  metadata: json['metadata'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$ConversationToJson(Conversation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customerId': instance.customerId,
      'customerName': instance.customerName,
      'customerAvatar': instance.customerAvatar,
      'merchantId': instance.merchantId,
      'merchantName': instance.merchantName,
      'merchantAvatar': instance.merchantAvatar,
      'lastMessage': instance.lastMessage,
      'lastActivity': instance.lastActivity.toIso8601String(),
      'unreadCount': instance.unreadCount,
      'isOnline': instance.isOnline,
      'lastSeen': instance.lastSeen?.toIso8601String(),
      'isArchived': instance.isArchived,
      'isBlocked': instance.isBlocked,
      'bookingId': instance.bookingId,
      'serviceName': instance.serviceName,
      'metadata': instance.metadata,
    };
