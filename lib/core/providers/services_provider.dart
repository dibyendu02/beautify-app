import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../repositories/services_repository.dart';
import '../services/salon_service.dart';
import '../../models/salon.dart' as salon_models;

// Location provider
final locationProvider = FutureProvider<Position?>((ref) async {
  bool serviceEnabled;
  LocationPermission permission;

  // Test if location services are enabled.
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return null;
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return null;
    }
  }
  
  if (permission == LocationPermission.deniedForever) {
    return null;
  }

  return await Geolocator.getCurrentPosition();
});

// Nearby services provider
final nearbyServicesProvider = FutureProvider.family<List<salon_models.SalonDetail>, double>((ref, radius) async {
  final location = await ref.watch(locationProvider.future);
  if (location == null) return [];
  
  final salonService = ref.watch(salonServiceProvider);
  return await salonService.getNearbyServices(
    latitude: location.latitude,
    longitude: location.longitude,
    radius: radius,
  );
});

// Popular services provider
final popularServicesProvider = FutureProvider<List<salon_models.SalonDetail>>((ref) async {
  final salonService = ref.watch(salonServiceProvider);
  return await salonService.getPopularSalons();
});

// Featured salons provider
final featuredSalonsProvider = FutureProvider<List<salon_models.SalonDetail>>((ref) async {
  final salonService = ref.watch(salonServiceProvider);
  return await salonService.getPopularSalons();
});

// Services by category provider
final servicesByCategoryProvider = FutureProvider.family<List<salon_models.SalonDetail>, String>((ref, categoryId) async {
  final salonService = ref.watch(salonServiceProvider);
  return await salonService.getPopularSalons(category: categoryId);
});

// Search services provider
final searchServicesProvider = FutureProvider.family<List<salon_models.SalonDetail>, SearchParams>((ref, params) async {
  final salonService = ref.watch(salonServiceProvider);
  
  // Convert local PriceRange enum to min/max values for the salon service
  salon_models.PriceRange? salonPriceRange;
  if (params.priceRange != null) {
    salonPriceRange = salon_models.PriceRange(
      min: params.priceRange!.min,
      max: params.priceRange!.max,
      currency: 'USD',
    );
  }
  
  final result = await salonService.searchSalons(
    query: params.query,
    category: params.category,
    priceRange: salonPriceRange,
    minRating: params.rating,
  );
  return result.salons;
});

// Search parameters class
class SearchParams {
  final String query;
  final String? location;
  final String? category;
  final PriceRange? priceRange;
  final double? rating;

  const SearchParams({
    required this.query,
    this.location,
    this.category,
    this.priceRange,
    this.rating,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchParams &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          location == other.location &&
          category == other.category &&
          priceRange == other.priceRange &&
          rating == other.rating;

  @override
  int get hashCode => Object.hash(query, location, category, priceRange, rating);
}

// Price range enum
enum PriceRange {
  budget,
  moderate,
  premium,
  luxury;

  String get symbol {
    switch (this) {
      case PriceRange.budget:
        return '\$';
      case PriceRange.moderate:
        return '\$\$';
      case PriceRange.premium:
        return '\$\$\$';
      case PriceRange.luxury:
        return '\$\$\$\$';
    }
  }

  double get min {
    switch (this) {
      case PriceRange.budget:
        return 0;
      case PriceRange.moderate:
        return 25;
      case PriceRange.premium:
        return 50;
      case PriceRange.luxury:
        return 100;
    }
  }

  double get max {
    switch (this) {
      case PriceRange.budget:
        return 25;
      case PriceRange.moderate:
        return 50;
      case PriceRange.premium:
        return 100;
      case PriceRange.luxury:
        return 200;
    }
  }
}

// ==================== NEW API INTEGRATION PROVIDERS ====================

// Real API nearby services provider
final apiNearbyServicesProvider = FutureProvider.family<List<Map<String, dynamic>>, double>((ref, radius) async {
  final location = await ref.watch(locationProvider.future);
  if (location == null) return [];
  
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getNearbyServices(
    latitude: location.latitude,
    longitude: location.longitude,
    radius: radius,
  );
});

// Real API popular services provider
final apiPopularServicesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getPopularServices();
});

// Real API featured services provider
final apiFeaturedServicesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getFeaturedServices();
});

// Real API services by category provider
final apiServicesByCategoryProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, categoryId) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getServices(category: categoryId);
});

// Real API search services provider
final apiSearchServicesProvider = FutureProvider.family<Map<String, dynamic>, ApiSearchParams>((ref, params) async {
  final repository = ref.watch(servicesRepositoryProvider);
  
  return await repository.searchServices(
    query: params.query,
    category: params.category,
    minPrice: params.priceRange?.min,
    maxPrice: params.priceRange?.max,
    latitude: params.latitude,
    longitude: params.longitude,
    radius: params.radius,
    tags: params.tags,
    page: params.page,
    limit: params.limit,
  );
});

// Real API service details provider
final apiServiceDetailsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, serviceId) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getServiceById(serviceId);
});

// Real API service categories provider
final apiServiceCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getServiceCategories();
});

// Real API service availability provider
final apiServiceAvailabilityProvider = FutureProvider.family<Map<String, dynamic>, ServiceAvailabilityParams>((ref, params) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getServiceAvailability(
    params.serviceId,
    date: params.date,
    duration: params.duration,
  );
});

// Real API favorite services provider
final apiFavoriteServicesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  return await repository.getFavoriteServices();
});

// Parameter classes for the new API providers
class ApiSearchParams {
  final String query;
  final String? category;
  final PriceRange? priceRange;
  final double? latitude;
  final double? longitude;
  final double? radius;
  final List<String>? tags;
  final int page;
  final int limit;

  const ApiSearchParams({
    required this.query,
    this.category,
    this.priceRange,
    this.latitude,
    this.longitude,
    this.radius,
    this.tags,
    this.page = 1,
    this.limit = 20,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiSearchParams &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          category == other.category &&
          priceRange == other.priceRange &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          radius == other.radius &&
          page == other.page &&
          limit == other.limit;

  @override
  int get hashCode => Object.hash(
        query,
        category,
        priceRange,
        latitude,
        longitude,
        radius,
        page,
        limit,
      );
}

class ServiceAvailabilityParams {
  final String serviceId;
  final String? date;
  final int? duration;

  const ServiceAvailabilityParams({
    required this.serviceId,
    this.date,
    this.duration,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceAvailabilityParams &&
          runtimeType == other.runtimeType &&
          serviceId == other.serviceId &&
          date == other.date &&
          duration == other.duration;

  @override
  int get hashCode => Object.hash(serviceId, date, duration);
}