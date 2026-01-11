import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import '../managers/gdpr_manager.dart';
import '../widgets/gdpr_wrapper.dart';
import '../routes/gdpr_routes.dart';
import '../models/gdpr_models.dart';
import '../../providers/shared_preferences_provider.dart';

/// Example of how to integrate GDPR compliance into your main app
/// 
/// This file shows the complete integration pattern that should be used
/// in your main app structure.

class GdprIntegrationExample extends StatelessWidget {
  const GdprIntegrationExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      // Override the SharedPreferences provider
      overrides: [
        // Note: This should be properly initialized in your main() function
        // For example purposes, we're showing the structure
        // sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      ],
      child: const BeautifyApp(),
    );
  }
}

class BeautifyApp extends ConsumerWidget {
  const BeautifyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Beautify',
      routerConfig: _createRouter(),
      builder: (context, child) {
        // Wrap the entire app with GDPR compliance
        return GdprWrapper(
          child: child ?? const SizedBox(),
        );
      },
    );
  }

  GoRouter _createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        // Your existing routes
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreenExample(),
        ),
        
        // Add GDPR routes
        ...GdprRoutes.getRoutes(),
      ],
    );
  }
}

/// Example home screen showing GDPR integration
class HomeScreenExample extends ConsumerStatefulWidget {
  const HomeScreenExample({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreenExample> createState() => _HomeScreenExampleState();
}

class _HomeScreenExampleState extends ConsumerState<HomeScreenExample>
    with GdprConsentMixin {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beautify'),
        actions: [
          // Privacy settings button
          IconButton(
            onPressed: () => context.openPrivacySettings(),
            icon: const Icon(Icons.privacy_tip),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Example of conditional rendering based on consent
            ConsentGatedWidget(
              requiredPurpose: ProcessingPurpose.location,
              consentTitle: 'Location Access',
              consentDescription: 'We need your location to show nearby services',
              child: const LocationBasedServices(),
            ),
            
            const SizedBox(height: 24),
            
            // Example of requesting consent before action
            GdprButton(
              requiredPurpose: ProcessingPurpose.analytics,
              consentTitle: 'Analytics Consent',
              consentDescription: 'Help us improve the app by sharing usage data',
              onPressed: () => _trackAnalyticsEvent(),
              child: const Text('Track Analytics Event'),
            ),
            
            const SizedBox(height: 24),
            
            // GDPR actions section
            _buildGdprActionsSection(),
            
            const SizedBox(height: 24),
            
            // Example of manual consent checking
            _buildMarketingSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildGdprActionsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy & Data Rights',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Privacy Settings'),
              subtitle: const Text('Manage your privacy preferences'),
              onTap: () => context.openPrivacySettings(),
            ),
            
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Consent Management'),
              subtitle: const Text('Review and update your consents'),
              onTap: () => context.openConsentManagement(),
            ),
            
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Download My Data'),
              subtitle: const Text('Request a copy of your data'),
              onTap: () => GdprRoutes.goToDataExport(context),
            ),
            
