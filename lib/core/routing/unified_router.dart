import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/providers/user_provider.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/signup_screen.dart';
import '../../screens/splash_screen.dart';

// Customer screens
import '../../screens/home_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/salon_detail_screen.dart';
import '../../screens/search_results_screen.dart';
import '../../screens/bookings_screen.dart';
import '../../screens/product_catalog_screen.dart';
import '../../screens/product_detail_screen.dart';
import '../../screens/cart_screen.dart';
import '../../screens/map_screen.dart';
import '../../screens/checkout_screen.dart';
import '../../screens/order_confirmation_screen.dart';
import '../../screens/order_history_screen.dart';
import '../../screens/favorites_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../screens/settings_screen.dart';
import '../../screens/help_support_screen.dart';
import '../../screens/search_input_screen.dart';
import '../../screens/reschedule_booking_screen.dart';
import '../../screens/payment_methods_screen.dart';
import '../../screens/reviews_screen.dart';
import '../../screens/wallet_screen.dart';
import '../../screens/privacy_security_screen.dart';
import '../../screens/about_screen.dart';
import '../../screens/forgot_password_screen.dart';

// Merchant screens
import '../../screens/merchant/merchant_dashboard_screen.dart';
import '../../screens/merchant/merchant_bookings_screen.dart';
import '../../screens/merchant/merchant_services_screen.dart';
import '../../screens/merchant/merchant_profile_screen.dart';
import '../../screens/merchant/merchant_customers_screen.dart';
import '../../screens/merchant/merchant_analytics_screen.dart';
import '../../models/product.dart';

