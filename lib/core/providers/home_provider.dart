import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'cart_provider.dart';
import '../../services/dummy_data_service.dart';

// Location provider - optimized for UI testing
final locationProvider = FutureProvider<Position?>((ref) async {
  try {
    // Immediate return for better performance - mock location for UI testing
    return null; // Return null to use fallback location behavior
  } catch (e) {
    return null;
  }
});

// Featured salons provider with async loading
final featuredSalonsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(milliseconds: 1500));
  
  // Return actual data with rich content
  return DummyDataService.getFeaturedSalons();
});

// Popular services provider (mock data)
final popularServicesProvider = Provider<List<Map<String, dynamic>>>((ref) => [
  {
    'id': '1',
    'name': 'Classic Haircut',
    'salon': 'Gorczany Salon',
    'price': 35.0,
    'duration': 45,
    'rating': 4.8,
    'category': 'Hair',
    'image': 'assets/images/service1.jpg',
  },
  {
    'id': '2',
    'name': 'Relaxing Facial',
    'salon': 'Elite Beauty Lounge',
    'price': 65.0,
    'duration': 60,
    'rating': 4.9,
    'category': 'Facial',
    'image': 'assets/images/service2.jpg',
  },
  {
    'id': '3',
    'name': 'Gel Manicure',
    'salon': 'Jacobson Inc Salon',
    'price': 28.0,
    'duration': 30,
    'rating': 4.7,
    'category': 'Nails',
    'image': 'assets/images/service3.jpg',
  },
]);

// Categories provider
final categoriesProvider = Provider<List<Map<String, dynamic>>>((ref) => [
  {
    'id': 'all',
    'name': 'All',
    'icon': 'beautify_all_category.svg',
    'color': 0xFF6437B2,
  },
  {
    'id': 'hair',
    'name': 'Hair',
    'icon': 'beautify_hair_category.svg',
    'color': 0xFFE91E63,
  },
  {
    'id': 'facial',
    'name': 'Facial',
    'icon': 'beautify_facial_category.svg',
    'color': 0xFF2196F3,
  },
  {
    'id': 'nails',
    'name': 'Nails',
    'icon': 'beautify_facial_category.svg',
    'color': 0xFF4CAF50,
  },
  {
    'id': 'massage',
    'name': 'Massage',
    'icon': 'beautify_facial_category.svg',
    'color': 0xFFFF9800,
  },
  {
    'id': 'makeup',
    'name': 'Makeup',
    'icon': 'beautify_facial_category.svg',
    'color': 0xFF9C27B0,
  },
  {
    'id': 'eyebrows',
    'name': 'Eyebrows',
    'icon': 'beautify_eyebrows_category.svg',
    'color': 0xFF795548,
  },
  {
    'id': 'eyelashes',
    'name': 'Eyelashes',
    'icon': 'beautify_eyeslashes_category.svg',
    'color': 0xFF607D8B,
  },
]);

// Nearby salons provider with proper loading simulation
final nearbySalonsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  await ref.watch(locationProvider.future);
  
  // Simulate network delay to show loading state
  await Future.delayed(const Duration(seconds: 2));
  
  // Return actual nearby salons data
  return DummyDataService.getNearbySalons();
});

// Search query state provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Selected category state provider
final selectedCategoryProvider = StateProvider<String>((ref) => 'all');

// Selected tab state provider (salons/freelancers)
final selectedTabProvider = StateProvider<int>((ref) => 0);

// Re-export cart items count for compatibility
final cartItemsCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).totalItems;
});

// Favorites provider (mock)
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super(<String>{});

  void toggleFavorite(String id) {
    if (state.contains(id)) {
      state = Set.from(state)..remove(id);
    } else {
      state = Set.from(state)..add(id);
    }
  }

  bool isFavorite(String id) => state.contains(id);
}

// Mock bookings provider for home screen
final recentBookingsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  // Simulate loading
  await Future.delayed(const Duration(milliseconds: 1000));
  
  // Return actual bookings data
  return DummyDataService.getBookings();
});