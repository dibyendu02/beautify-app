import 'package:dio/dio.dart';
import '../models/loyalty_program.dart';

class LoyaltyService {
  final Dio _dio;

  LoyaltyService(this._dio);

  // Get user's loyalty status
  Future<LoyaltyStatus> getLoyaltyStatus() async {
    try {
      final response = await _dio.get('/loyalty/status');
      return LoyaltyStatus.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get all available loyalty tiers
  Future<List<LoyaltyTier>> getLoyaltyTiers() async {
    try {
      final response = await _dio.get('/loyalty/tiers');
      return (response.data['tiers'] as List)
          .map((json) => LoyaltyTier.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get points transaction history
  Future<List<PointsTransaction>> getPointsHistory({
    int page = 1,
    int limit = 20,
    String? type,
  }) async {
    try {
      final response = await _dio.get('/loyalty/points/history', queryParameters: {
        'page': page,
        'limit': limit,
        if (type != null) 'type': type,
      });
      return (response.data['transactions'] as List)
          .map((json) => PointsTransaction.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get available rewards
  Future<List<Reward>> getAvailableRewards({
    String? category,
    int? maxPoints,
  }) async {
    try {
      final response = await _dio.get('/loyalty/rewards', queryParameters: {
        if (category != null) 'category': category,
        if (maxPoints != null) 'max_points': maxPoints,
      });
      return (response.data['rewards'] as List)
          .map((json) => Reward.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Redeem a reward
  Future<Map<String, dynamic>> redeemReward(String rewardId) async {
    try {
      final response = await _dio.post('/loyalty/rewards/$rewardId/redeem');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get reward redemption history
  Future<List<Map<String, dynamic>>> getRedemptionHistory({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get('/loyalty/redemptions', queryParameters: {
        'page': page,
        'limit': limit,
      });
      return List<Map<String, dynamic>>.from(response.data['redemptions']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Earn points manually (for testing or special events)
  Future<PointsTransaction> earnPoints({
    required int points,
    required String reason,
    String? bookingId,
  }) async {
    try {
      final response = await _dio.post('/loyalty/points/earn', data: {
        'points': points,
        'reason': reason,
        if (bookingId != null) 'booking_id': bookingId,
      });
      return PointsTransaction.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get points expiring soon
  Future<List<PointsTransaction>> getExpiringPoints() async {
    try {
      final response = await _dio.get('/loyalty/points/expiring');
      return (response.data['transactions'] as List)
          .map((json) => PointsTransaction.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Check if user can redeem points for a specific amount
  Future<bool> canRedeemPoints(int points) async {
    try {
      final response = await _dio.get('/loyalty/points/can-redeem', queryParameters: {
        'points': points,
      });
      return response.data['can_redeem'] as bool;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Apply points discount to checkout
  Future<Map<String, dynamic>> applyPointsDiscount({
    required int points,
    required double orderAmount,
  }) async {
    try {
      final response = await _dio.post('/loyalty/points/apply-discount', data: {
        'points': points,
        'order_amount': orderAmount,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    switch (e.response?.statusCode) {
      case 400:
        return LoyaltyException(e.response?.data['message'] ?? 'Invalid request');
      case 401:
        return UnauthorizedException();
      case 403:
        return LoyaltyException('Insufficient points or invalid reward');
      case 404:
        return LoyaltyException('Reward not found');
      case 429:
        return LoyaltyException('Too many requests. Please try again later.');
      default:
        return LoyaltyException(e.message ?? 'An error occurred');
    }
  }
}

class LoyaltyException implements Exception {
  final String message;
  LoyaltyException(this.message);

  @override
  String toString() => 'LoyaltyException: $message';
}

class UnauthorizedException implements Exception {
  @override
  String toString() => 'UnauthorizedException: Please log in again';
}