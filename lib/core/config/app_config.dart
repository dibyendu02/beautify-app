// IMPORTANT: This file should be kept in sync with /shared/config/app_config.dart
// The shared config is the single source of truth for API URLs and configuration

class AppConfig {
  // Base Configuration - Single source of truth
  // Production URL (commented out for local development)
  // static const String _baseApiUrl = 'https://api.beautify.com';
  
  // Development URL - Local server (Backend running on port 3000)
  // Use IP address instead of localhost for device/emulator access
  static const String _baseApiUrl = 'http://10.253.103.22:3000';
  
  // Derived URLs
  static String get baseUrl => '$_baseApiUrl/api';
  static String get webSocketUrl => _baseApiUrl; // Socket.io endpoint
  
  // API Keys
  static const String stripePublishableKey = 'pk_test_...'; // Replace with actual key
  static const String googleMapsApiKey = 'AIza...'; // Replace with actual key
  
  // App Configuration
  static const String appName = 'Beautify';
  static const String appVersion = '1.0.0';
  
  // Cache Configuration
  static const Duration cacheTimeout = Duration(minutes: 5);
  static const int maxCacheSize = 100; // MB
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Location
  static const double defaultLocationRadius = 10.0; // km
  
  // Booking
  static const Duration bookingReminderTime = Duration(hours: 2);
  
  // Environment specific configurations
  static bool get isProduction => const bool.fromEnvironment('dart.vm.product');
  static bool get isDevelopment => !isProduction;
  
  static String get environment => isProduction ? 'production' : 'development';
  
  // Environment-specific base URLs
  static String get environmentBaseUrl {
    if (isProduction) {
      return baseUrl;
    } else {
      // For development, you can override with local server
      const customUrl = String.fromEnvironment('API_BASE_URL');
      return customUrl.isNotEmpty ? customUrl : baseUrl;
    }
  }

  // Platform-specific URLs for easier development
  static String get apiUrlForPlatform {
    // For web development, use localhost
    // For mobile devices/emulators, use IP address
    if (isDevelopment) {
      // You can override this with environment variable
      const customUrl = String.fromEnvironment('API_BASE_URL');
      if (customUrl.isNotEmpty) {
        return '$customUrl/api';
      }
      
      // Default to IP-based URL for mobile compatibility
      return baseUrl;
    }
    return baseUrl;
  }
}