            ListTile(
              leading: const Icon(Icons.delete_forever),
              title: const Text('Delete Account'),
              subtitle: const Text('Permanently delete your account'),
              onTap: () => GdprRoutes.goToAccountDeletion(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketingSection() {
    return FutureBuilder<bool>(
      future: ensureConsentFor(ProcessingPurpose.marketing),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final hasMarketingConsent = snapshot.data ?? false;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Special Offers',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                
                if (hasMarketingConsent) ...[
                  const Text('🎉 Get 20% off your next booking!'),
                  const SizedBox(height: 8),
                  const Text('Subscribe to our newsletter for exclusive deals.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _showNewsletterSignup(),
                    child: const Text('Subscribe Now'),
                  ),
                ] else ...[
                  const Text('Enable marketing communications to see personalized offers.'),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () async {
                      final granted = await requestMarketingConsent();
                      if (granted) {
                        setState(() {}); // Refresh the UI
                      }
                    },
                    child: const Text('Enable Offers'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _trackAnalyticsEvent() {
    // This method will only be called if analytics consent is granted
    debugPrint('Analytics event tracked: button_pressed');
  }

  void _showNewsletterSignup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Newsletter Signup'),
        content: const Text('You will now receive our marketing emails with special offers.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// Example widget that requires location consent
class LocationBasedServices extends StatelessWidget {
  const LocationBasedServices({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  'Nearby Services',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Hair Salon - 0.5 km away'),
            const Text('Nail Studio - 0.8 km away'),
            const Text('Spa & Wellness - 1.2 km away'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              child: const Text('View All Nearby'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Example of how to handle GDPR in different screens
class ProfileScreenExample extends ConsumerWidget {
  const ProfileScreenExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        children: [
          // Profile information
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Personal Information'),
            onTap: () {},
          ),
          
          // Privacy section
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy & Data'),
          ),
          
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Privacy Settings'),
            subtitle: const Text('Manage your data preferences'),
            onTap: () => GdprRoutes.goToPrivacySettings(context),
          ),
          
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Consent Management'),
            subtitle: const Text('Review your consents'),
            onTap: () => GdprRoutes.goToConsentManagement(context),
          ),
          
          ListTile(
            leading: const Icon(Icons.policy),
            title: const Text('Privacy Policy'),
            onTap: () => GdprRoutes.goToPrivacyPolicy(context),
          ),
          
          // Dangerous actions
          const Divider(),
          ListTile(
            leading: Icon(Icons.download, color: Colors.blue[700]),
            title: const Text('Download My Data'),
            subtitle: const Text('Export your personal data'),
            onTap: () => GdprRoutes.goToDataExport(context),
          ),
          
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Delete Account'),
            subtitle: const Text('Permanently delete your account'),
            onTap: () => GdprRoutes.goToAccountDeletion(context),
          ),
        ],
      ),
    );
  }
}

/// Example of proper SharedPreferences initialization
class GdprIntegrationHelper {
  static Future<void> initializeGdpr() async {
    // Initialize SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    
    // Create a ProviderContainer for GDPR initialization
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    
    // Initialize GDPR manager
    final gdprManager = container.read(gdprManagerProvider);
    
    // Optionally clear consent data for testing
    // await gdprManager.clearConsentData();
    
    container.dispose();
  }

  /// Example of checking consent before performing actions
  static Future<bool> checkLocationConsent(WidgetRef ref) async {
    final gdprManager = ref.read(gdprManagerProvider);
    return await gdprManager.hasConsentFor(ProcessingPurpose.location);
  }

  /// Example of requesting consent programmatically
  static Future<bool> requestAnalyticsConsent(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final gdprManager = ref.read(gdprManagerProvider);
    return await gdprManager.requestFeatureConsent(
      context,
      ProcessingPurpose.analytics,
      title: 'Analytics Consent',
      description: 'Help us improve the app by sharing anonymous usage data.',
    );
  }
}

/// Usage instructions:
/// 
/// 1. In your main.dart, initialize SharedPreferences:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   final prefs = await SharedPreferences.getInstance();
///   
///   runApp(
///     ProviderScope(
///       overrides: [
///         sharedPreferencesProvider.overrideWithValue(prefs),
///       ],
///       child: const BeautifyApp(),
///     ),
///   );
/// }
/// ```
/// 
/// 2. Wrap your MaterialApp with GdprWrapper:
/// ```dart
/// MaterialApp.router(
///   routerConfig: router,
///   builder: (context, child) {
///     return GdprWrapper(child: child ?? const SizedBox());
///   },
/// )
/// ```
/// 
/// 3. Add GDPR routes to your router:
/// ```dart
/// GoRouter(
///   routes: [
///     // Your existing routes
///     ...GdprRoutes.getRoutes(),
///   ],
/// )
/// ```
/// 
/// 4. Use GdprConsentMixin in widgets that need consent:
/// ```dart
/// class MyWidget extends ConsumerStatefulWidget {
///   // ...
/// }
/// 
/// class _MyWidgetState extends ConsumerState<MyWidget>
///     with GdprConsentMixin {
///   
///   Future<void> _someAction() async {
///     final hasConsent = await ensureConsentFor(ProcessingPurpose.analytics);
///     if (hasConsent) {
///       // Perform action that requires analytics consent
///     }
///   }
/// }
/// ```