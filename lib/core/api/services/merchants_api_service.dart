import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';

class MerchantsApiService {
  final ApiClient _apiClient;

  MerchantsApiService(this._apiClient);

  // Get all merchants
  Future<Map<String, dynamic>> getMerchants({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    double? latitude,
    double? longitude,
    double? radius,
    double? minRating,
    bool? featured,
    bool? verified,
    String? sortBy,
    String? sortOrder,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null) 'search': search,
      if (category != null) 'category': category,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (minRating != null) 'minRating': minRating,
      if (featured != null) 'featured': featured,
      if (verified != null) 'verified': verified,
      if (sortBy != null) 'sortBy': sortBy,
      if (sortOrder != null) 'sortOrder': sortOrder,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant by ID
  Future<Map<String, dynamic>> getMerchantById(String merchantId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/$merchantId',
    );

    return response.data!;
  }

  // Get featured merchants
  Future<Map<String, dynamic>> getFeaturedMerchants({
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
      '/merchants',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get nearby merchants
  Future<Map<String, dynamic>> getNearbyMerchants({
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
      '/merchants',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant services
  Future<Map<String, dynamic>> getMerchantServices(
    String merchantId, {
    int page = 1,
    int limit = 20,
    String? category,
    bool? active,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (category != null) 'category': category,
      if (active != null) 'active': active,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/$merchantId/services',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant reviews
  Future<Map<String, dynamic>> getMerchantReviews(
    String merchantId, {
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
      '/merchants/$merchantId/reviews',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant availability
  Future<Map<String, dynamic>> getMerchantAvailability(
    String merchantId, {
    String? date,
    String? serviceId,
  }) async {
    final queryParams = <String, dynamic>{
      if (date != null) 'date': date,
      if (serviceId != null) 'serviceId': serviceId,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/$merchantId/availability',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Search merchants
  Future<Map<String, dynamic>> searchMerchants({
    required String query,
    int page = 1,
    int limit = 20,
    double? latitude,
    double? longitude,
    double? radius,
    String? category,
    double? minRating,
  }) async {
    final queryParams = <String, dynamic>{
      'search': query,
      'page': page,
      'limit': limit,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (category != null) 'category': category,
      if (minRating != null) 'minRating': minRating,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/search/merchants',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Follow merchant
  Future<void> followMerchant(String merchantId) async {
    await _apiClient.post(
      '/merchants/$merchantId/follow',
    );
  }

  // Unfollow merchant
  Future<void> unfollowMerchant(String merchantId) async {
    await _apiClient.delete(
      '/merchants/$merchantId/follow',
    );
  }

  // Get followed merchants
  Future<Map<String, dynamic>> getFollowedMerchants({
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/following',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant gallery
  Future<Map<String, dynamic>> getMerchantGallery(
    String merchantId, {
    int page = 1,
    int limit = 20,
    String? type, // 'image', 'video'
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (type != null) 'type': type,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/$merchantId/gallery',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get merchant working hours
  Future<Map<String, dynamic>> getMerchantWorkingHours(String merchantId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/$merchantId/working-hours',
    );

    return response.data!;
  }

  // === MERCHANT MANAGEMENT ENDPOINTS (for merchant users) ===

  // Get current merchant profile
  Future<Map<String, dynamic>> getCurrentMerchantProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/profile',
    );

    return response.data!;
  }

  // Update merchant profile
  Future<Map<String, dynamic>> updateMerchantProfile({
    String? businessName,
    String? description,
    String? phone,
    String? email,
    String? website,
    Map<String, dynamic>? address,
    Map<String, dynamic>? socialMedia,
    List<String>? categories,
    List<String>? images,
    Map<String, dynamic>? businessHours,
    bool? featured,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/merchants/profile',
      data: {
        if (businessName != null) 'businessName': businessName,
        if (description != null) 'description': description,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (website != null) 'website': website,
        if (address != null) 'address': address,
        if (socialMedia != null) 'socialMedia': socialMedia,
        if (categories != null) 'categories': categories,
        if (images != null) 'images': images,
        if (businessHours != null) 'businessHours': businessHours,
        if (featured != null) 'featured': featured,
      },
    );

    return response.data!;
  }

  // Get merchant analytics
  Future<Map<String, dynamic>> getMerchantAnalytics({
    String? startDate,
    String? endDate,
    String? metric,
    String? groupBy = 'day',
  }) async {
    final queryParams = <String, dynamic>{
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (metric != null) 'metric': metric,
      'groupBy': groupBy,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/analytics',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Update working hours
  Future<Map<String, dynamic>> updateWorkingHours(
    Map<String, dynamic> workingHours,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/merchants/working-hours',
      data: workingHours,
    );

    return response.data!;
  }

  // Set temporary closure
  Future<void> setTemporaryClosure({
    required String startDate,
    required String endDate,
    String? reason,
  }) async {
    await _apiClient.post(
      '/merchants/temporary-closure',
      data: {
        'startDate': startDate,
        'endDate': endDate,
        if (reason != null) 'reason': reason,
      },
    );
  }

  // Remove temporary closure
  Future<void> removeTemporaryClosure() async {
    await _apiClient.delete('/merchants/temporary-closure');
  }

  // Upload merchant images
  Future<Map<String, dynamic>> uploadMerchantImages(
    List<String> imagePaths, {
    String type = 'gallery', // 'profile', 'cover', 'gallery'
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/merchants/upload-images',
      data: {
        'images': imagePaths,
        'type': type,
      },
    );

    return response.data!;
  }

  // Delete merchant image
  Future<void> deleteMerchantImage(String imageId) async {
    await _apiClient.delete('/merchants/images/$imageId');
  }

  // Get merchant notifications
  Future<Map<String, dynamic>> getMerchantNotifications({
    int page = 1,
    int limit = 20,
    bool? read,
    String? type,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (read != null) 'read': read,
      if (type != null) 'type': type,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/notifications',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Update notification settings
  Future<void> updateNotificationSettings(
    Map<String, dynamic> settings,
  ) async {
    await _apiClient.put(
      '/merchants/notification-settings',
      data: settings,
    );
  }
}

// Provider for merchants API service
final merchantsApiServiceProvider = Provider<MerchantsApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MerchantsApiService(apiClient);
});