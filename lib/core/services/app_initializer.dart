import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import '../notifications/push_notification_service.dart';
import '../auth/providers/user_provider.dart';
import 'notification_service.dart';
import 'payment_service.dart';

class AppInitializer {
  static Future<void> initialize() async {
    try {
      // Initialize Firebase (optional for development)
      try {
        await Firebase.initializeApp();
        debugPrint('Firebase initialized successfully');
      } catch (firebaseError) {
        debugPrint('Firebase initialization failed (this is OK for development): $firebaseError');
      }

      // Initialize Stripe
      try {
        await PaymentService.initialize();
        debugPrint('Stripe initialized successfully');
      } catch (stripeError) {
        debugPrint('Stripe initialization failed (this is OK for development): $stripeError');
      }

    } catch (e) {
      debugPrint('App initialization error: $e');
      // Don't rethrow - allow app to continue running
    }
  }

  static Future<void> initializeWithContainer(ProviderContainer container) async {
    try {
      // Load current user if available from previous session
      try {
        final userNotifier = container.read(userProvider.notifier);
        await userNotifier.loadCurrentUser();
        debugPrint('User authentication state loaded successfully');
      } catch (userError) {
        debugPrint('User state loading failed (this is OK for first time users): $userError');
      }

      // Initialize push notifications after container is available (optional)
      try {
        final pushNotificationService = container.read(pushNotificationServiceProvider);
        await pushNotificationService.initialize();
        debugPrint('Push notifications initialized successfully');
      } catch (notificationError) {
        debugPrint('Push notification initialization failed (this is OK for development): $notificationError');
      }

      // Initialize new notification service
      try {
        final notificationService = container.read(notificationServiceProvider);
        await notificationService.initialize();
        debugPrint('Real-time notification service initialized successfully');
      } catch (notificationError) {
        debugPrint('Real-time notification service initialization failed: $notificationError');
      }

    } catch (e) {
      debugPrint('Post-initialization error: $e');
      // Don't rethrow here as this shouldn't block the app
    }
  }
}