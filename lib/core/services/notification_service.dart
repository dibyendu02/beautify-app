import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/api_client.dart';
import '../auth/auth_service.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;

  NotificationService(this._apiClient, this._secureStorage);

  // Initialize notification service
  Future<void> initialize() async {
    try {
      print('🔄 Initializing notification service...');
      
      // Request permissions
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        announcement: false,
        carPlay: false,
        criticalAlert: false,
      );

      print('📱 Permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        
        // Initialize local notifications
        await _initializeLocalNotifications();
        
        // Get and register FCM token
        await _registerFCMToken();
        
        // Set up message handlers
        _setupMessageHandlers();
        
        print('✅ Notification service initialized successfully');
      } else {
        print('❌ Notification permissions denied');
      }
    } catch (e) {
      print('🚨 Failed to initialize notification service: $e');
    }
  }

  // Initialize local notifications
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

    // Create notification channels for Android
    await _createNotificationChannels();
  }

  // Create notification channels for Android
  Future<void> _createNotificationChannels() async {
    const bookingChannel = AndroidNotificationChannel(
      'booking_channel',
      'Booking Notifications',
      description: 'Notifications for booking updates',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('notification'),
    );

    const chatChannel = AndroidNotificationChannel(
      'chat_channel',
      'Chat Messages',
      description: 'Notifications for new chat messages',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('message'),
    );

    const promotionChannel = AndroidNotificationChannel(
      'promotion_channel',
      'Promotions',
      description: 'Promotional notifications',
      importance: Importance.defaultImportance,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(bookingChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(chatChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(promotionChannel);
  }

  // Register FCM token with backend
  Future<void> _registerFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        print('📱 FCM Token: ${token.substring(0, 20)}...');
        
        // Store token locally
        await _secureStorage.write(key: 'fcm_token', value: token);
        
        // Send token to backend
        await _sendTokenToBackend(token);
        
        // Listen for token refresh
        _firebaseMessaging.onTokenRefresh.listen(_sendTokenToBackend);
      }
    } catch (e) {
      print('🚨 Failed to register FCM token: $e');
    }
  }

  // Send FCM token to backend
  Future<void> _sendTokenToBackend(String token) async {
    try {
      await _apiClient.post('/notifications/register-token', data: {
        'token': token,
        'platform': 'mobile',
        'deviceType': Theme.of(navigatorKey.currentContext!).platform == TargetPlatform.iOS ? 'ios' : 'android',
      });
      print('✅ FCM token sent to backend');
    } catch (e) {
      print('🚨 Failed to send FCM token to backend: $e');
    }
  }

  // Set up Firebase message handlers
  void _setupMessageHandlers() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    
    // Handle messages when app is opened from terminated state
    _handleInitialMessage();
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('📨 Foreground message: ${message.notification?.title}');
    
    // Show local notification
    _showLocalNotification(
      title: message.notification?.title ?? 'Beautify',
      body: message.notification?.body ?? '',
      data: message.data,
    );
  }

  // Handle background messages
  void _handleBackgroundMessage(RemoteMessage message) {
    print('📨 Background message: ${message.notification?.title}');
    _navigateFromNotification(message.data);
  }

  // Handle initial message when app is opened from terminated state
  Future<void> _handleInitialMessage() async {
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print('📨 Initial message: ${initialMessage.notification?.title}');
      _navigateFromNotification(initialMessage.data);
    }
  }

  // Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    final notificationType = data?['type'] ?? 'general';
    
    // Determine channel and notification details based on type
    String channelId;
    String channelName;
    Color? color;
    
    switch (notificationType) {
      case 'booking':
        channelId = 'booking_channel';
        channelName = 'Booking Notifications';
        color = Colors.blue;
        break;
      case 'chat':
        channelId = 'chat_channel';
        channelName = 'Chat Messages';
        color = Colors.green;
        break;
      case 'promotion':
        channelId = 'promotion_channel';
        channelName = 'Promotions';
        color = Colors.orange;
        break;
      default:
        channelId = 'booking_channel';
        channelName = 'General Notifications';
        color = Colors.purple;
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
      color: color,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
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
      title,
      body,
      details,
      payload: data != null ? jsonEncode(data) : null,
    );
  }

  // Handle notification tap
  void _handleNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final data = jsonDecode(response.payload!);
        _navigateFromNotification(data);
      } catch (e) {
        print('🚨 Failed to parse notification payload: $e');
      }
    }
  }

  // Navigate based on notification data
  void _navigateFromNotification(Map<String, dynamic> data) {
    final type = data['type'];
    final id = data['id'];
    final route = data['route'];

    // Use global navigator key to navigate
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    try {
      switch (type) {
        case 'booking':
          if (id != null) {
            navigator.pushNamed('/booking-details/$id');
          } else {
            navigator.pushNamed('/bookings');
          }
          break;
        case 'chat':
          if (id != null) {
            navigator.pushNamed('/chat/$id');
          } else {
            navigator.pushNamed('/chat');
          }
          break;
        case 'promotion':
          if (id != null) {
            navigator.pushNamed('/service/$id');
          } else {
            navigator.pushNamed('/promotions');
          }
          break;
        case 'review':
          if (id != null) {
            navigator.pushNamed('/review/$id');
          }
          break;
        default:
          if (route != null) {
            navigator.pushNamed(route);
          }
      }
    } catch (e) {
      print('🚨 Failed to navigate from notification: $e');
    }
  }

  // Send custom notification (for testing or local notifications)
  Future<void> sendLocalNotification({
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic>? data,
  }) async {
    await _showLocalNotification(
      title: title,
      body: body,
      data: {'type': type, ...?data},
    );
  }

  // Update notification settings
  Future<void> updateNotificationSettings({
    bool? bookingNotifications,
    bool? chatNotifications,
    bool? promotionNotifications,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) async {
    try {
      await _apiClient.put('/notifications/settings', data: {
        if (bookingNotifications != null) 'booking': bookingNotifications,
        if (chatNotifications != null) 'chat': chatNotifications,
        if (promotionNotifications != null) 'promotion': promotionNotifications,
        if (soundEnabled != null) 'sound': soundEnabled,
        if (vibrationEnabled != null) 'vibration': vibrationEnabled,
      });
      
      print('✅ Notification settings updated');
    } catch (e) {
      print('🚨 Failed to update notification settings: $e');
    }
  }

  // Get notification settings
  Future<Map<String, dynamic>?> getNotificationSettings() async {
    try {
      final response = await _apiClient.get('/notifications/settings');
      return response.data;
    } catch (e) {
      print('🚨 Failed to get notification settings: $e');
      return null;
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Clear notification by ID
  Future<void> clearNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  // Get notification permissions status
  Future<bool> areNotificationsEnabled() async {
    final settings = await _firebaseMessaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
           settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // Request permissions again
  Future<bool> requestPermissions() async {
    final settings = await _firebaseMessaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
           settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Subscribed to topic: $topic');
    } catch (e) {
      print('🚨 Failed to subscribe to topic $topic: $e');
    }
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      print('🚨 Failed to unsubscribe from topic $topic: $e');
    }
  }

  // Dispose resources
  void dispose() {
    // Firebase messaging automatically handles cleanup
  }
}

// Global navigator key for navigation from background
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Notification state provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  const secureStorage = FlutterSecureStorage();
  return NotificationService(apiClient, secureStorage);
});

// Notification settings provider
final notificationSettingsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final notificationService = ref.watch(notificationServiceProvider);
  return await notificationService.getNotificationSettings();
});

// Notification permission provider
final notificationPermissionProvider = FutureProvider<bool>((ref) async {
  final notificationService = ref.watch(notificationServiceProvider);
  return await notificationService.areNotificationsEnabled();
});

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📨 Background message received: ${message.notification?.title}');
  // Handle background message processing here if needed
}