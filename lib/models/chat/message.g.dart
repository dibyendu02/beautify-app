// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageStatusUpdate _$MessageStatusUpdateFromJson(Map<String, dynamic> json) =>
    MessageStatusUpdate(
      messageId: json['messageId'] as String,
      status: $enumDecode(_$MessageStatusEnumMap, json['status']),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$MessageStatusUpdateToJson(
  MessageStatusUpdate instance,
) => <String, dynamic>{
  'messageId': instance.messageId,
  'status': _$MessageStatusEnumMap[instance.status]!,
  'timestamp': instance.timestamp.toIso8601String(),
};

const _$MessageStatusEnumMap = {
  MessageStatus.sending: 'sending',
  MessageStatus.sent: 'sent',
  MessageStatus.delivered: 'delivered',
  MessageStatus.read: 'read',
  MessageStatus.failed: 'failed',
};

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
  id: json['id'] as String,
  conversationId: json['conversationId'] as String,
  senderId: json['senderId'] as String,
  senderName: json['senderName'] as String,
  senderAvatar: json['senderAvatar'] as String?,
  content: json['content'] as String,
  type:
      $enumDecodeNullable(_$MessageTypeEnumMap, json['type']) ??
      MessageType.text,
  status:
      $enumDecodeNullable(_$MessageStatusEnumMap, json['status']) ??
      MessageStatus.sent,
  timestamp: DateTime.parse(json['timestamp'] as String),
  editedAt: json['editedAt'] == null
      ? null
      : DateTime.parse(json['editedAt'] as String),
  isDeleted: json['isDeleted'] as bool? ?? false,
  replyToId: json['replyToId'] as String?,
  replyToMessage: json['replyToMessage'] == null
      ? null
      : Message.fromJson(json['replyToMessage'] as Map<String, dynamic>),
  reactions:
      (json['reactions'] as List<dynamic>?)
          ?.map((e) => MessageReaction.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  metadata: json['metadata'] as Map<String, dynamic>?,
  isEncrypted: json['isEncrypted'] as bool? ?? false,
);

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'id': instance.id,
  'conversationId': instance.conversationId,
  'senderId': instance.senderId,
  'senderName': instance.senderName,
  'senderAvatar': instance.senderAvatar,
  'content': instance.content,
  'type': _$MessageTypeEnumMap[instance.type]!,
  'status': _$MessageStatusEnumMap[instance.status]!,
  'timestamp': instance.timestamp.toIso8601String(),
  'editedAt': instance.editedAt?.toIso8601String(),
  'isDeleted': instance.isDeleted,
  'replyToId': instance.replyToId,
  'replyToMessage': instance.replyToMessage,
  'reactions': instance.reactions,
  'metadata': instance.metadata,
  'isEncrypted': instance.isEncrypted,
};

const _$MessageTypeEnumMap = {
  MessageType.text: 'text',
  MessageType.image: 'image',
  MessageType.video: 'video',
  MessageType.audio: 'audio',
  MessageType.file: 'file',
  MessageType.location: 'location',
  MessageType.contact: 'contact',
  MessageType.sticker: 'sticker',
  MessageType.voice_note: 'voice_note',
  MessageType.system: 'system',
};

MessageReaction _$MessageReactionFromJson(Map<String, dynamic> json) =>
    MessageReaction(
      id: json['id'] as String,
      messageId: json['messageId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      emoji: json['emoji'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$MessageReactionToJson(MessageReaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messageId': instance.messageId,
      'userId': instance.userId,
      'userName': instance.userName,
      'emoji': instance.emoji,
      'timestamp': instance.timestamp.toIso8601String(),
    };

MessageDeliveryStatus _$MessageDeliveryStatusFromJson(
  Map<String, dynamic> json,
) => MessageDeliveryStatus(
  messageId: json['messageId'] as String,
  userId: json['userId'] as String,
  status: $enumDecode(_$MessageStatusEnumMap, json['status']),
  timestamp: DateTime.parse(json['timestamp'] as String),
);

Map<String, dynamic> _$MessageDeliveryStatusToJson(
  MessageDeliveryStatus instance,
) => <String, dynamic>{
  'messageId': instance.messageId,
  'userId': instance.userId,
  'status': _$MessageStatusEnumMap[instance.status]!,
  'timestamp': instance.timestamp.toIso8601String(),
};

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
