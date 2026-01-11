import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../core/gdpr/models/gdpr_models.dart';
import '../../core/gdpr/services/gdpr_service.dart';
import '../../core/gdpr/managers/gdpr_manager.dart';

class OnboardingConsentScreen extends ConsumerStatefulWidget {
  final VoidCallback? onConsentCompleted;

  const OnboardingConsentScreen({
    Key? key,
    this.onConsentCompleted,
  }) : super(key: key);

  @override
  ConsumerState<OnboardingConsentScreen> createState() => _OnboardingConsentScreenState();
}

class _OnboardingConsentScreenState extends ConsumerState<OnboardingConsentScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  Map<ProcessingPurpose, bool> _consents = {};
  bool _isLoading = false;
  int _currentStep = 0;

  final List<ProcessingPurpose> _consentSteps = [
    ProcessingPurpose.essential,
    ProcessingPurpose.analytics,
    ProcessingPurpose.marketing,
    ProcessingPurpose.personalization,
    ProcessingPurpose.communication,
    ProcessingPurpose.location,
  ];

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    // Initialize essential consent as required
    _consents[ProcessingPurpose.essential] = true;
    
    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              _buildHeader(context, l10n, theme),
              Expanded(
                child: PageView.builder(
                  itemCount: _consentSteps.length,
                  onPageChanged: (index) {
                    setState(() => _currentStep = index);
                    _slideController.reset();
                    _slideController.forward();
                  },
                  itemBuilder: (context, index) {
                    final purpose = _consentSteps[index];
                    return SlideTransition(
                      position: _slideAnimation,
                      child: _buildConsentStep(context, l10n, theme, purpose, index),
                    );
                  },
                ),
              ),
              _buildBottomActions(context, l10n, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.security,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.yourDataRights,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Help us provide you with the best experience while respecting your privacy.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildProgressIndicator(theme),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_consentSteps.length, (index) {
        final isActive = index == _currentStep;
        final isCompleted = index < _currentStep;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive || isCompleted
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildConsentStep(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ProcessingPurpose purpose,
    int stepIndex,
  ) {
    final isRequired = purpose == ProcessingPurpose.essential;
    final isConsented = _consents[purpose] ?? false;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPurposeIcon(purpose, theme),
                const SizedBox(height: 24),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getPurposeTitle(l10n, purpose),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isRequired) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.required,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                
                const SizedBox(height: 16),
                Text(
                  _getPurposeDescription(l10n, purpose),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 32),
                _buildBenefitsList(context, l10n, theme, purpose),
                
                const SizedBox(height: 32),
                if (!isRequired)
                  _buildConsentToggle(context, l10n, theme, purpose, isConsented),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurposeIcon(ProcessingPurpose purpose, ThemeData theme) {
    IconData icon;
    Color color;
    
    switch (purpose) {
      case ProcessingPurpose.essential:
        icon = Icons.security;
        color = theme.colorScheme.primary;
        break;
      case ProcessingPurpose.analytics:
        icon = Icons.analytics;
        color = Colors.blue;
        break;
      case ProcessingPurpose.marketing:
        icon = Icons.campaign;
        color = Colors.orange;
        break;
      case ProcessingPurpose.personalization:
        icon = Icons.tune;
        color = Colors.purple;
        break;
      case ProcessingPurpose.communication:
        icon = Icons.notifications;
        color = Colors.green;
        break;
      case ProcessingPurpose.location:
        icon = Icons.location_on;
        color = Colors.red;
        break;
      case ProcessingPurpose.socialMedia:
        icon = Icons.share;
        color = Colors.indigo;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Icon(
        icon,
        size: 48,
        color: color,
      ),
    );
  }

  Widget _buildBenefitsList(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ProcessingPurpose purpose,
  ) {
    final benefits = _getPurposeBenefits(l10n, purpose);
    
    return Column(
      children: benefits.map((benefit) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  benefit,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildConsentToggle(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ProcessingPurpose purpose,
    bool isConsented,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isConsented 
              ? theme.colorScheme.primary.withOpacity(0.3)
              : theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isConsented ? 'You have granted consent' : 'Grant consent for this feature?',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: isConsented,
            onChanged: (value) {
              setState(() {
                _consents[purpose] = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    final isLastStep = _currentStep == _consentSteps.length - 1;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  if (_currentStep > 0) {
                    setState(() => _currentStep--);
                  }
                },
                child: Text(l10n.previous),
              ),
            ),
          
          if (_currentStep > 0) const SizedBox(width: 16),
          
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (isLastStep) {
                  _completeOnboarding();
                } else {
                  setState(() => _currentStep++);
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      isLastStep ? l10n.confirm : l10n.next,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPurposeTitle(AppLocalizations l10n, ProcessingPurpose purpose) {
    switch (purpose) {
      case ProcessingPurpose.essential:
        return l10n.gdprEssentialPurpose;
      case ProcessingPurpose.analytics:
        return l10n.gdprAnalyticsPurpose;
      case ProcessingPurpose.marketing:
        return l10n.gdprMarketingPurpose;
      case ProcessingPurpose.personalization:
        return l10n.gdprPersonalizationPurpose;
      case ProcessingPurpose.communication:
        return l10n.gdprCommunicationPurpose;
      case ProcessingPurpose.location:
        return l10n.gdprLocationPurpose;
      case ProcessingPurpose.socialMedia:
        return l10n.gdprSocialMediaPurpose;
    }
  }

  String _getPurposeDescription(AppLocalizations l10n, ProcessingPurpose purpose) {
    switch (purpose) {
      case ProcessingPurpose.essential:
        return l10n.gdprEssentialDescription;
      case ProcessingPurpose.analytics:
        return l10n.gdprAnalyticsDescription;
      case ProcessingPurpose.marketing:
        return l10n.gdprMarketingDescription;
      case ProcessingPurpose.personalization:
        return l10n.gdprPersonalizationDescription;
      case ProcessingPurpose.communication:
        return l10n.gdprCommunicationDescription;
      case ProcessingPurpose.location:
        return l10n.gdprLocationDescription;
      case ProcessingPurpose.socialMedia:
        return l10n.gdprSocialMediaDescription;
    }
  }

  List<String> _getPurposeBenefits(AppLocalizations l10n, ProcessingPurpose purpose) {
    switch (purpose) {
      case ProcessingPurpose.essential:
        return [
          'Secure login and account management',
          'Basic app functionality and navigation',
          'Essential data processing for bookings',
        ];
      case ProcessingPurpose.analytics:
        return [
          'Improved app performance and stability',
          'Better user experience based on usage patterns',
          'Enhanced features and bug fixes',
        ];
      case ProcessingPurpose.marketing:
        return [
          'Personalized offers and discounts',
          'Relevant beauty service recommendations',
          'Special promotions and seasonal deals',
        ];
      case ProcessingPurpose.personalization:
        return [
          'Customized app experience',
          'Tailored service recommendations',
          'Preferred settings and favorites',
        ];
      case ProcessingPurpose.communication:
        return [
          'Important booking updates and reminders',
          'Service notifications and confirmations',
          'Support and customer service messages',
        ];
      case ProcessingPurpose.location:
        return [
          'Find nearby beauty services and salons',
          'Location-based recommendations',
          'Accurate service delivery and directions',
        ];
      case ProcessingPurpose.socialMedia:
        return [
          'Share your beauty experiences',
          'Connect with friends and reviews',
          'Social login and sharing features',
        ];
    }
  }

  Future<void> _completeOnboarding() async {
    setState(() => _isLoading = true);

    try {
      final gdprService = ref.read(gdprServiceProvider);
      final gdprManager = ref.read(gdprManagerProvider);
      
      // Submit consents
      final acceptedPurposes = _consents.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      await gdprService.giveConsent(ConsentRequest(
        purposes: acceptedPurposes,
        version: '1.0',
      ));

      // Mark initial consent as shown
      await gdprManager.markInitialConsentShown();
      await gdprManager.updateConsentCheckTimestamp();

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.gdprConsentGiven),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );

        // Complete onboarding
        widget.onConsentCompleted?.call();
        
        // Navigate back or to main app
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.gdprConsentError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}