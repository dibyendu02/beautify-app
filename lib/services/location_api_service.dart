import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/config/app_config.dart';
import '../models/salon.dart';

class LocationApiService {
  static const _storage = FlutterSecureStorage();
  static late Dio _dio;

  static void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          print('Location API Error: ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  static Future<String?> _getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  static Future<NearbyMerchantsResponse?> getNearbyMerchants({
    required double latitude,
    required double longitude,
    double radius = 10,
    String unit = 'km',
    String? category,
    double? rating,
    bool? verified,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParameters = {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'radius': radius.toString(),
        'unit': unit,
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (category != null) queryParameters['category'] = category;
      if (rating != null) queryParameters['rating'] = rating.toString();
      if (verified != null) queryParameters['verified'] = verified.toString();

      final response = await _dio.get('/locations/nearby', queryParameters: queryParameters);
      
      if (response.statusCode == 200) {
        return NearbyMerchantsResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting nearby merchants: ${e.message}');
      return null;
    }
  }

  static Future<MapDataResponse?> getMapData({
    required double latitude,
    required double longitude,
    double radius = 20,
    String? category,
  }) async {
    try {
      final queryParameters = {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'radius': radius.toString(),
      };

      if (category != null) queryParameters['category'] = category;

      final response = await _dio.get('/locations/map-data', queryParameters: queryParameters);
      
      if (response.statusCode == 200) {
        return MapDataResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting map data: ${e.message}');
      return null;
    }
  }

  static Future<List<PopularArea>?> getPopularAreas(String city) async {
    try {
      final response = await _dio.get('/locations/popular-areas/$city');
      
      if (response.statusCode == 200) {
        final List<dynamic> areas = response.data['data'];
        return areas.map((area) => PopularArea.fromJson(area)).toList();
      }
      return null;
    } on DioException catch (e) {
      print('Error getting popular areas: ${e.message}');
      return null;
    }
  }

  static Future<double?> calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
    String unit = 'km',
  }) async {
    try {
      final response = await _dio.post('/locations/distance', data: {
        'origin': {'latitude': lat1, 'longitude': lon1},
        'destination': {'latitude': lat2, 'longitude': lon2},
        'unit': unit,
      });
      
      if (response.statusCode == 200) {
        return response.data['data']['distance'].toDouble();
      }
      return null;
    } on DioException catch (e) {
      print('Error calculating distance: ${e.message}');
      return null;
    }
  }

  static Future<GeocodeResult?> geocodeAddress(String address) async {
    try {
      final response = await _dio.post('/locations/geocode', data: {
        'address': address,
      });
      
      if (response.statusCode == 200) {
        return GeocodeResult.fromJson(response.data['data']);
      }
      return null;
    } on DioException catch (e) {
      print('Error geocoding address: ${e.message}');
      return null;
    }
  }

  static Future<List<LocationSearchResult>?> searchLocations({
    required String query,
    double? latitude,
    double? longitude,
    double radius = 50,
    int limit = 10,
  }) async {
    try {
      final queryParameters = {
        'query': query,
        'radius': radius.toString(),
        'limit': limit.toString(),
      };

      if (latitude != null) queryParameters['latitude'] = latitude.toString();
      if (longitude != null) queryParameters['longitude'] = longitude.toString();

      final response = await _dio.get('/locations/search', queryParameters: queryParameters);
      
      if (response.statusCode == 200) {
        final List<dynamic> results = response.data['data'];
        return results.map((result) => LocationSearchResult.fromJson(result)).toList();
      }
      return null;
    } on DioException catch (e) {
      print('Error searching locations: ${e.message}');
      return null;
    }
  }
}

class NearbyMerchantsResponse {
  final List<SalonDetail> merchants;
  final PaginationInfo pagination;
  final Coordinates searchCenter;
  final RadiusInfo searchRadius;

  NearbyMerchantsResponse({
    required this.merchants,
    required this.pagination,
    required this.searchCenter,
    required this.searchRadius,
  });

  factory NearbyMerchantsResponse.fromJson(Map<String, dynamic> json) {
    return NearbyMerchantsResponse(
      merchants: (json['data']['merchants'] as List)
          .map((m) => SalonDetail.fromJson(m))
          .toList(),
      pagination: PaginationInfo.fromJson(json['data']['pagination']),
      searchCenter: Coordinates.fromJson(json['data']['searchCenter']),
      searchRadius: RadiusInfo.fromJson(json['data']['searchRadius']),
    );
  }
}

