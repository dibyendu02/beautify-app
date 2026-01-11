import 'package:json_annotation/json_annotation.dart';

part 'typing_indicator.g.dart';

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

  factory TypingIndicator.fromJson(Map<String, dynamic> json) => 
      _$TypingIndicatorFromJson(json);
  
  Map<String, dynamic> toJson() => _$TypingIndicatorToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TypingIndicator &&
          runtimeType == other.runtimeType &&
          conversationId == other.conversationId &&
          userId == other.userId;

  @override
  int get hashCode => Object.hash(conversationId, userId);

  @override
  String toString() {
    return 'TypingIndicator(conversationId: $conversationId, userId: $userId, userName: $userName, isTyping: $isTyping)';
  }
}

@JsonSerializable()
class MessageStatusUpdate {
  final String messageId;
  final String conversationId;
  final MessageStatus status;
  final DateTime timestamp;
  final String? userId;

  const MessageStatusUpdate({
    required this.messageId,
    required this.conversationId,
    required this.status,
    required this.timestamp,
    this.userId,
  });

  factory MessageStatusUpdate.fromJson(Map<String, dynamic> json) => 
      _$MessageStatusUpdateFromJson(json);
  
  Map<String, dynamic> toJson() => _$MessageStatusUpdateToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageStatusUpdate &&
          runtimeType == other.runtimeType &&
          messageId == other.messageId;

  @override
  int get hashCode => messageId.hashCode;
}

@JsonSerializable()
class MessageReaction {
  final String messageId;
  final String conversationId;
  final String userId;
  final String userName;
  final String emoji;
  final DateTime timestamp;
  final bool isRemoved;

  const MessageReaction({
    required this.messageId,
    required this.conversationId,
    required this.userId,
    required this.userName,
    required this.emoji,
    required this.timestamp,
    this.isRemoved = false,
  });

  factory MessageReaction.fromJson(Map<String, dynamic> json) => 
      _$MessageReactionFromJson(json);
  
  Map<String, dynamic> toJson() => _$MessageReactionToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageReaction &&
          runtimeType == other.runtimeType &&
          messageId == other.messageId &&
          userId == other.userId &&
          emoji == other.emoji;

  @override
  int get hashCode => Object.hash(messageId, userId, emoji);
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed,
}