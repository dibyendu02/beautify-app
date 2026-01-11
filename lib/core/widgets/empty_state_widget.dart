import 'package:flutter/material.dart';

/// Empty state widget for when no data is available
class EmptyStateWidget extends StatelessWidget {
  final IconData? icon;
  final String? iconAsset;
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;
  final Widget? customAction;
  final Color? iconColor;
  final double? iconSize;

  const EmptyStateWidget({
    super.key,
    this.icon,
    this.iconAsset,
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
    this.customAction,
    this.iconColor,
    this.iconSize,
  }) : assert(icon != null || iconAsset != null, 'Either icon or iconAsset must be provided');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: (iconColor ?? theme.primaryColor).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: iconAsset != null
                    ? Image.asset(
                        iconAsset!,
                        width: iconSize ?? 60,
                        height: iconSize ?? 60,
                        color: iconColor ?? theme.primaryColor,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.error_outline,
                            size: iconSize ?? 60,
                            color: iconColor ?? theme.primaryColor,
                          );
                        },
                      )
                    : Icon(
                        icon!,
                        size: iconSize ?? 60,
                        color: iconColor ?? theme.primaryColor,
                      ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Subtitle
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Action
            if (customAction != null) ...[
              const SizedBox(height: 32),
              customAction!,
            ] else if (actionText != null && onAction != null) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionText!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Predefined empty states for common scenarios
class EmptyStates {
  static Widget noMerchants({VoidCallback? onRefresh}) {
    return EmptyStateWidget(
      icon: Icons.store_outlined,
      title: 'No Merchants Found',
      subtitle: 'We couldn\'t find any beauty salons or merchants in your area. Try expanding your search or check your location settings.',
      actionText: 'Refresh',
      onAction: onRefresh,
      iconColor: const Color(0xFF6437B2),
    );
  }

  static Widget noServices({VoidCallback? onRefresh}) {
    return EmptyStateWidget(
      icon: Icons.spa_outlined,
      title: 'No Services Available',
      subtitle: 'There are no beauty services available at the moment. Please check back later or try a different search.',
      actionText: 'Try Again',
      onAction: onRefresh,
      iconColor: const Color(0xFFE91E63),
    );
  }

  static Widget noBookings({VoidCallback? onBook}) {
    return EmptyStateWidget(
      icon: Icons.calendar_today_outlined,
      title: 'No Bookings Yet',
      subtitle: 'You haven\'t made any bookings yet. Explore our amazing beauty services and book your first appointment!',
      actionText: 'Browse Services',
      onAction: onBook,
      iconColor: const Color(0xFF2196F3),
    );
  }

  static Widget noMessages({VoidCallback? onStartChat}) {
    return EmptyStateWidget(
      icon: Icons.chat_bubble_outline,
      title: 'No Messages',
      subtitle: 'Start a conversation with your beauty provider to get the best service experience.',
      actionText: 'Start Chat',
      onAction: onStartChat,
      iconColor: const Color(0xFF4CAF50),
    );
  }

  static Widget noFavorites({VoidCallback? onExplore}) {
    return EmptyStateWidget(
      icon: Icons.favorite_border,
      title: 'No Favorites Yet',
      subtitle: 'Save your favorite beauty services and merchants to easily find them later.',
      actionText: 'Explore Services',
      onAction: onExplore,
      iconColor: const Color(0xFFE91E63),
    );
  }

  static Widget noSearchResults({required String query, VoidCallback? onClear}) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      title: 'No Results Found',
      subtitle: 'We couldn\'t find any results for "$query". Try adjusting your search terms or filters.',
      actionText: 'Clear Search',
      onAction: onClear,
      iconColor: Colors.grey[600],
    );
  }

  static Widget networkError({VoidCallback? onRetry}) {
    return EmptyStateWidget(
      icon: Icons.wifi_off,
      title: 'Connection Problem',
      subtitle: 'Please check your internet connection and try again.',
      actionText: 'Retry',
      onAction: onRetry,
      iconColor: Colors.orange,
    );
  }

  static Widget locationDisabled({VoidCallback? onEnableLocation}) {
    return EmptyStateWidget(
      icon: Icons.location_disabled,
      title: 'Location Access Needed',
      subtitle: 'Enable location access to find beauty services near you.',
      actionText: 'Enable Location',
      onAction: onEnableLocation,
      iconColor: Colors.amber[700],
    );
  }

  static Widget maintenanceMode() {
    return const EmptyStateWidget(
      icon: Icons.build_outlined,
      title: 'Under Maintenance',
      subtitle: 'We\'re currently updating our services to serve you better. Please check back shortly.',
      iconColor: Colors.orange,
    );
  }

  static Widget comingSoon() {
    return const EmptyStateWidget(
      icon: Icons.upcoming_outlined,
      title: 'Coming Soon',
      subtitle: 'This feature is currently under development. Stay tuned for amazing updates!',
      iconColor: Color(0xFF6437B2),
    );
  }
}