class MapDataResponse {
  final List<SalonDetail> merchants;
  final List<ServiceHotspot> hotspots;
  final List<PopularArea> popularAreas;
  final MapBounds bounds;

  MapDataResponse({
    required this.merchants,
    required this.hotspots,
    required this.popularAreas,
    required this.bounds,
  });

  factory MapDataResponse.fromJson(Map<String, dynamic> json) {
    return MapDataResponse(
      merchants: (json['data']['merchants'] as List)
          .map((m) => SalonDetail.fromJson(m))
          .toList(),
      hotspots: (json['data']['hotspots'] as List)
          .map((h) => ServiceHotspot.fromJson(h))
          .toList(),
      popularAreas: (json['data']['popularAreas'] as List)
          .map((a) => PopularArea.fromJson(a))
          .toList(),
      bounds: MapBounds.fromJson(json['data']['bounds']),
    );
  }
}

class PaginationInfo {
  final int page;
  final int limit;
  final int total;
  final int pages;

  PaginationInfo({
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      page: json['page'],
      limit: json['limit'],
      total: json['total'],
      pages: json['pages'],
    );
  }
}

class Coordinates {
  final double latitude;
  final double longitude;

  Coordinates({
    required this.latitude,
    required this.longitude,
  });

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
    );
  }
}

class RadiusInfo {
  final double value;
  final String unit;

  RadiusInfo({
    required this.value,
    required this.unit,
  });

  factory RadiusInfo.fromJson(Map<String, dynamic> json) {
    return RadiusInfo(
      value: json['value'].toDouble(),
      unit: json['unit'],
    );
  }
}

class ServiceHotspot {
  final String service;
  final int merchantCount;
  final double averageRating;
  final Coordinates center;
  final double radius;

  ServiceHotspot({
    required this.service,
    required this.merchantCount,
    required this.averageRating,
    required this.center,
    required this.radius,
  });

  factory ServiceHotspot.fromJson(Map<String, dynamic> json) {
    return ServiceHotspot(
      service: json['service'],
      merchantCount: json['merchantCount'],
      averageRating: json['averageRating'].toDouble(),
      center: Coordinates.fromJson(json['center']),
      radius: json['radius'].toDouble(),
    );
  }
}

class PopularArea {
  final String name;
  final String description;
  final Coordinates center;
  final int merchantCount;
  final double averageRating;
  final MapBounds bounds;

  PopularArea({
    required this.name,
    required this.description,
    required this.center,
    required this.merchantCount,
    required this.averageRating,
    required this.bounds,
  });

  factory PopularArea.fromJson(Map<String, dynamic> json) {
    return PopularArea(
      name: json['name'],
      description: json['description'],
      center: Coordinates.fromJson(json['center']),
      merchantCount: json['merchantCount'],
      averageRating: json['averageRating'].toDouble(),
      bounds: MapBounds.fromJson(json['bounds']),
    );
  }
}

class MapBounds {
  final Coordinates northeast;
  final Coordinates southwest;

  MapBounds({
    required this.northeast,
    required this.southwest,
  });

  factory MapBounds.fromJson(Map<String, dynamic> json) {
    return MapBounds(
      northeast: Coordinates.fromJson(json['northeast']),
      southwest: Coordinates.fromJson(json['southwest']),
    );
  }
}

class GeocodeResult {
  final String formattedAddress;
  final Coordinates coordinates;
  final Map<String, String> addressComponents;

  GeocodeResult({
    required this.formattedAddress,
    required this.coordinates,
    required this.addressComponents,
  });

  factory GeocodeResult.fromJson(Map<String, dynamic> json) {
    return GeocodeResult(
      formattedAddress: json['formattedAddress'],
      coordinates: Coordinates.fromJson(json['coordinates']),
      addressComponents: Map<String, String>.from(json['addressComponents']),
    );
  }
}

class LocationSearchResult {
  final String name;
  final String description;
  final Coordinates coordinates;
  final String type;
  final double? distance;

  LocationSearchResult({
    required this.name,
    required this.description,
    required this.coordinates,
    required this.type,
    this.distance,
  });

  factory LocationSearchResult.fromJson(Map<String, dynamic> json) {
    return LocationSearchResult(
      name: json['name'],
      description: json['description'],
      coordinates: Coordinates.fromJson(json['coordinates']),
      type: json['type'],
      distance: json['distance']?.toDouble(),
    );
  }
}