final unifiedRouterProvider = Provider<GoRouter>((ref) {
  final userState = ref.watch(userProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      print('🌐 ROUTER: [UnifiedRouter] - Redirect logic triggered');
      print('🌐 ROUTER: [UnifiedRouter] - Current path: ${state.uri.path}');
      print('🌐 ROUTER: [UnifiedRouter] - User loading: ${userState.isLoading}');
      print('🌐 ROUTER: [UnifiedRouter] - User: ${userState.user?.email ?? 'null'}');
      print('🌐 ROUTER: [UnifiedRouter] - Error: ${userState.error ?? 'none'}');
      
      final currentPath = state.uri.path;
      
      // Allow these paths without redirect loops
      final allowedPublicPaths = {'/splash', '/onboarding', '/login', '/register', '/forgot-password'};
      final isOnPublicPage = allowedPublicPaths.contains(currentPath);
      
      // Critical auth paths that should NEVER redirect during any state transitions
      final criticalAuthPaths = {'/login', '/register'};
      final isOnCriticalAuthPage = criticalAuthPaths.contains(currentPath);
      
      print('🌐 ROUTER: [UnifiedRouter] - Is on public page: $isOnPublicPage');
      print('🌐 ROUTER: [UnifiedRouter] - Is on critical auth page: $isOnCriticalAuthPage');
      
      // CRITICAL PROTECTION: Never redirect away from auth pages during any processing
      // This includes loading states, error states, or any interim conditions
      if (isOnCriticalAuthPage) {
        print('🌐 ROUTER: [UnifiedRouter] - On critical auth page, applying enhanced protection');
        
        // Only allow redirect if we have a confirmed successful authentication
        // User must exist, not be loading, and have no errors
        final hasAuthenticatedUser = userState.user != null && 
                                    !userState.isLoading && 
                                    userState.error == null;
        
        if (hasAuthenticatedUser) {
          final user = userState.user!;
          final destination = user.isCustomer ? '/customer-home' : '/merchant-dashboard';
          print('🌐 ROUTER: [UnifiedRouter] - Auth successful, redirecting to $destination');
          
          // Add a small delay to ensure UI state has stabilized
          Future.delayed(Duration(milliseconds: 100), () {
            print('🌐 ROUTER: [UnifiedRouter] - Executing delayed redirect to $destination');
          });
          
          return destination;
        }
        
        // For any other state (loading, error, no user), stay on the auth page
        print('🌐 ROUTER: [UnifiedRouter] - Staying on auth page - Loading: ${userState.isLoading}, Error: ${userState.error != null}, User: ${userState.user != null}');
        return null;
      }
      
      // ENHANCED LOADING STATE PROTECTION: If still loading user state, don't redirect anywhere
      if (userState.isLoading) {
        print('🌐 ROUTER: [UnifiedRouter] - User state loading, preventing any redirects');
        return null;
      }
      
      final isLoggedIn = userState.user != null && userState.error == null;
      
      // If user is logged in and verified
      if (isLoggedIn) {
        // Redirect from public pages to appropriate home
        if (isOnPublicPage && currentPath != '/splash') {
          final user = userState.user!;
          final destination = user.isCustomer ? '/customer-home' : '/merchant-dashboard';
          print('🌐 ROUTER: [UnifiedRouter] - User logged in, redirecting from $currentPath to $destination');
          return destination;
        }
        // Allow access to protected pages
        print('🌐 ROUTER: [UnifiedRouter] - User logged in, allowing access to protected page');
        return null;
      }
      
      // If user is not logged in
      if (!isLoggedIn) {
        // Allow access to public pages
        if (isOnPublicPage) {
          print('🌐 ROUTER: [UnifiedRouter] - User not logged in, allowing access to public page');
          return null;
        }
        // Redirect to login from protected pages
        print('🌐 ROUTER: [UnifiedRouter] - User not logged in, redirecting from protected page to /login');
        return '/login';
      }
      
      print('🌐 ROUTER: [UnifiedRouter] - No redirect needed');
      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // Customer routes
      ShellRoute(
        builder: (context, state, child) => CustomerMainShell(child: child),
        routes: [
          GoRoute(
            path: '/customer-home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/customer-bookings',
            builder: (context, state) => const BookingsScreen(),
          ),
          GoRoute(
            path: '/customer-products',
            builder: (context, state) => const ProductCatalogScreen(),
          ),
          GoRoute(
            path: '/customer-profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/help-support',
            builder: (context, state) => const HelpSupportScreen(),
          ),
        ],
      ),
      
      // Full-screen customer routes (outside shell for better UX)
      GoRoute(
        path: '/salon/:salonId',
        builder: (context, state) {
          final salonId = state.pathParameters['salonId']!;
          return SalonDetailScreen(salonId: salonId);
        },
      ),
      GoRoute(
        path: '/search-input',
        builder: (context, state) => const SearchInputScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) {
          final query = state.uri.queryParameters['query'] ?? '';
          final location = state.uri.queryParameters['location'] ?? 'Current Location';
          final category = state.uri.queryParameters['category'];
          final type = state.uri.queryParameters['type']; // 'services' or 'products'
          Map<String, dynamic>? filters;
          if (category != null) {
            filters = {'category': category};
          }
          return SearchResultsScreen(
            query: query,
            location: location,
            filters: filters,
            resultType: type,
          );
        },
      ),
      GoRoute(
        path: '/booking/:salonId',
        builder: (context, state) {
          // For now, redirect to salon details - booking flow needs salon data
          final salonId = state.pathParameters['salonId']!;
          return SalonDetailScreen(salonId: salonId);
        },
      ),
      GoRoute(
        path: '/product/:productId',
        builder: (context, state) {
          final productId = state.pathParameters['productId']!;
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => const MapScreen(),
      ),
      GoRoute(
        path: '/booking-confirmation',
        builder: (context, state) {
          // For proper navigation, booking confirmation should be passed via state
          // For now, redirect to bookings as a fallback
          return const BookingsScreen();
        },
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          if (extra != null) {
            return CheckoutScreen(
              cartItems: extra['cartItems'] as List<CartItem>,
              subtotal: extra['subtotal'] as double,
              tax: extra['tax'] as double,
              shipping: extra['shipping'] as double,
              total: extra['total'] as double,
            );
          }
          // Fallback to cart if no data
          return const CartScreen();
        },
      ),
      GoRoute(
        path: '/order-confirmation',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          if (extra != null) {
            return OrderConfirmationScreen(
              orderNumber: extra['orderNumber'] as String,
              items: extra['items'] as List<CartItem>,
              total: extra['total'] as double,
              estimatedDelivery: extra['estimatedDelivery'] as DateTime,
            );
          }
          // Fallback to order history if no data
          return const OrderHistoryScreen();
        },
      ),
      GoRoute(
        path: '/order-history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/reschedule-booking/:bookingId',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return RescheduleBookingScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: '/payment-methods',
        builder: (context, state) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: '/reviews',
        builder: (context, state) => const ReviewsScreen(),
      ),
      GoRoute(
        path: '/wallet',
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: '/privacy-security',
        builder: (context, state) => const PrivacySecurityScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),
      
      // Merchant routes
      ShellRoute(
        builder: (context, state, child) => MerchantMainShell(child: child),
        routes: [
          GoRoute(
            path: '/merchant-dashboard',
            builder: (context, state) => const MerchantDashboardScreen(),
          ),
          GoRoute(
            path: '/merchant-bookings',
            builder: (context, state) => const MerchantBookingsScreen(),
          ),
          GoRoute(
            path: '/merchant-services',
            builder: (context, state) => const MerchantServicesScreen(),
          ),
          GoRoute(
            path: '/merchant-profile',
            builder: (context, state) => const MerchantProfileScreen(),
          ),
        ],
      ),
      
      // Additional merchant routes (full-screen)
      GoRoute(
        path: '/merchant-customers',
        builder: (context, state) => const MerchantCustomersScreen(),
      ),
      GoRoute(
        path: '/merchant-analytics',
        builder: (context, state) => const MerchantAnalyticsScreen(),
      ),
    ],
  );
});

