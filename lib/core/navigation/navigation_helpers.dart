import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Navigation helpers for the app
class NavigationHelpers {
  /// Safe navigation back that handles GoRouter edge cases
  static void safeGoBack(BuildContext context, {String? fallbackRoute}) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      // If no previous route, go to the fallback or home
      final fallback = fallbackRoute ?? '/customer-home';
      context.go(fallback);
    }
  }

  /// Navigate to home based on user type
  static void goToHome(BuildContext context) {
    context.go('/customer-home');
  }

  /// Navigate to bookings screen
  static void goToBookings(BuildContext context) {
    context.go('/customer-bookings');
  }

  /// Clear navigation stack and go to home
  static void clearStackAndGoHome(BuildContext context) {
    context.go('/customer-home');
  }

  /// Navigate to salon detail with safe fallback
  static void goToSalon(BuildContext context, String salonId) {
    context.go('/salon/$salonId');
  }

  /// Navigate to search with optional parameters
  static void goToSearch(BuildContext context, {
    String? query,
    String? category,
    String? location,
    String? type, // 'services', 'products'
  }) {
    final queryParams = <String, String>{};
    if (query != null && query.isNotEmpty) queryParams['query'] = query;
    if (category != null) queryParams['category'] = category;
    if (location != null) queryParams['location'] = location;
    if (type != null) queryParams['type'] = type;

    final uri = Uri(
      path: '/search',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    context.go(uri.toString());
  }

  /// Navigate to category search with context-aware type detection
  static void goToCategorySearch(BuildContext context, {
    required String category,
    String? location,
    String? contextType, // 'services' or 'products' - determines which type to search
  }) {
    // Auto-detect type if not provided
    String searchType;
    if (contextType != null) {
      searchType = contextType;
    } else {
      // Auto-detect based on category
      const productCategories = ['skincare', 'makeup', 'haircare', 'tools', 'fragrance'];
      const serviceCategories = ['hair', 'nails', 'facial', 'massage', 'eyebrows', 'waxing'];
      
      if (productCategories.contains(category)) {
        searchType = 'products';
      } else if (serviceCategories.contains(category)) {
        searchType = 'services';
      } else {
        searchType = 'services'; // default
      }
    }

    goToSearch(
      context,
      category: category,
      location: location,
      type: searchType,
      query: category, // Use category as query for better results
    );
  }
}

/// Extension on BuildContext for easier navigation
extension NavigationExtension on BuildContext {
  /// Safe navigation back with GoRouter fallback
  void safeGoBack({String? fallbackRoute}) {
    NavigationHelpers.safeGoBack(this, fallbackRoute: fallbackRoute);
  }

  /// Navigate to customer home
  void goToCustomerHome() {
    NavigationHelpers.goToHome(this);
  }

  /// Navigate to bookings
  void goToCustomerBookings() {
    NavigationHelpers.goToBookings(this);
  }

  /// Clear stack and go home
  void clearStackAndGoHome() {
    NavigationHelpers.clearStackAndGoHome(this);
  }

  /// Navigate to search with context-aware category detection
  void goToCategorySearch({
    required String category,
    String? location,
    String? contextType,
  }) {
    NavigationHelpers.goToCategorySearch(
      this,
      category: category,
      location: location,
      contextType: contextType,
    );
  }

  /// Navigate to search with all parameters
  void goToSearch({
    String? query,
    String? category,
    String? location,
    String? type,
  }) {
    NavigationHelpers.goToSearch(
      this,
      query: query,
      category: category,
      location: location,
      type: type,
    );
  }
}