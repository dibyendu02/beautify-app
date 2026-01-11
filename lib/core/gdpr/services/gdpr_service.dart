import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../api/api_client.dart';
import '../../exceptions/api_exceptions.dart';
import '../models/gdpr_models.dart';

class GdprService {
  final ApiClient _apiClient;

  GdprService(this._apiClient);

  /// Get user's consent status for all purposes
  Future<List<GdprConsent>> getUserConsents() async {
    try {
      final response = await _apiClient.get('/gdpr/consents');
      final List<dynamic> data = response.data['consents'];
      return data.map((json) => GdprConsent.fromJson(json)).toList();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch user consents: ${e.toString()}');
    }
  }

  /// Give consent for specific purposes
  Future<List<GdprConsent>> giveConsent(ConsentRequest request) async {
    try {
      final response = await _apiClient.post('/gdpr/consent', data: request.toJson());
      final List<dynamic> data = response.data['consents'];
      return data.map((json) => GdprConsent.fromJson(json)).toList();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to give consent: ${e.toString()}');
    }
  }

  /// Withdraw consent for specific purposes
  Future<void> withdrawConsent(List<ProcessingPurpose> purposes) async {
    try {
      await _apiClient.post('/gdpr/consent/withdraw', data: {
        'purposes': purposes.map((p) => p.name).toList(),
      });
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to withdraw consent: ${e.toString()}');
    }
  }

  /// Submit a data request (access, rectification, erasure, etc.)
  Future<DataRequest> submitDataRequest(DataRequestSubmission request) async {
    try {
      final response = await _apiClient.post('/gdpr/data-request', data: request.toJson());
      return DataRequest.fromJson(response.data['request']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to submit data request: ${e.toString()}');
    }
  }

  /// Get user's data requests
  Future<List<DataRequest>> getDataRequests() async {
    try {
      final response = await _apiClient.get('/gdpr/data-requests');
      final List<dynamic> data = response.data['requests'];
      return data.map((json) => DataRequest.fromJson(json)).toList();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch data requests: ${e.toString()}');
    }
  }

  /// Cancel a data request
  Future<void> cancelDataRequest(String requestId) async {
    try {
      await _apiClient.patch('/gdpr/data-request/$requestId/cancel');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to cancel data request: ${e.toString()}');
    }
  }

  /// Download user data export
  Future<File> downloadDataExport(String requestId, String savePath) async {
    try {
      final response = await _apiClient.get(
        '/gdpr/data-request/$requestId/download',
        options: Options(responseType: ResponseType.bytes),
      );
      
      final file = File(savePath);
      await file.writeAsBytes(response.data);
      return file;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to download data export: ${e.toString()}');
    }
  }

  /// Get privacy settings
  Future<PrivacySettings> getPrivacySettings() async {
    try {
      final response = await _apiClient.get('/gdpr/privacy-settings');
      return PrivacySettings.fromJson(response.data['settings']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch privacy settings: ${e.toString()}');
    }
  }

  /// Update privacy settings
  Future<PrivacySettings> updatePrivacySettings(PrivacySettings settings) async {
    try {
      final response = await _apiClient.put('/gdpr/privacy-settings', data: settings.toJson());
      return PrivacySettings.fromJson(response.data['settings']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to update privacy settings: ${e.toString()}');
    }
  }

  /// Get cookie consent
  Future<CookieConsent> getCookieConsent() async {
    try {
      final response = await _apiClient.get('/gdpr/cookie-consent');
      return CookieConsent.fromJson(response.data['consent']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch cookie consent: ${e.toString()}');
    }
  }

  /// Update cookie consent
  Future<CookieConsent> updateCookieConsent(CookieConsent consent) async {
    try {
      final response = await _apiClient.put('/gdpr/cookie-consent', data: consent.toJson());
      return CookieConsent.fromJson(response.data['consent']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to update cookie consent: ${e.toString()}');
    }
  }

  /// Get current privacy policy
  Future<PrivacyPolicy> getCurrentPrivacyPolicy({String? locale}) async {
    try {
      final response = await _apiClient.get('/gdpr/privacy-policy', queryParameters: {
        if (locale != null) 'locale': locale,
      });
      return PrivacyPolicy.fromJson(response.data['policy']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch privacy policy: ${e.toString()}');
    }
  }

  /// Request account deletion
  Future<AccountDeletionRequest> requestAccountDeletion({
    required String reason,
    String? feedback,
  }) async {
    try {
      final response = await _apiClient.post('/gdpr/account-deletion', data: {
        'reason': reason,
        if (feedback != null) 'feedback': feedback,
      });
      return AccountDeletionRequest.fromJson(response.data['request']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to request account deletion: ${e.toString()}');
    }
  }

  /// Cancel account deletion request
  Future<void> cancelAccountDeletion(String requestId) async {
    try {
      await _apiClient.patch('/gdpr/account-deletion/$requestId/cancel');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to cancel account deletion: ${e.toString()}');
    }
  }

  /// Get account deletion request status
  Future<AccountDeletionRequest?> getAccountDeletionRequest() async {
    try {
      final response = await _apiClient.get('/gdpr/account-deletion');
      if (response.data['request'] != null) {
        return AccountDeletionRequest.fromJson(response.data['request']);
      }
      return null;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch account deletion request: ${e.toString()}');
    }
  }

  /// Validate user data correction
  Future<Map<String, dynamic>> validateDataCorrection(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/gdpr/validate-correction', data: data);
      return response.data['validation'];
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to validate data correction: ${e.toString()}');
    }
  }

  /// Get data processing activities for transparency
  Future<List<Map<String, dynamic>>> getDataProcessingActivities() async {
    try {
      final response = await _apiClient.get('/gdpr/processing-activities');
      return List<Map<String, dynamic>>.from(response.data['activities']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch processing activities: ${e.toString()}');
    }
  }

  /// Check if consent is required for new features
  Future<List<ProcessingPurpose>> checkConsentRequirements() async {
    try {
      final response = await _apiClient.get('/gdpr/consent-requirements');
      final List<dynamic> purposes = response.data['required_purposes'];
      return purposes.map((p) => ProcessingPurpose.values.firstWhere(
        (purpose) => purpose.name == p,
      )).toList();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to check consent requirements: ${e.toString()}');
    }
  }
}

// Provider for GDPR service
final gdprServiceProvider = Provider<GdprService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GdprService(apiClient);
});

// Provider for user consents
final userConsentsProvider = FutureProvider<List<GdprConsent>>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return gdprService.getUserConsents();
});

// Provider for data requests
final dataRequestsProvider = FutureProvider<List<DataRequest>>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return gdprService.getDataRequests();
});

// Provider for privacy settings
final privacySettingsProvider = FutureProvider<PrivacySettings>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return gdprService.getPrivacySettings();
});

// Provider for cookie consent
final cookieConsentProvider = FutureProvider<CookieConsent>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return gdprService.getCookieConsent();
});

// Provider for privacy policy
final privacyPolicyProvider = FutureProvider<PrivacyPolicy>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return gdprService.getCurrentPrivacyPolicy();
});

// Provider for account deletion request
final accountDeletionRequestProvider = FutureProvider<AccountDeletionRequest?>((ref) async {
  final gdprService = ref.watch(gdprServiceProvider);
  return gdprService.getAccountDeletionRequest();
});