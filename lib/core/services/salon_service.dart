import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/services/services_api_service.dart';
import '../../models/salon.dart';

class SalonService {
  final ServicesApiService _apiService;

  SalonService(this._apiService);

  Future<List<SalonDetail>> getNearbyServices({
    required double latitude,
    required double longitude,
    required double radius,
  }) async {
    try {
      final result = await _apiService.getNearbyServices(
        latitude: latitude,
        longitude: longitude,
        radius: radius,
      );
      
      final List<dynamic> servicesData = result['services'] ?? [];
      return servicesData.map((json) => SalonDetail.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch nearby services: $e');
    }
  }

  Future<List<SalonDetail>> getPopularSalons({String? category}) async {
    try {
      final result = await _apiService.getPopularServices();
      
      final List<dynamic> servicesData = result['services'] ?? [];
      return servicesData.map((json) => SalonDetail.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch popular salons: $e');
    }
  }

  Future<SearchResult> searchSalons({
    required String query,
    String? category,
    PriceRange? priceRange,
    double? minRating,
  }) async {
    try {
      final result = await _apiService.searchServices(
        query: query,
        category: category,
        minPrice: priceRange?.min,
        maxPrice: priceRange?.max,
      );
      
      final List<dynamic> servicesData = result['services'] ?? [];
      final salons = servicesData.map((json) => SalonDetail.fromJson(json)).toList();
      
      return SearchResult(
        salons: salons,
        totalCount: result['totalCount'] ?? salons.length,
        hasMore: result['hasMore'] ?? false,
      );
    } catch (e) {
      throw Exception('Failed to search salons: $e');
    }
  }

  Future<SalonDetail> getSalonById(String salonId) async {
    try {
      final result = await _apiService.getServiceById(salonId);
      return SalonDetail.fromJson(result);
    } catch (e) {
      throw Exception('Failed to fetch salon details: $e');
    }
  }
}

class SearchResult {
  final List<SalonDetail> salons;
  final int totalCount;
  final bool hasMore;

  SearchResult({
    required this.salons,
    required this.totalCount,
    required this.hasMore,
  });
}

// Provider for salon service
final salonServiceProvider = Provider<SalonService>((ref) {
  final apiService = ref.watch(servicesApiServiceProvider);
  return SalonService(apiService);
});