import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/referral.dart';
import '../services/referral_service.dart';

// Service provider
final referralServiceProvider = Provider<ReferralService>((ref) {
  final dio = ref.watch(dioProvider);
  return ReferralService(dio);
});

// Referral code provider
final referralCodeProvider = FutureProvider<ReferralCode>((ref) async {
  final service = ref.watch(referralServiceProvider);
  return service.getReferralCode();
});

// Referral stats provider
final referralStatsProvider = FutureProvider<ReferralStats>((ref) async {
  final service = ref.watch(referralServiceProvider);
  return service.getReferralStats();
});

// User referrals provider
final userReferralsProvider = FutureProvider.family<List<Referral>, ReferralsParams>((ref, params) async {
  final service = ref.watch(referralServiceProvider);
  return service.getReferrals(
    page: params.page,
    limit: params.limit,
    status: params.status,
  );
});

// Referral leaderboard provider
final referralLeaderboardProvider = FutureProvider.family<List<ReferralLeaderboard>, LeaderboardParams>((ref, params) async {
  final service = ref.watch(referralServiceProvider);
  return service.getLeaderboard(
    period: params.period,
    limit: params.limit,
  );
});

// Referral sharing provider
final referralSharingProvider = StateNotifierProvider<ReferralSharingNotifier, ReferralSharingState>((ref) {
  final service = ref.watch(referralServiceProvider);
  return ReferralSharingNotifier(service);
});

// Referral validation provider
final referralValidationProvider = StateNotifierProvider<ReferralValidationNotifier, ReferralValidationState>((ref) {
  final service = ref.watch(referralServiceProvider);
  return ReferralValidationNotifier(service);
});

// State classes
class ReferralsParams {
  final int page;
  final int limit;
  final String? status;

  ReferralsParams({
    this.page = 1,
    this.limit = 20,
    this.status,
  });
}

class LeaderboardParams {
  final String period;
  final int limit;

  LeaderboardParams({
    this.period = 'month',
    this.limit = 10,
  });
}

// Referral sharing state
class ReferralSharingState {
  final bool isSharing;
  final String? error;
  final String? successMessage;
  final int shareCount;

  ReferralSharingState({
    this.isSharing = false,
    this.error,
    this.successMessage,
    this.shareCount = 0,
  });

  ReferralSharingState copyWith({
    bool? isSharing,
    String? error,
    String? successMessage,
    int? shareCount,
  }) {
    return ReferralSharingState(
      isSharing: isSharing ?? this.isSharing,
      error: error,
      successMessage: successMessage ?? this.successMessage,
      shareCount: shareCount ?? this.shareCount,
    );
  }
}

// Referral sharing notifier
class ReferralSharingNotifier extends StateNotifier<ReferralSharingState> {
  final ReferralService _service;

  ReferralSharingNotifier(this._service) : super(ReferralSharingState());

  Future<void> shareReferralCode(ReferralCode referralCode, {String? platform}) async {
    state = state.copyWith(isSharing: true, error: null);

    try {
      if (platform != null) {
        await _service.shareReferralCodeTo(
          referralCode: referralCode,
          platform: platform,
        );
      } else {
        await _service.shareReferralCode(referralCode);
      }

      state = state.copyWith(
        isSharing: false,
        successMessage: 'Referral code shared successfully!',
        shareCount: state.shareCount + 1,
      );
    } catch (e) {
      state = state.copyWith(
        isSharing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> generateNewReferralCode() async {
    state = state.copyWith(isSharing: true, error: null);

    try {
      await _service.generateReferralCode();
      state = state.copyWith(
        isSharing: false,
        successMessage: 'New referral code generated!',
      );
    } catch (e) {
      state = state.copyWith(
        isSharing: false,
        error: e.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      error: null,
      successMessage: null,
    );
  }
}

// Referral validation state
class ReferralValidationState {
  final bool isValidating;
  final String? error;
  final bool? isValid;
  final String? validationMessage;

  ReferralValidationState({
    this.isValidating = false,
    this.error,
    this.isValid,
    this.validationMessage,
  });

  ReferralValidationState copyWith({
    bool? isValidating,
    String? error,
    bool? isValid,
    String? validationMessage,
  }) {
    return ReferralValidationState(
      isValidating: isValidating ?? this.isValidating,
      error: error,
      isValid: isValid ?? this.isValid,
      validationMessage: validationMessage ?? this.validationMessage,
    );
  }
}

// Referral validation notifier
class ReferralValidationNotifier extends StateNotifier<ReferralValidationState> {
  final ReferralService _service;

  ReferralValidationNotifier(this._service) : super(ReferralValidationState());

  Future<void> validateReferralCode(String code) async {
    if (code.isEmpty) {
      state = ReferralValidationState();
      return;
    }

    state = state.copyWith(isValidating: true, error: null);

    try {
      final isValid = await _service.validateReferralCode(code);
      state = state.copyWith(
        isValidating: false,
        isValid: isValid,
        validationMessage: isValid 
            ? 'Valid referral code!' 
            : 'Invalid or expired referral code',
      );
    } catch (e) {
      state = state.copyWith(
        isValidating: false,
        error: e.toString(),
        isValid: false,
      );
    }
  }

  Future<bool> applyReferralCode(String code) async {
    state = state.copyWith(isValidating: true, error: null);

    try {
      await _service.applyReferralCode(code);
      state = state.copyWith(
        isValidating: false,
        validationMessage: 'Referral code applied successfully!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isValidating: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void resetValidation() {
    state = ReferralValidationState();
  }
}

// Dummy dio provider - should be replaced with actual implementation
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    baseUrl: 'https://api.beautify.com/api/v1',
  ));
});