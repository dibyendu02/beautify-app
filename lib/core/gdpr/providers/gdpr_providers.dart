import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gdpr_models.dart';
import '../services/gdpr_service.dart';
import '../managers/gdpr_manager.dart';
import '../../api/api_client.dart';

// Cookie consent state provider
final cookieConsentProvider = StateNotifierProvider<CookieConsentNotifier, CookieConsentState>((ref) {
  return CookieConsentNotifier();
});

// User consents provider
final userConsentsProvider = FutureProvider<List<GdprConsent>>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return await gdprService.getUserConsents();
});

// GDPR service provider
final gdprServiceProvider = Provider<GdprService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GdprService(apiClient);
});

// GDPR manager provider
final gdprManagerProvider = Provider<GdprManager>((ref) {
  final gdprService = ref.watch(gdprServiceProvider);
  // Note: SharedPreferences should be initialized properly in your app
  throw UnimplementedError('GdprManager requires SharedPreferences to be initialized');
});

// Cookie consent state notifier
class CookieConsentNotifier extends StateNotifier<CookieConsentState> {
  CookieConsentNotifier() : super(CookieConsentState.initial());

  void accept() {
    state = state.copyWith(hasConsented: true);
  }

  void decline() {
    state = state.copyWith(hasConsented: false);
  }

  void dismiss() {
    state = state.copyWith(isVisible: false);
  }
}

// Cookie consent state
class CookieConsentState {
  final bool hasConsented;
  final bool isVisible;
  final DateTime? consentDate;

  const CookieConsentState({
    required this.hasConsented,
    required this.isVisible,
    this.consentDate,
  });

  factory CookieConsentState.initial() {
    return const CookieConsentState(
      hasConsented: false,
      isVisible: true,
    );
  }

  CookieConsentState copyWith({
    bool? hasConsented,
    bool? isVisible,
    DateTime? consentDate,
  }) {
    return CookieConsentState(
      hasConsented: hasConsented ?? this.hasConsented,
      isVisible: isVisible ?? this.isVisible,
      consentDate: consentDate ?? this.consentDate,
    );
  }
}