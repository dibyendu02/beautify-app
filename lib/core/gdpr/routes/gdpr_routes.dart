import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../screens/gdpr/privacy_settings_screen.dart';
import '../../../screens/gdpr/consent_management_screen.dart';
import '../../../screens/gdpr/data_export_screen.dart';
import '../../../screens/gdpr/account_deletion_screen.dart';
import '../../../screens/gdpr/privacy_policy_screen.dart';
import '../../../screens/gdpr/onboarding_consent_screen.dart';

/// GDPR-related routes for the application
class GdprRoutes {
  static const String privacySettings = '/gdpr/privacy-settings';
  static const String consentManagement = '/gdpr/consent-management';
  static const String dataExport = '/gdpr/data-export';
  static const String dataCorrection = '/gdpr/data-correction';
  static const String accountDeletion = '/gdpr/account-deletion';
  static const String privacyPolicy = '/gdpr/privacy-policy';
  static const String onboardingConsent = '/gdpr/onboarding-consent';

  /// Get all GDPR routes for go_router
  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: privacySettings,
        name: 'privacy-settings',
        builder: (context, state) => const PrivacySettingsScreen(),
      ),
      GoRoute(
        path: consentManagement,
        name: 'consent-management',
        builder: (context, state) => const ConsentManagementScreen(),
      ),
      GoRoute(
        path: dataExport,
        name: 'data-export',
        builder: (context, state) => const DataExportScreen(),
      ),
      GoRoute(
        path: dataCorrection,
        name: 'data-correction',
        builder: (context, state) => const DataCorrectionScreen(),
      ),
      GoRoute(
        path: accountDeletion,
        name: 'account-deletion',
        builder: (context, state) => const AccountDeletionScreen(),
      ),
      GoRoute(
        path: privacyPolicy,
        name: 'privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: onboardingConsent,
        name: 'onboarding-consent',
        builder: (context, state) => OnboardingConsentScreen(
          onConsentCompleted: () {
            // Navigate to main app after consent completion
            context.go('/');
          },
        ),
      ),
    ];
  }

  /// Navigate to privacy settings
  static void goToPrivacySettings(BuildContext context) {
    context.push(privacySettings);
  }

  /// Navigate to consent management
  static void goToConsentManagement(BuildContext context) {
    context.push(consentManagement);
  }

  /// Navigate to data export
  static void goToDataExport(BuildContext context) {
    context.push(dataExport);
  }

  /// Navigate to data correction
  static void goToDataCorrection(BuildContext context) {
    context.push(dataCorrection);
  }

  /// Navigate to account deletion
  static void goToAccountDeletion(BuildContext context) {
    context.push(accountDeletion);
  }

  /// Navigate to privacy policy
  static void goToPrivacyPolicy(BuildContext context) {
    context.push(privacyPolicy);
  }

  /// Navigate to onboarding consent
  static void goToOnboardingConsent(BuildContext context) {
    context.push(onboardingConsent);
  }

  /// Check if current route is GDPR-related
  static bool isGdprRoute(String route) {
    return route.startsWith('/gdpr/');
  }

  /// Get GDPR route title for app bar
  static String? getRouteTitle(String route) {
    switch (route) {
      case privacySettings:
        return 'Privacy Settings';
      case consentManagement:
        return 'Consent Management';
      case dataExport:
        return 'Data Export';
      case dataCorrection:
        return 'Data Correction';
      case accountDeletion:
        return 'Account Deletion';
      case privacyPolicy:
        return 'Privacy Policy';
      case onboardingConsent:
        return 'Privacy Consent';
      default:
        return null;
    }
  }
}

/// Placeholder for data correction screen
class DataCorrectionScreen extends StatelessWidget {
  const DataCorrectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Correction'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.edit,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Data Correction',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Request corrections to your personal data',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 24),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'This feature allows you to request corrections to any inaccurate or incomplete personal data we hold about you. You can submit requests for data rectification and track their status.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}