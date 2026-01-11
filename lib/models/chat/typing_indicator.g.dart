// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'typing_indicator.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TypingIndicator _$TypingIndicatorFromJson(Map<String, dynamic> json) =>
    TypingIndicator(
      conversationId: json['conversationId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      isTyping: json['isTyping'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$TypingIndicatorToJson(TypingIndicator instance) =>
    <String, dynamic>{
      'conversationId': instance.conversationId,
      'userId': instance.userId,
      'userName': instance.userName,
      'isTyping': instance.isTyping,
      'timestamp': instance.timestamp.toIso8601String(),
    };

MessageStatusUpdate _$MessageStatusUpdateFromJson(Map<String, dynamic> json) =>
    MessageStatusUpdate(
      messageId: json['messageId'] as String,
      conversationId: json['conversationId'] as String,
      status: $enumDecode(_$MessageStatusEnumMap, json['status']),
      timestamp: DateTime.parse(json['timestamp'] as String),
      userId: json['userId'] as String?,
    );

Map<String, dynamic> _$MessageStatusUpdateToJson(
  MessageStatusUpdate instance,
) => <String, dynamic>{
  'messageId': instance.messageId,
  'conversationId': instance.conversationId,
  'status': _$MessageStatusEnumMap[instance.status]!,
  'timestamp': instance.timestamp.toIso8601String(),
  'userId': instance.userId,
};

const _$MessageStatusEnumMap = {
  MessageStatus.sending: 'sending',
  MessageStatus.sent: 'sent',
  MessageStatus.delivered: 'delivered',
  MessageStatus.read: 'read',
  MessageStatus.failed: 'failed',
};

MessageReaction _$MessageReactionFromJson(Map<String, dynamic> json) =>
    MessageReaction(
      messageId: json['messageId'] as String,
      conversationId: json['conversationId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      emoji: json['emoji'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRemoved: json['isRemoved'] as bool? ?? false,
    );

Map<String, dynamic> _$MessageReactionToJson(MessageReaction instance) =>
    <String, dynamic>{
      'messageId': instance.messageId,
      'conversationId': instance.conversationId,
      'userId': instance.userId,
      'userName': instance.userName,
      'emoji': instance.emoji,
      'timestamp': instance.timestamp.toIso8601String(),
      'isRemoved': instance.isRemoved,
    };
