import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:go_router/go_router.dart';
import '../models/chat/message.dart' as chat_models;
import '../models/chat/conversation.dart';

class ChatNotificationService {
  static final ChatNotificationService _instance = ChatNotificationService._internal();
  factory ChatNotificationService() => _instance;
  ChatNotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  
  GoRouter? _router;
  String? _currentUserId; // Used for future user-specific notifications
  String? _activeConversationId;

  // Initialize notification service
  Future<void> initialize({
    required GoRouter router,
    required String userId,
  }) async {
    _router = router;
    _currentUserId = userId;

    await _initializeLocalNotifications();
    await _initializeFirebaseMessaging();
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleNotificationTap,
    );

    // Create notification channels
    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    // Chat messages channel
    final chatChannel = AndroidNotificationChannel(
      'chat_messages',
      'Chat Messages',
      description: 'Notifications for new chat messages',
      importance: Importance.high,
      sound: const RawResourceAndroidNotificationSound('chat_notification'),
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
    );

    // Group chat channel
    const groupChatChannel = AndroidNotificationChannel(
      'group_chat',
      'Group Messages',
      description: 'Notifications for group chat messages',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('group_notification'),
    );

    // Bulk messages channel
    const bulkChannel = AndroidNotificationChannel(
      'bulk_messages',
      'Promotional Messages',
      description: 'Notifications for promotional and bulk messages',
      importance: Importance.defaultImportance,
      sound: RawResourceAndroidNotificationSound('promo_notification'),
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(chatChannel);
    
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(groupChatChannel);
        
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(bulkChannel);
  }

