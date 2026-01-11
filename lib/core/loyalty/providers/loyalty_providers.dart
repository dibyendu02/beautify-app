import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/loyalty_program.dart';
import '../services/loyalty_service.dart';

// Service provider
final loyaltyServiceProvider = Provider<LoyaltyService>((ref) {
  final dio = ref.watch(dioProvider);
  return LoyaltyService(dio);
});

// Loyalty status provider
final loyaltyStatusProvider = FutureProvider<LoyaltyStatus>((ref) async {
  final service = ref.watch(loyaltyServiceProvider);
  return service.getLoyaltyStatus();
});

// Loyalty tiers provider
final loyaltyTiersProvider = FutureProvider<List<LoyaltyTier>>((ref) async {
  final service = ref.watch(loyaltyServiceProvider);
  return service.getLoyaltyTiers();
});

// Points history provider
final pointsHistoryProvider = FutureProvider.family<List<PointsTransaction>, PointsHistoryParams>((ref, params) async {
  final service = ref.watch(loyaltyServiceProvider);
  return service.getPointsHistory(
    page: params.page,
    limit: params.limit,
    type: params.type,
  );
});

// Available rewards provider
final availableRewardsProvider = FutureProvider.family<List<Reward>, RewardsParams>((ref, params) async {
  final service = ref.watch(loyaltyServiceProvider);
  return service.getAvailableRewards(
    category: params.category,
    maxPoints: params.maxPoints,
  );
});

// Expiring points provider
final expiringPointsProvider = FutureProvider<List<PointsTransaction>>((ref) async {
  final service = ref.watch(loyaltyServiceProvider);
  return service.getExpiringPoints();
});

// Redemption history provider
final redemptionHistoryProvider = FutureProvider.family<List<Map<String, dynamic>>, PaginationParams>((ref, params) async {
  final service = ref.watch(loyaltyServiceProvider);
  return service.getRedemptionHistory(
    page: params.page,
    limit: params.limit,
  );
});

// Points redemption state provider
final pointsRedemptionProvider = StateNotifierProvider<PointsRedemptionNotifier, PointsRedemptionState>((ref) {
  final service = ref.watch(loyaltyServiceProvider);
  return PointsRedemptionNotifier(service);
});

// Reward redemption provider
final rewardRedemptionProvider = StateNotifierProvider<RewardRedemptionNotifier, RewardRedemptionState>((ref) {
  final service = ref.watch(loyaltyServiceProvider);
  return RewardRedemptionNotifier(service);
});

// State classes
class PointsHistoryParams {
  final int page;
  final int limit;
  final String? type;

  PointsHistoryParams({
    this.page = 1,
    this.limit = 20,
    this.type,
  });
}

class RewardsParams {
  final String? category;
  final int? maxPoints;

  RewardsParams({
    this.category,
    this.maxPoints,
  });
}

class PaginationParams {
  final int page;
  final int limit;

  PaginationParams({
    this.page = 1,
    this.limit = 20,
  });
}

// Points redemption state
class PointsRedemptionState {
  final bool isLoading;
  final String? error;
  final int selectedPoints;
  final double discountAmount;
  final bool canRedeem;

  PointsRedemptionState({
    this.isLoading = false,
    this.error,
    this.selectedPoints = 0,
    this.discountAmount = 0.0,
    this.canRedeem = false,
  });

  PointsRedemptionState copyWith({
    bool? isLoading,
    String? error,
    int? selectedPoints,
    double? discountAmount,
    bool? canRedeem,
  }) {
    return PointsRedemptionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedPoints: selectedPoints ?? this.selectedPoints,
      discountAmount: discountAmount ?? this.discountAmount,
      canRedeem: canRedeem ?? this.canRedeem,
    );
  }
}

// Points redemption notifier
class PointsRedemptionNotifier extends StateNotifier<PointsRedemptionState> {
  final LoyaltyService _service;

  PointsRedemptionNotifier(this._service) : super(PointsRedemptionState());

  Future<void> calculateDiscount(int points, double orderAmount) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final canRedeem = await _service.canRedeemPoints(points);
      if (!canRedeem) {
        state = state.copyWith(
          isLoading: false,
          error: 'Insufficient points',
          canRedeem: false,
        );
        return;
      }

      final result = await _service.applyPointsDiscount(
        points: points,
        orderAmount: orderAmount,
      );

      state = state.copyWith(
        isLoading: false,
        selectedPoints: points,
        discountAmount: result['discount_amount']?.toDouble() ?? 0.0,
        canRedeem: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        canRedeem: false,
      );
    }
  }

  void resetRedemption() {
    state = PointsRedemptionState();
  }
}

// Reward redemption state
class RewardRedemptionState {
  final bool isLoading;
  final String? error;
  final String? successMessage;
  final Map<String, dynamic>? redemptionResult;

  RewardRedemptionState({
    this.isLoading = false,
    this.error,
    this.successMessage,
    this.redemptionResult,
  });

  RewardRedemptionState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
    Map<String, dynamic>? redemptionResult,
  }) {
    return RewardRedemptionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage ?? this.successMessage,
      redemptionResult: redemptionResult ?? this.redemptionResult,
    );
  }
}

// Reward redemption notifier
class RewardRedemptionNotifier extends StateNotifier<RewardRedemptionState> {
  final LoyaltyService _service;

  RewardRedemptionNotifier(this._service) : super(RewardRedemptionState());

  Future<bool> redeemReward(String rewardId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _service.redeemReward(rewardId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Reward redeemed successfully!',
        redemptionResult: result,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void resetRedemption() {
    state = RewardRedemptionState();
  }
}

// Dummy dio provider - should be replaced with actual implementation
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    baseUrl: 'https://api.beautify.com/api/v1',
  ));
});