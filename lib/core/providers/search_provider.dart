import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Search results provider with loading simulation
final searchResultsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, query) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 2));
  
  // Return empty results to show empty state
  if (query.isEmpty) {
    return <Map<String, dynamic>>[];
  }
  
  // Simulate no results found for demonstration
  return <Map<String, dynamic>>[];
  
  // Uncomment below to show actual search results:
  /*
  return [
    {
      'id': 'salon_1',
      'type': 'salon',
      'name': 'Beauty Paradise Salon',
      'address': '123 Beauty Street, Downtown',
      'rating': 4.8,
      'reviews': 156,
      'distance': 1.2,
      'isOpen': true,
      'image': 'assets/images/salon1.jpg',
      'services': ['Hair', 'Nails', 'Facial'],
      'priceRange': '€25-85',
    },
    {
      'id': 'service_1',
      'type': 'service',
      'name': 'Classic Haircut & Style',
      'salon': 'Beauty Paradise Salon',
      'price': 45.0,
      'duration': 60,
      'rating': 4.9,
      'category': 'Hair',
      'image': 'assets/images/service1.jpg',
    },
    {
      'id': 'freelancer_1',
      'type': 'freelancer',
      'name': 'Emma Martinez',
      'profession': 'Hair Stylist',
      'experience': '8 years',
      'rating': 4.7,
      'reviews': 89,
      'specialties': ['Hair Color', 'Highlights', 'Cuts'],
      'priceRange': '€35-75',
    },
  ];
  */
});

/// Popular searches provider
final popularSearchesProvider = Provider<List<String>>((ref) => [
  'Hair cut',
  'Manicure',
  'Facial treatment',
  'Massage',
  'Eyebrow shaping',
  'Hair coloring',
  'Pedicure',
  'Makeup',
]);

/// Recent searches provider
final recentSearchesProvider = StateProvider<List<String>>((ref) => []);

/// Search filters provider
final searchFiltersProvider = StateNotifierProvider<SearchFiltersNotifier, SearchFilters>((ref) {
  return SearchFiltersNotifier();
});

class SearchFilters {
  final String? category;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final String? sortBy;
  final bool? isOpenNow;
  final double? maxDistance;

  const SearchFilters({
    this.category,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.sortBy,
    this.isOpenNow,
    this.maxDistance,
  });

  SearchFilters copyWith({
    String? category,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? sortBy,
    bool? isOpenNow,
    double? maxDistance,
  }) {
    return SearchFilters(
      category: category ?? this.category,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      sortBy: sortBy ?? this.sortBy,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      maxDistance: maxDistance ?? this.maxDistance,
    );
  }

  bool get hasActiveFilters {
    return category != null ||
        minPrice != null ||
        maxPrice != null ||
        minRating != null ||
        sortBy != null ||
        isOpenNow == true ||
        maxDistance != null;
  }
}

class SearchFiltersNotifier extends StateNotifier<SearchFilters> {
  SearchFiltersNotifier() : super(const SearchFilters());

  void setCategory(String? category) {
    state = state.copyWith(category: category);
  }

  void setPriceRange(double? minPrice, double? maxPrice) {
    state = state.copyWith(minPrice: minPrice, maxPrice: maxPrice);
  }

  void setMinRating(double? rating) {
    state = state.copyWith(minRating: rating);
  }

  void setSortBy(String? sortBy) {
    state = state.copyWith(sortBy: sortBy);
  }

  void setOpenNow(bool? isOpenNow) {
    state = state.copyWith(isOpenNow: isOpenNow);
  }

  void setMaxDistance(double? distance) {
    state = state.copyWith(maxDistance: distance);
  }

  void clearFilters() {
    state = const SearchFilters();
  }
}