// Customer app shell
class CustomerMainShell extends ConsumerWidget {
  final Widget child;
  
  const CustomerMainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const CustomerBottomNavigation(),
    );
  }
}

class CustomerBottomNavigation extends ConsumerStatefulWidget {
  const CustomerBottomNavigation({super.key});

  @override
  ConsumerState<CustomerBottomNavigation> createState() => _CustomerBottomNavigationState();
}

class _CustomerBottomNavigationState extends ConsumerState<CustomerBottomNavigation> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: GoRouter.of(context).routeInformationProvider,
      builder: (context, child) {
        final router = GoRouter.of(context);
        final currentLocation = router.routeInformationProvider.value.uri.path;
        final currentIndex = _getCurrentIndex(currentLocation);
        
        debugPrint('🧭 NAV: Building with location: $currentLocation, Index: $currentIndex');

        return BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          onTap: (index) => _onItemTapped(context, index),
          selectedItemColor: const Color(0xFF6437B2),
          unselectedItemColor: Colors.grey[500],
          backgroundColor: Colors.white,
          elevation: 8,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag),
              label: 'Products',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        );
      },
    );
  }

  int _getCurrentIndex(String location) {
    // More comprehensive route matching
    if (location == '/customer-home' || location == '/home') {
      return 0;
    } else if (location == '/customer-bookings' || location == '/bookings') {
      return 1;
    } else if (location == '/customer-products' || location == '/products') {
      return 2;
    } else if (location == '/customer-profile' || location == '/settings') {
      return 3;
    }
    
    // Default to home for any unmatched routes or external pages
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    debugPrint('🧭 NAV: Tab tapped - Index: $index');

    switch (index) {
      case 0:
        context.go('/customer-home');
        break;
      case 1:
        context.go('/customer-bookings');
        break;
      case 2:
        context.go('/customer-products');
        break;
      case 3:
        context.go('/customer-profile');
        break;
    }
  }
}

// Merchant app shell
class MerchantMainShell extends ConsumerWidget {
  final Widget child;
  
  const MerchantMainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const MerchantBottomNavigation(),
    );
  }
}

class MerchantBottomNavigation extends ConsumerStatefulWidget {
  const MerchantBottomNavigation({super.key});

  @override
  ConsumerState<MerchantBottomNavigation> createState() => _MerchantBottomNavigationState();
}

class _MerchantBottomNavigationState extends ConsumerState<MerchantBottomNavigation> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: GoRouter.of(context).routeInformationProvider,
      builder: (context, child) {
        final router = GoRouter.of(context);
        final currentLocation = router.routeInformationProvider.value.uri.path;
        final currentIndex = _getCurrentIndex(currentLocation);
        
        debugPrint('🧭 MERCHANT NAV: Building with location: $currentLocation, Index: $currentIndex');

        return BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          onTap: (index) => _onItemTapped(context, index),
          selectedItemColor: const Color(0xFF8B5FBF),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.spa),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        );
      },
    );
  }

  int _getCurrentIndex(String location) {
    switch (location) {
      case '/merchant-dashboard':
        return 0;
      case '/merchant-bookings':
        return 1;
      case '/merchant-services':
        return 2;
      case '/merchant-profile':
        return 3;
      default:
        return 0;
    }
  }

  void _onItemTapped(BuildContext context, int index) {
    debugPrint('🧭 MERCHANT NAV: Tab tapped - Index: $index');

    switch (index) {
      case 0:
        context.go('/merchant-dashboard');
        break;
      case 1:
        context.go('/merchant-bookings');
        break;
      case 2:
        context.go('/merchant-services');
        break;
      case 3:
        context.go('/merchant-profile');
        break;
    }
  }
}