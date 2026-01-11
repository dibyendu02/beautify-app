import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../managers/gdpr_manager.dart';
import '../models/gdpr_models.dart';
import '../widgets/cookie_consent_banner.dart';
import '../../../core/auth/auth_service.dart';

// Provider definitions
final cookieConsentProvider = StateProvider<CookieConsent?>((ref) => null);
final userConsentsProvider = StateProvider<List<GdprConsent>>((ref) => []);

/// A wrapper widget that handles GDPR compliance for the entire app
class GdprWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const GdprWrapper({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  ConsumerState<GdprWrapper> createState() => _GdprWrapperState();
}

class _GdprWrapperState extends ConsumerState<GdprWrapper>
    with WidgetsBindingObserver {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGdpr();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Re-check GDPR compliance when app becomes active
    if (state == AppLifecycleState.resumed && _hasInitialized) {
      _checkGdprCompliance();
    }
  }

  Future<void> _initializeGdpr() async {
    if (_hasInitialized) return;
    
    try {
      // Wait a bit for the app to settle
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        final gdprManager = ref.read(gdprManagerProvider);
        await gdprManager.initializeGdprCompliance(context, ref);
        _hasInitialized = true;
      }
    } catch (e) {
      debugPrint('Error initializing GDPR compliance: $e');
    }
  }

  Future<void> _checkGdprCompliance() async {
    try {
      final gdprManager = ref.read(gdprManagerProvider);
      
      // Check if consent needs updating
      if (gdprManager.needsConsentUpdate) {
        await gdprManager.initializeGdprCompliance(context, ref);
      }
    } catch (e) {
      debugPrint('Error checking GDPR compliance: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        
        // Cookie consent banner overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: CookieConsentBanner(
            onConsentChanged: () {
              // Refresh any relevant providers after consent change
              ref.invalidate(cookieConsentProvider);
            },
          ),
        ),
      ],
    );
  }
}

/// Extension to add GDPR functionality to BuildContext
extension GdprBuildContext on BuildContext {
  /// Request consent for a specific feature
  Future<bool> requestGdprConsent(
    ProcessingPurpose purpose, {
    String? title,
    String? description,
  }) async {
    final container = ProviderScope.containerOf(this);
    final gdprManager = container.read(gdprManagerProvider);
    
    return await gdprManager.requestFeatureConsent(
      this,
      purpose,
      title: title,
      description: description,
    );
  }

  /// Check if user has consented to a specific purpose
  Future<bool> hasGdprConsent(ProcessingPurpose purpose) async {
    final container = ProviderScope.containerOf(this);
    final gdprManager = container.read(gdprManagerProvider);
    
    return await gdprManager.hasConsentFor(purpose);
  }

  /// Navigate to privacy settings
  void openPrivacySettings() {
    final container = ProviderScope.containerOf(this);
    final gdprManager = container.read(gdprManagerProvider);
    gdprManager.showPrivacySettings(this);
  }

  /// Navigate to consent management
  void openConsentManagement() {
    final container = ProviderScope.containerOf(this);
    final gdprManager = container.read(gdprManagerProvider);
    gdprManager.showConsentManagement(this);
  }
}

/// Mixin for widgets that need GDPR consent
mixin GdprConsentMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Request consent for analytics before using analytics features
  Future<bool> requestAnalyticsConsent({
    String? title,
    String? description,
  }) async {
    final gdprManager = ref.read(gdprManagerProvider);
    return await gdprManager.handleAnalyticsConsent(context);
  }

  /// Request consent for marketing before showing promotional content
  Future<bool> requestMarketingConsent({
    String? title,
    String? description,
  }) async {
    final gdprManager = ref.read(gdprManagerProvider);
    return await gdprManager.handleMarketingConsent(context);
  }

  /// Request consent for location before accessing location services
  Future<bool> requestLocationConsent({
    String? title,
    String? description,
  }) async {
    final gdprManager = ref.read(gdprManagerProvider);
    return await gdprManager.handleLocationConsent(context);
  }

  /// Check if feature requires consent and request if needed
  Future<bool> ensureConsentFor(ProcessingPurpose purpose) async {
    final gdprManager = ref.read(gdprManagerProvider);
    final hasConsent = await gdprManager.hasConsentFor(purpose);
    
    if (!hasConsent && purpose != ProcessingPurpose.essential) {
      return await gdprManager.requestFeatureConsent(context, purpose);
    }
    
    return hasConsent;
  }
}

/// Widget that conditionally renders content based on GDPR consent
class ConsentGatedWidget extends ConsumerWidget {
  final ProcessingPurpose requiredPurpose;
  final Widget child;
  final Widget? fallback;
  final String? consentTitle;
  final String? consentDescription;
  final bool autoRequest;

  const ConsentGatedWidget({
    Key? key,
    required this.requiredPurpose,
    required this.child,
    this.fallback,
    this.consentTitle,
    this.consentDescription,
    this.autoRequest = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<bool>(
      future: _checkConsent(context, ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final hasConsent = snapshot.data ?? false;
        
        if (hasConsent) {
          return child;
        }

        return fallback ?? _buildConsentPrompt(context, ref);
      },
    );
  }

  Future<bool> _checkConsent(BuildContext context, WidgetRef ref) async {
    final gdprManager = ref.read(gdprManagerProvider);
    final hasConsent = await gdprManager.hasConsentFor(requiredPurpose);
    
    if (!hasConsent && autoRequest && context.mounted) {
      return await gdprManager.requestFeatureConsent(
        context,
        requiredPurpose,
        title: consentTitle,
        description: consentDescription,
      );
    }
    
    return hasConsent;
  }

  Widget _buildConsentPrompt(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Consent Required',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This feature requires your consent to access ${requiredPurpose.name} data.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              final gdprManager = ref.read(gdprManagerProvider);
              final granted = await gdprManager.requestFeatureConsent(
                context,
                requiredPurpose,
                title: consentTitle,
                description: consentDescription,
              );
              
              if (granted) {
                // Trigger rebuild
                ref.invalidate(userConsentsProvider);
              }
            },
            child: const Text('Grant Consent'),
          ),
        ],
      ),
    );
  }
}

/// Decorator for buttons that require GDPR consent
class GdprButton extends ConsumerWidget {
  final ProcessingPurpose? requiredPurpose;
  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;
  final String? consentTitle;
  final String? consentDescription;

  const GdprButton({
    Key? key,
    this.requiredPurpose,
    this.onPressed,
    required this.child,
    this.style,
    this.consentTitle,
    this.consentDescription,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      style: style,
      onPressed: onPressed == null ? null : () => _handlePress(context, ref),
      child: child,
    );
  }

  Future<void> _handlePress(BuildContext context, WidgetRef ref) async {
    if (requiredPurpose != null) {
      final gdprManager = ref.read(gdprManagerProvider);
      final hasConsent = await gdprManager.hasConsentFor(requiredPurpose!);
      
      if (!hasConsent) {
        final granted = await gdprManager.requestFeatureConsent(
          context,
          requiredPurpose!,
          title: consentTitle,
          description: consentDescription,
        );
        
        if (!granted) return;
      }
    }
    
    onPressed?.call();
  }
}