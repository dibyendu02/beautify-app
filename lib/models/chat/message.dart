import 'package:json_annotation/json_annotation.dart';

part 'message.g.dart';

enum MessageType {
  text,
  image,
  video,
  audio,
  file,
  location,
  contact,
  sticker,
  voice_note,
  system,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed,
}

@JsonSerializable()
class MessageStatusUpdate {
  final String messageId;
  final MessageStatus status;
  final DateTime timestamp;

  const MessageStatusUpdate({
    required this.messageId,
    required this.status,
    required this.timestamp,
  });

  factory MessageStatusUpdate.fromJson(Map<String, dynamic> json) =>
      _$MessageStatusUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$MessageStatusUpdateToJson(this);
}

@JsonSerializable()
class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime timestamp;
  final DateTime? editedAt;
  final bool isDeleted;
  final String? replyToId;
  final Message? replyToMessage;
  final List<MessageReaction> reactions;
  final Map<String, dynamic>? metadata;
  final bool isEncrypted;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.content,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    required this.timestamp,
    this.editedAt,
    this.isDeleted = false,
    this.replyToId,
    this.replyToMessage,
    this.reactions = const [],
    this.metadata,
    this.isEncrypted = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);
  Map<String, dynamic> toJson() => _$MessageToJson(this);

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? content,
    MessageType? type,
    MessageStatus? status,
    DateTime? timestamp,
    DateTime? editedAt,
    bool? isDeleted,
    String? replyToId,
    Message? replyToMessage,
    List<MessageReaction>? reactions,
    Map<String, dynamic>? metadata,
    bool? isEncrypted,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      content: content ?? this.content,
      type: type ?? this.type,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      editedAt: editedAt ?? this.editedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      replyToId: replyToId ?? this.replyToId,
      replyToMessage: replyToMessage ?? this.replyToMessage,
      reactions: reactions ?? this.reactions,
      metadata: metadata ?? this.metadata,
      isEncrypted: isEncrypted ?? this.isEncrypted,
    );
  }

  bool get isEdited => editedAt != null;
  bool get hasReactions => reactions.isNotEmpty;
  bool get isMedia => [MessageType.image, MessageType.video, MessageType.audio, MessageType.file].contains(type);
  
  String get displayContent {
    if (isDeleted) return 'This message was deleted';
    if (type == MessageType.image) return '📷 Image';
    if (type == MessageType.video) return '🎥 Video';
    if (type == MessageType.audio) return '🎵 Audio';
    if (type == MessageType.file) return '📄 File';
    if (type == MessageType.location) return '📍 Location';
    if (type == MessageType.contact) return '👤 Contact';
    if (type == MessageType.voice_note) return '🎤 Voice Note';
    return content;
  }
}

@JsonSerializable()
class MessageReaction {
  final String id;
  final String messageId;
  final String userId;
  final String userName;
  final String emoji;
  final DateTime timestamp;

  const MessageReaction({
    required this.id,
    required this.messageId,
    required this.userId,
    required this.userName,
    required this.emoji,
    required this.timestamp,
  });

  factory MessageReaction.fromJson(Map<String, dynamic> json) => _$MessageReactionFromJson(json);
  Map<String, dynamic> toJson() => _$MessageReactionToJson(this);
}

@JsonSerializable()
class MessageDeliveryStatus {
  final String messageId;
  final String userId;
  final MessageStatus status;
  final DateTime timestamp;

  const MessageDeliveryStatus({
    required this.messageId,
    required this.userId,
    required this.status,
    required this.timestamp,
  });

  factory MessageDeliveryStatus.fromJson(Map<String, dynamic> json) => _$MessageDeliveryStatusFromJson(json);
  Map<String, dynamic> toJson() => _$MessageDeliveryStatusToJson(this);
}

@JsonSerializable()
class TypingIndicator {
  final String conversationId;
  final String userId;
  final String userName;
  final bool isTyping;
  final DateTime timestamp;

  const TypingIndicator({
    required this.conversationId,
    required this.userId,
    required this.userName,
    required this.isTyping,
    required this.timestamp,
  });

  factory TypingIndicator.fromJson(Map<String, dynamic> json) => _$TypingIndicatorFromJson(json);
  Map<String, dynamic> toJson() => _$TypingIndicatorToJson(this);
}