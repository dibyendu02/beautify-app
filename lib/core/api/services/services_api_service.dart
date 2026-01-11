import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';

class ServicesApiService {
  final ApiClient _apiClient;

  ServicesApiService(this._apiClient);

  // Get all services with filters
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
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null) 'search': search,
      if (category != null) 'category': category,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (sortBy != null) 'sortBy': sortBy,
      if (sortOrder != null) 'sortOrder': sortOrder,
      if (tags != null) 'tags': tags.join(','),
      if (featured != null) 'featured': featured,
      if (available != null) 'available': available,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get service by ID
  Future<Map<String, dynamic>> getServiceById(String serviceId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/$serviceId',
    );

    return response.data!;
  }

  // Get featured services
  Future<Map<String, dynamic>> getFeaturedServices({
    int limit = 10,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    final queryParams = <String, dynamic>{
      'featured': true,
      'limit': limit,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get nearby services
  Future<Map<String, dynamic>> getNearbyServices({
    required double latitude,
    required double longitude,
    double radius = 10.0,
    int limit = 20,
    String? category,
  }) async {
    final queryParams = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'limit': limit,
      if (category != null) 'category': category,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get popular services
  Future<Map<String, dynamic>> getPopularServices({
    int limit = 10,
    String? timeframe = 'week', // week, month, year
  }) async {
    final queryParams = <String, dynamic>{
      'popular': true,
      'limit': limit,
      'timeframe': timeframe,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get service categories
  Future<List<dynamic>> getServiceCategories() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/service-categories',
    );

    return response.data!['categories'] ?? [];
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
    final queryParams = <String, dynamic>{
      'search': query,
      'page': page,
      'limit': limit,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (category != null) 'category': category,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (tags != null) 'tags': tags.join(','),
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/search/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get service reviews
  Future<Map<String, dynamic>> getServiceReviews(
    String serviceId, {
    int page = 1,
    int limit = 10,
    String? sortBy = 'createdAt',
    String? sortOrder = 'desc',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/$serviceId/reviews',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Add service to favorites
  Future<void> addToFavorites(String serviceId) async {
    await _apiClient.post(
      '/services/$serviceId/favorite',
    );
  }

  // Remove service from favorites
  Future<void> removeFromFavorites(String serviceId) async {
    await _apiClient.delete(
      '/services/$serviceId/favorite',
    );
  }

  // Get user's favorite services
  Future<Map<String, dynamic>> getFavoriteServices({
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/favorites',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get service availability
  Future<Map<String, dynamic>> getServiceAvailability(
    String serviceId, {
    String? date,
    int? duration,
  }) async {
    final queryParams = <String, dynamic>{
      if (date != null) 'date': date,
      if (duration != null) 'duration': duration,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/$serviceId/availability',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant services (for merchant users)
  Future<Map<String, dynamic>> getMerchantServices({
    int page = 1,
    int limit = 20,
    String? status,
    String? category,
    bool? featured,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
      if (category != null) 'category': category,
      if (featured != null) 'featured': featured,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Create new service (for merchants)
  Future<Map<String, dynamic>> createService({
    required String name,
    required String description,
    required double price,
    required int duration,
    required String category,
    List<String>? images,
    List<String>? tags,
    Map<String, dynamic>? metadata,
    bool featured = false,
    bool active = true,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/services',
      data: {
        'name': name,
        'description': description,
        'price': price,
        'duration': duration,
        'category': category,
        if (images != null) 'images': images,
        if (tags != null) 'tags': tags,
        if (metadata != null) 'metadata': metadata,
        'featured': featured,
        'active': active,
      },
    );

    return response.data!;
  }

  // Update service (for merchants)
  Future<Map<String, dynamic>> updateService(
    String serviceId, {
    String? name,
    String? description,
    double? price,
    int? duration,
    String? category,
    List<String>? images,
    List<String>? tags,
    Map<String, dynamic>? metadata,
    bool? featured,
    bool? active,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/services/$serviceId',
      data: {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (price != null) 'price': price,
        if (duration != null) 'duration': duration,
        if (category != null) 'category': category,
        if (images != null) 'images': images,
        if (tags != null) 'tags': tags,
        if (metadata != null) 'metadata': metadata,
        if (featured != null) 'featured': featured,
        if (active != null) 'active': active,
      },
    );

    return response.data!;
  }

  // Delete service (for merchants)
  Future<void> deleteService(String serviceId) async {
    await _apiClient.delete('/services/$serviceId');
  }
}

// Provider for services API service
final servicesApiServiceProvider = Provider<ServicesApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ServicesApiService(apiClient);
});