  Future<void> _initializeFirebaseMessaging() async {
    // Request permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // Check if app was opened from a terminated state
      RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }
    }
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    final data = message.data;
    final messageType = data['type'];

    // Don't show notification if user is in the same conversation
    if (messageType == 'chat_message' && data['conversationId'] == _activeConversationId) {
      return;
    }

    _showLocalNotification(message);
  }

  // Handle notification tap
  void _handleNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!);
      _navigateToChat(data);
    }
  }

  // Handle message opened app
  void _handleMessageOpenedApp(RemoteMessage message) {
    _navigateToChat(message.data);
  }

  // Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final data = message.data;
    final messageType = data['type'];
    
    switch (messageType) {
      case 'chat_message':
        await _showChatMessageNotification(message);
        break;
      case 'bulk_message':
        await _showBulkMessageNotification(message);
        break;
      case 'typing_started':
        // Don't show notification for typing indicators
        break;
      case 'message_reaction':
        await _showReactionNotification(message);
        break;
      default:
        await _showGenericNotification(message);
    }
  }

  Future<void> _showChatMessageNotification(RemoteMessage message) async {
    final data = message.data;
    final conversationId = data['conversationId'];
    final senderName = data['senderName'];
    final messageContent = data['content'];
    final messageType = data['messageType'] ?? 'text';
    
    String displayContent = messageContent;
    String title = senderName;
    
    // Customize content based on message type
    switch (messageType) {
      case 'image':
        displayContent = '📷 Photo';
        break;
      case 'video':
        displayContent = '🎥 Video';
        break;
      case 'audio':
        displayContent = '🎵 Audio';
        break;
      case 'file':
        displayContent = '📄 File';
        break;
      case 'voice_note':
        displayContent = '🎤 Voice message';
        break;
      case 'location':
        displayContent = '📍 Location';
        break;
      case 'contact':
        displayContent = '👤 Contact';
        break;
    }

    final androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.message,
      styleInformation: BigTextStyleInformation(
        displayContent,
        contentTitle: title,
        summaryText: 'New message',
      ),
      actions: [
        AndroidNotificationAction(
          'reply',
          'Reply',
          inputs: [
            AndroidNotificationActionInput(
              label: 'Type a message...',
            ),
          ],
        ),
        AndroidNotificationAction(
          'mark_read',
          'Mark as read',
        ),
      ],
    );

    const iosDetails = DarwinNotificationDetails(
      categoryIdentifier: 'chat_message',
      threadIdentifier: 'chat',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      conversationId.hashCode,
      title,
      displayContent,
      details,
      payload: jsonEncode(data),
    );
  }

  Future<void> _showBulkMessageNotification(RemoteMessage message) async {
    final data = message.data;
    final merchantName = data['merchantName'];
    final messageContent = data['content'];
    
    final androidDetails = AndroidNotificationDetails(
      'bulk_messages',
      'Promotional Messages',
      channelDescription: 'Notifications for promotional and bulk messages',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      category: AndroidNotificationCategory.promo,
      styleInformation: BigTextStyleInformation(
        messageContent,
        contentTitle: merchantName,
        summaryText: 'Promotional message',
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      categoryIdentifier: 'bulk_message',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch,
      merchantName,
      messageContent,
      details,
      payload: jsonEncode(data),
    );
  }

  Future<void> _showReactionNotification(RemoteMessage message) async {
    final data = message.data;
    final userName = data['userName'];
    final emoji = data['emoji'];
    final messagePreview = data['messagePreview'];
    
    const androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.low,
      priority: Priority.low,
      category: AndroidNotificationCategory.social,
    );

    const iosDetails = DarwinNotificationDetails(
      categoryIdentifier: 'message_reaction',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch,
      '$userName reacted $emoji',
      messagePreview,
      details,
      payload: jsonEncode(data),
    );
  }

  Future<void> _showGenericNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  // Navigation handler
  void _navigateToChat(Map<String, dynamic> data) {
    final messageType = data['type'];
    
    switch (messageType) {
      case 'chat_message':
      case 'message_reaction':
        final conversationId = data['conversationId'];
        if (conversationId != null) {
          _router?.go('/customer/chat/$conversationId');
        }
        break;
      case 'bulk_message':
        final merchantId = data['merchantId'];
        if (merchantId != null) {
          _router?.go('/customer/merchant/$merchantId');
        }
        break;
      default:
        _router?.go('/customer/chat');
    }
  }

  // Set active conversation (to prevent notifications)
  void setActiveConversation(String? conversationId) {
    _activeConversationId = conversationId;
  }

  // Clear all notifications for a conversation
  Future<void> clearConversationNotifications(String conversationId) async {
    await _localNotifications.cancel(conversationId.hashCode);
  }

  // Clear all chat notifications
  Future<void> clearAllChatNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Show typing notification (optional, for very active chats)
  Future<void> showTypingNotification({
    required String conversationId,
    required String userName,
  }) async {
    // Only show if user is not in the conversation
    if (conversationId == _activeConversationId) return;

    const androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      timeoutAfter: 3000, // Auto-dismiss after 3 seconds
    );

    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      'typing_$conversationId'.hashCode,
      '$userName is typing...',
      '',
      details,
    );
  }

  // Hide typing notification
  Future<void> hideTypingNotification(String conversationId) async {
    await _localNotifications.cancel('typing_$conversationId'.hashCode);
  }

  // Message grouping for multiple messages from same conversation
  Future<void> showGroupedMessages({
    required String conversationId,
    required String senderName,
    required List<chat_models.Message> messages,
  }) async {
    final messageLines = messages
        .take(3)
        .map((msg) => msg.displayContent)
        .join('\n');
    
    final additionalCount = messages.length - 3;
    final body = additionalCount > 0
        ? '$messageLines\n... and $additionalCount more'
        : messageLines;

    final androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.message,
      styleInformation: InboxStyleInformation(
        [''],
        contentTitle: senderName,
        summaryText: '${messages.length} new messages',
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      categoryIdentifier: 'chat_message',
      threadIdentifier: 'chat',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      conversationId.hashCode,
      senderName,
      body,
      details,
      payload: jsonEncode({
        'type': 'chat_message',
        'conversationId': conversationId,
        'count': messages.length,
      }),
    );
  }
}

// Background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');
  
  // You can perform background tasks here like updating local database
  // But avoid heavy operations
}

// Notification action handler
class ChatNotificationActionHandler {
  static Future<void> handleAction(String action, Map<String, dynamic> data) async {
    switch (action) {
      case 'reply':
        // Handle quick reply
        final conversationId = data['conversationId'];
        final replyText = data['input'];
        if (conversationId != null && replyText != null) {
          // Send reply message
          // This would integrate with your ChatService
        }
        break;
      case 'mark_read':
        // Mark conversation as read
        final conversationId = data['conversationId'];
        if (conversationId != null) {
          // Mark as read in your ChatService
          await ChatNotificationService().clearConversationNotifications(conversationId);
        }
        break;
    }
  }
}