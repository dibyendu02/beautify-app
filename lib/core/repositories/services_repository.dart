import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/services/services_api_service.dart';

class ServicesRepository {
  final ServicesApiService _apiService;

  ServicesRepository(this._apiService);

  // Get services with filters and transform to app models
  Future<Map<String, dynamic>> getServices({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    double? latitude,
    double? longitude,
    double? radius,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? sortOrder,
    List<String>? tags,
    bool? featured,
    bool? available,
  }) async {
    final result = await _apiService.getServices(
      page: page,
      limit: limit,
      search: search,
      category: category,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sortBy: sortBy,
      sortOrder: sortOrder,
      tags: tags,
      featured: featured,
      available: available,
    );

    return _transformServicesResponse(result);
  }

  // Get featured services
  Future<List<Map<String, dynamic>>> getFeaturedServices({
    int limit = 10,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    final result = await _apiService.getFeaturedServices(
      limit: limit,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
    );

    return List<Map<String, dynamic>>.from(result['services'] ?? []);
  }

  // Get nearby services
  Future<List<Map<String, dynamic>>> getNearbyServices({
    required double latitude,
    required double longitude,
    double radius = 10.0,
    int limit = 20,
    String? category,
  }) async {
    final result = await _apiService.getNearbyServices(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      limit: limit,
      category: category,
    );

    return List<Map<String, dynamic>>.from(result['services'] ?? []);
  }

  // Get popular services
  Future<List<Map<String, dynamic>>> getPopularServices({
    int limit = 10,
    String? timeframe = 'week',
  }) async {
    final result = await _apiService.getPopularServices(
      limit: limit,
      timeframe: timeframe,
    );

    return List<Map<String, dynamic>>.from(result['services'] ?? []);
  }

  // Get service by ID
  Future<Map<String, dynamic>> getServiceById(String serviceId) async {
    final result = await _apiService.getServiceById(serviceId);
    return result['service'] ?? result;
  }

  // Get service categories
  Future<List<Map<String, dynamic>>> getServiceCategories() async {
    final categories = await _apiService.getServiceCategories();
    return List<Map<String, dynamic>>.from(categories);
  }

  // Search services
  Future<Map<String, dynamic>> searchServices({
    required String query,
    int page = 1,
    int limit = 20,
    double? latitude,
    double? longitude,
    double? radius,
    String? category,
    double? minPrice,
    double? maxPrice,
    List<String>? tags,
  }) async {
    final result = await _apiService.searchServices(
      query: query,
      page: page,
      limit: limit,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      category: category,
      minPrice: minPrice,
      maxPrice: maxPrice,
      tags: tags,
    );

    return _transformServicesResponse(result);
  }

  // Favorites management
  Future<void> addToFavorites(String serviceId) async {
    await _apiService.addToFavorites(serviceId);
  }

  Future<void> removeFromFavorites(String serviceId) async {
    await _apiService.removeFromFavorites(serviceId);
  }

  Future<List<Map<String, dynamic>>> getFavoriteServices({
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _apiService.getFavoriteServices(
      page: page,
      limit: limit,
    );

    return List<Map<String, dynamic>>.from(result['services'] ?? []);
  }

  // Get service availability
  Future<Map<String, dynamic>> getServiceAvailability(
    String serviceId, {
    String? date,
    int? duration,
  }) async {
    return await _apiService.getServiceAvailability(
      serviceId,
      date: date,
      duration: duration,
    );
  }

  // Transform API response to match app expectations
  Map<String, dynamic> _transformServicesResponse(Map<String, dynamic> apiResponse) {
    return {
      'services': List<Map<String, dynamic>>.from(apiResponse['services'] ?? []),
      'pagination': {
        'page': apiResponse['page'] ?? 1,
        'limit': apiResponse['limit'] ?? 20,
        'total': apiResponse['total'] ?? 0,
        'totalPages': apiResponse['totalPages'] ?? 1,
        'hasNext': apiResponse['hasNext'] ?? false,
        'hasPrev': apiResponse['hasPrev'] ?? false,
      },
      'filters': apiResponse['filters'] ?? {},
      'meta': apiResponse['meta'] ?? {},
    };
  }
}

// Provider for services repository
final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  final apiService = ref.watch(servicesApiServiceProvider);
  return ServicesRepository(apiService);
});