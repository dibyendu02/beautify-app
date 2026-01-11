import 'package:json_annotation/json_annotation.dart';
import 'message.dart';

part 'conversation.g.dart';

@JsonSerializable()
class Conversation {
  final String id;
  final String customerId;
  final String customerName;
  final String? customerAvatar;
  final String merchantId;
  final String merchantName;
  final String? merchantAvatar;
  final Message? lastMessage;
  final DateTime lastActivity;
  final int unreadCount;
  final bool isOnline;
  final DateTime? lastSeen;
  final bool isArchived;
  final bool isBlocked;
  final String? bookingId;
  final String? serviceName;
  final Map<String, dynamic>? metadata;

  const Conversation({
    required this.id,
    required this.customerId,
    required this.customerName,
    this.customerAvatar,
    required this.merchantId,
    required this.merchantName,
    this.merchantAvatar,
    this.lastMessage,
    required this.lastActivity,
    this.unreadCount = 0,
    this.isOnline = false,
    this.lastSeen,
    this.isArchived = false,
    this.isBlocked = false,
    this.bookingId,
    this.serviceName,
    this.metadata,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => _$ConversationFromJson(json);
  Map<String, dynamic> toJson() => _$ConversationToJson(this);

  Conversation copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerAvatar,
    String? merchantId,
    String? merchantName,
    String? merchantAvatar,
    Message? lastMessage,
    DateTime? lastActivity,
    int? unreadCount,
    bool? isOnline,
    DateTime? lastSeen,
    bool? isArchived,
    bool? isBlocked,
    String? bookingId,
    String? serviceName,
    Map<String, dynamic>? metadata,
  }) {
    return Conversation(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerAvatar: customerAvatar ?? this.customerAvatar,
      merchantId: merchantId ?? this.merchantId,
      merchantName: merchantName ?? this.merchantName,
      merchantAvatar: merchantAvatar ?? this.merchantAvatar,
      lastMessage: lastMessage ?? this.lastMessage,
      lastActivity: lastActivity ?? this.lastActivity,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isArchived: isArchived ?? this.isArchived,
      isBlocked: isBlocked ?? this.isBlocked,
      bookingId: bookingId ?? this.bookingId,
      serviceName: serviceName ?? this.serviceName,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get hasUnreadMessages => unreadCount > 0;
  
  String getOtherUserName(String currentUserId) {
    return currentUserId == customerId ? merchantName : customerName;
  }
  
  String? getOtherUserAvatar(String currentUserId) {
    return currentUserId == customerId ? merchantAvatar : customerAvatar;
  }
  
  String getOtherUserId(String currentUserId) {
    return currentUserId == customerId ? merchantId : customerId;
  }
}