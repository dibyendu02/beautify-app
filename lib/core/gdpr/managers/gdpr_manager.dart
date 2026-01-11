import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gdpr_models.dart';
import '../services/gdpr_service.dart';
import '../widgets/consent_dialog.dart';
import '../widgets/cookie_consent_banner.dart';
import '../../auth/auth_service.dart';
import '../../providers/shared_preferences_provider.dart';

class GdprManager {
  final GdprService _gdprService;
  final SharedPreferences _prefs;
  
  static const String _hasShownInitialConsentKey = 'has_shown_initial_consent';
  static const String _lastConsentCheckKey = 'last_consent_check';
  static const String _cookieConsentVersionKey = 'cookie_consent_version';
  
  GdprManager(this._gdprService, this._prefs);

  /// Check if initial consent has been shown
  bool get hasShownInitialConsent {
    return _prefs.getBool(_hasShownInitialConsentKey) ?? false;
  }

  /// Mark initial consent as shown
  Future<void> markInitialConsentShown() async {
    await _prefs.setBool(_hasShownInitialConsentKey, true);
  }

  /// Check if consent needs to be updated (older than 1 year)
  bool get needsConsentUpdate {
    final lastCheck = _prefs.getInt(_lastConsentCheckKey);
    if (lastCheck == null) return true;
    
    final lastCheckDate = DateTime.fromMillisecondsSinceEpoch(lastCheck);
    final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));
    
    return lastCheckDate.isBefore(oneYearAgo);
  }

  /// Update consent check timestamp
  Future<void> updateConsentCheckTimestamp() async {
    await _prefs.setInt(_lastConsentCheckKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Check if cookie consent needs to be shown
  Future<bool> needsCookieConsent() async {
    try {
      final consent = await _gdprService.getCookieConsent();
      final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));
      return consent.timestamp.isBefore(oneYearAgo);
    } catch (e) {
      // If no consent exists, show banner
      return true;
    }
  }

  /// Initialize GDPR compliance on app start
  Future<void> initializeGdprCompliance(
    BuildContext context,
    WidgetRef ref,
  ) async {
    // Check if user is authenticated
    final authState = ref.read(authStateProvider);
    if (!authState.hasValue || authState.value == null) {
      return; // Don't show GDPR for unauthenticated users
    }

    // Check for required consent updates
    await _checkConsentRequirements(context, ref);
    
    // Show cookie consent if needed
    await _showCookieConsentIfNeeded(context);
  }

  /// Check if new consent is required
  Future<void> _checkConsentRequirements(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final requiredPurposes = await _gdprService.checkConsentRequirements();
      
      if (requiredPurposes.isNotEmpty) {
        final shouldShow = !hasShownInitialConsent || needsConsentUpdate;
        
        if (shouldShow && context.mounted) {
          final consentGiven = await showConsentDialog(
            context,
            requiredPurposes: requiredPurposes,
            title: 'Privacy Consent Required',
            description: 'We need your consent to provide you with the best experience.',
          );
          
          if (consentGiven == true) {
            await markInitialConsentShown();
            await updateConsentCheckTimestamp();
            ref.refresh(userConsentsProvider);
          }
        }
      }
    } catch (e) {
      debugPrint('Error checking consent requirements: $e');
    }
  }

  /// Show cookie consent banner if needed
  Future<void> _showCookieConsentIfNeeded(BuildContext context) async {
    final needsConsent = await needsCookieConsent();
    
    if (needsConsent && context.mounted) {
      // The CookieConsentBanner will handle showing itself automatically
      // when added to the widget tree
    }
  }

  /// Handle feature-specific consent requests
  Future<bool> requestFeatureConsent(
    BuildContext context,
    ProcessingPurpose purpose, {
    String? title,
    String? description,
  }) async {
    try {
      // Check if consent already exists
      final consents = await _gdprService.getUserConsents();
      final existingConsent = consents
          .where((c) => c.purpose == purpose && c.isActive)
          .firstOrNull;
      
      if (existingConsent != null) {
        return true; // Already consented
      }

      // Show consent dialog for this specific purpose
      if (context.mounted) {
        final consentGiven = await showConsentDialog(
          context,
          requiredPurposes: [purpose],
          title: title,
          description: description,
        );
        
        return consentGiven ?? false;
      }
      
      return false;
    } catch (e) {
      debugPrint('Error requesting feature consent: $e');
      return false;
    }
  }

  /// Check if user has consented to a specific purpose
  Future<bool> hasConsentFor(ProcessingPurpose purpose) async {
    try {
      final consents = await _gdprService.getUserConsents();
      final consent = consents
          .where((c) => c.purpose == purpose && c.isActive)
          .firstOrNull;
      
      return consent != null;
    } catch (e) {
      debugPrint('Error checking consent for $purpose: $e');
      return false;
    }
  }

  /// Request multiple consents at once
  Future<Map<ProcessingPurpose, bool>> requestMultipleConsents(
    BuildContext context,
    List<ProcessingPurpose> purposes, {
    String? title,
    String? description,
  }) async {
    final results = <ProcessingPurpose, bool>{};
    
    try {
      // Check existing consents
      final consents = await _gdprService.getUserConsents();
      final consentMap = <ProcessingPurpose, bool>{};
      
      for (final consent in consents) {
        if (consent.isActive) {
          consentMap[consent.purpose] = true;
        }
      }
      
      // Find purposes that need consent
      final needsConsent = purposes
          .where((purpose) => !(consentMap[purpose] ?? false))
          .toList();
      
      if (needsConsent.isEmpty) {
        // All purposes already consented
        for (final purpose in purposes) {
          results[purpose] = true;
        }
        return results;
      }

      // Show consent dialog for missing consents
      if (context.mounted) {
        final consentGiven = await showConsentDialog(
          context,
          requiredPurposes: needsConsent,
          title: title,
          description: description,
        );
        
        if (consentGiven == true) {
          // All requested consents were given
          for (final purpose in purposes) {
            results[purpose] = true;
          }
        } else {
          // User declined, but essential consents might still be given
          for (final purpose in purposes) {
            if (purpose == ProcessingPurpose.essential) {
              results[purpose] = true;
            } else {
              results[purpose] = consentMap[purpose] ?? false;
            }
          }
        }
      }
      
      return results;
    } catch (e) {
      debugPrint('Error requesting multiple consents: $e');
      
      // Return false for all purposes on error
      for (final purpose in purposes) {
        results[purpose] = false;
      }
      return results;
    }
  }

  /// Show privacy settings
  Future<void> showPrivacySettings(BuildContext context) async {
    Navigator.of(context).pushNamed('/gdpr/privacy-settings');
  }

  /// Show consent management
  Future<void> showConsentManagement(BuildContext context) async {
    Navigator.of(context).pushNamed('/gdpr/consent-management');
  }

  /// Trigger data export
  Future<void> triggerDataExport(BuildContext context) async {
    Navigator.of(context).pushNamed('/gdpr/data-export');
  }

  /// Trigger account deletion
  Future<void> triggerAccountDeletion(BuildContext context) async {
    Navigator.of(context).pushNamed('/gdpr/account-deletion');
  }

  /// Handle special consent scenarios
  Future<bool> handleLocationConsent(BuildContext context) async {
    return await requestFeatureConsent(
      context,
      ProcessingPurpose.location,
      title: 'Location Access Required',
      description: 'We need access to your location to show nearby beauty services and salons.',
    );
  }

  Future<bool> handleAnalyticsConsent(BuildContext context) async {
    return await requestFeatureConsent(
      context,
      ProcessingPurpose.analytics,
      title: 'Help Us Improve',
      description: 'Allow us to collect anonymous usage data to improve the app experience.',
    );
  }

  Future<bool> handleMarketingConsent(BuildContext context) async {
    return await requestFeatureConsent(
      context,
      ProcessingPurpose.marketing,
      title: 'Marketing Communications',
      description: 'Receive personalized offers and promotions tailored to your preferences.',
    );
  }

  /// Clear all stored consent data (for testing/debugging)
  Future<void> clearConsentData() async {
    await _prefs.remove(_hasShownInitialConsentKey);
    await _prefs.remove(_lastConsentCheckKey);
    await _prefs.remove(_cookieConsentVersionKey);
  }

  /// Get consent summary for debugging
  Future<Map<String, dynamic>> getConsentSummary() async {
    try {
      final consents = await _gdprService.getUserConsents();
      final privacySettings = await _gdprService.getPrivacySettings();
      
      return {
        'hasShownInitialConsent': hasShownInitialConsent,
        'needsConsentUpdate': needsConsentUpdate,
        'activeConsents': consents.where((c) => c.isActive).length,
        'totalConsents': consents.length,
        'privacySettings': {
          'emailMarketing': privacySettings.emailMarketing,
          'smsMarketing': privacySettings.smsMarketing,
          'pushNotifications': privacySettings.pushNotifications,
          'locationTracking': privacySettings.locationTracking,
        },
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}

// Provider for GDPR manager
final gdprManagerProvider = Provider<GdprManager>((ref) {
  final gdprService = ref.watch(gdprServiceProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return GdprManager(gdprService, prefs);
});

