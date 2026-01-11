import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../api/api_client.dart';
import '../exceptions/api_exceptions.dart';

class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final ApiClient _apiClient;

  PushNotificationService(
    this._firebaseMessaging,
    this._localNotifications,
    this._apiClient,
  );

  /// Initialize push notifications
  Future<void> initialize() async {
    // Request permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Initialize local notifications
      await _initializeLocalNotifications();

      // Get and store FCM token
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _sendTokenToServer(token);
      }

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen(_sendTokenToServer);

      // Set up message handlers
      _setupMessageHandlers();
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleNotificationTap,
    );

    // Create notification channels for Android
    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    const List<AndroidNotificationChannel> channels = [
      AndroidNotificationChannel(
        'booking_reminders',
        'Booking Reminders',
        description: 'Notifications about upcoming appointments',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        'booking_updates',
        'Booking Updates',
        description: 'Updates about your bookings',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        'promotions',
        'Promotions & Offers',
        description: 'Special offers and promotions',
        importance: Importance.defaultImportance,
      ),
      AndroidNotificationChannel(
        'messages',
        'Messages',
        description: 'New messages from merchants',
        importance: Importance.high,
      ),
    ];

    for (final channel in channels) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  void _setupMessageHandlers() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // Check if app was opened from a terminated state via notification
    _firebaseMessaging.getInitialMessage().then((message) {
      if (message != null) {
        _handleBackgroundMessage(message);
      }
    });
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    // Show local notification when app is in foreground
    await _showLocalNotification(message);
  }

  void _handleBackgroundMessage(RemoteMessage message) {
    // Navigate to appropriate screen based on notification data
    _navigateBasedOnNotification(message.data);
  }

  void _handleNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!);
      _navigateBasedOnNotification(data);
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final channelId = _getChannelId(message.data['type']);
    
    final androidDetails = AndroidNotificationDetails(
      channelId,
      _getChannelName(channelId),
      channelDescription: _getChannelDescription(channelId),
      importance: Importance.high,
      priority: Priority.high,
      color: const Color(0xFF8B5FBF),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecond,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  String _getChannelId(String? type) {
    switch (type) {
      case 'booking_reminder':
      case 'appointment_reminder':
        return 'booking_reminders';
      case 'booking_confirmed':
      case 'booking_cancelled':
      case 'booking_rescheduled':
        return 'booking_updates';
      case 'promotion':
      case 'offer':
        return 'promotions';
      case 'new_message':
      case 'message':
        return 'messages';
      default:
        return 'booking_updates';
    }
  }

  String _getChannelName(String channelId) {
    switch (channelId) {
      case 'booking_reminders':
        return 'Booking Reminders';
      case 'booking_updates':
        return 'Booking Updates';
      case 'promotions':
        return 'Promotions & Offers';
      case 'messages':
        return 'Messages';
      default:
        return 'Notifications';
    }
  }

  String _getChannelDescription(String channelId) {
    switch (channelId) {
      case 'booking_reminders':
        return 'Notifications about upcoming appointments';
      case 'booking_updates':
        return 'Updates about your bookings';
      case 'promotions':
        return 'Special offers and promotions';
      case 'messages':
        return 'New messages from merchants';
      default:
        return 'General notifications';
    }
  }

  void _navigateBasedOnNotification(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    final id = data['id'] as String?;

    if (id == null) return;

    switch (type) {
      case 'booking_reminder':
      case 'booking_confirmed':
      case 'booking_cancelled':
      case 'booking_rescheduled':
        // Navigate to booking details
        GoRouter.of(navigatorKey.currentContext!).go('/bookings/$id');
        break;
      case 'new_message':
      case 'message':
        // Navigate to chat
        GoRouter.of(navigatorKey.currentContext!).go('/chat/$id');
        break;
      case 'promotion':
      case 'offer':
        // Navigate to service or salon
        final salonId = data['salon_id'] as String?;
        if (salonId != null) {
          GoRouter.of(navigatorKey.currentContext!).go('/salon/$salonId');
        }
        break;
    }
  }

  Future<void> _sendTokenToServer(String token) async {
    try {
      await _apiClient.post('/notifications/register-token', data: {
        'token': token,
        'platform': 'android', // TODO: Detect platform
      });
    } catch (e) {
      // Log error but don't throw - this shouldn't block the app
      print('Failed to register FCM token: $e');
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
    } catch (e) {
      throw ApiException('Failed to subscribe to topic: ${e.toString()}');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
    } catch (e) {
      throw ApiException('Failed to unsubscribe from topic: ${e.toString()}');
    }
  }

  /// Update notification preferences
  Future<void> updateNotificationPreferences({
    bool? bookingReminders,
    bool? promotionalOffers,
    bool? newMessages,
    bool? appointmentUpdates,
  }) async {
    try {
      await _apiClient.put('/notifications/preferences', data: {
        if (bookingReminders != null) 'booking_reminders': bookingReminders,
        if (promotionalOffers != null) 'promotional_offers': promotionalOffers,
        if (newMessages != null) 'new_messages': newMessages,
        if (appointmentUpdates != null) 'appointment_updates': appointmentUpdates,
      });

      // Subscribe/unsubscribe from topics based on preferences
      if (promotionalOffers != null) {
        if (promotionalOffers) {
          await subscribeToTopic('promotions');
        } else {
          await unsubscribeFromTopic('promotions');
        }
      }
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Failed to update notification preferences: ${e.toString()}');
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  /// Get notification badge count
  Future<int> getBadgeCount() async {
    // This would typically come from your backend
    try {
      final response = await _apiClient.get('/notifications/badge-count');
      return response.data['count'] ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Mark notifications as read
  Future<void> markNotificationsAsRead(List<String> notificationIds) async {
    try {
      await _apiClient.put('/notifications/mark-read', data: {
        'notification_ids': notificationIds,
      });
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Failed to mark notifications as read: ${e.toString()}');
    }
  }
}

// Global navigator key for navigation from static contexts
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Provider for push notification service
final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final firebaseMessaging = FirebaseMessaging.instance;
  final localNotifications = FlutterLocalNotificationsPlugin();
  final apiClient = ref.watch(apiClientProvider);
  
  return PushNotificationService(
    firebaseMessaging,
    localNotifications,
    apiClient,
  );
});

// Notification badge count provider
final notificationBadgeProvider = FutureProvider<int>((ref) async {
  final notificationService = ref.watch(pushNotificationServiceProvider);
  return notificationService.getBadgeCount();
});