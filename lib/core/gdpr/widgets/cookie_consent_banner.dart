import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/app_localizations.dart';
import '../models/gdpr_models.dart';
import '../services/gdpr_service.dart';

class CookieConsentBanner extends ConsumerStatefulWidget {
  final VoidCallback? onConsentChanged;

  const CookieConsentBanner({
    Key? key,
    this.onConsentChanged,
  }) : super(key: key);

  @override
  ConsumerState<CookieConsentBanner> createState() => _CookieConsentBannerState();
}

class _CookieConsentBannerState extends ConsumerState<CookieConsentBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  bool _isLoading = false;
  bool _showCustomize = false;
  CookieConsent? _currentConsent;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _checkCookieConsent();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkCookieConsent() async {
    try {
      final consent = await ref.read(gdprServiceProvider).getCookieConsent();
      if (mounted) {
        setState(() => _currentConsent = consent);
        // Show banner if no consent given yet
        if (_shouldShowBanner(consent)) {
          _animationController.forward();
        }
      }
    } catch (e) {
      // If no consent exists, show banner
      if (mounted) {
        _animationController.forward();
      }
    }
  }

  bool _shouldShowBanner(CookieConsent? consent) {
    if (consent == null) return true;
    
    // Show if consent is older than 1 year
    final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));
    return consent.timestamp.isBefore(oneYearAgo);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        if (_animationController.value == 0) {
          return const SizedBox.shrink();
        }

        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _showCustomize 
                    ? _buildCustomizeSection(context, l10n, theme)
                    : _buildBasicSection(context, l10n, theme),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBasicSection(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.cookie,
              color: theme.colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              l10n.cookieConsentTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.cookieConsentMessage,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(
              onPressed: _isLoading ? null : () {
                setState(() => _showCustomize = true);
              },
              child: Text(l10n.customizeCookies),
            ),
            const Spacer(),
            TextButton(
              onPressed: _isLoading ? null : () => _handleCookieChoice(false),
              child: Text(l10n.rejectAll),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _isLoading ? null : () => _handleCookieChoice(true),
              child: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.acceptAll),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCustomizeSection(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() => _showCustomize = false);
              },
              icon: const Icon(Icons.arrow_back),
            ),
            Text(
              l10n.customizeCookies,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildCookieCategory(
          context,
          l10n.essentialCookies,
          l10n.essentialCookiesDescription,
          true,
          enabled: false,
        ),
        _buildCookieCategory(
          context,
          l10n.analyticsCookies,
          l10n.analyticsCookiesDescription,
          _currentConsent?.analytics ?? false,
        ),
        _buildCookieCategory(
          context,
          l10n.marketingCookies,
          l10n.marketingCookiesDescription,
          _currentConsent?.marketing ?? false,
        ),
        _buildCookieCategory(
          context,
          l10n.functionalCookies,
          l10n.functionalCookiesDescription,
          _currentConsent?.functional ?? false,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Spacer(),
            TextButton(
              onPressed: _isLoading ? null : () => _saveCustomConsent(),
              child: Text(l10n.saveSettings),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCookieCategory(
    BuildContext context,
    String title,
    String description,
    bool value, {
    bool enabled = true,
  }) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Switch(
            value: value,
            onChanged: enabled ? (newValue) {
              setState(() {
                _currentConsent = (_currentConsent ?? CookieConsent(
                  timestamp: DateTime.now(),
                )).copyWith(
                  analytics: title.contains('Analytics') ? newValue : _currentConsent?.analytics,
                  marketing: title.contains('Marketing') ? newValue : _currentConsent?.marketing,
                  functional: title.contains('Functional') ? newValue : _currentConsent?.functional,
                );
              });
            } : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCookieChoice(bool acceptAll) async {
    setState(() => _isLoading = true);

    try {
      final consent = CookieConsent(
        essential: true,
        analytics: acceptAll,
        marketing: acceptAll,
        functional: acceptAll,
        timestamp: DateTime.now(),
      );

      await ref.read(gdprServiceProvider).updateCookieConsent(consent);
      
      if (mounted) {
        _animationController.reverse();
        widget.onConsentChanged?.call();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cookieSettingsSaved),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cookieSettingsError),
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

  Future<void> _saveCustomConsent() async {
    if (_currentConsent == null) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(gdprServiceProvider).updateCookieConsent(_currentConsent!);
      
      if (mounted) {
        _animationController.reverse();
        widget.onConsentChanged?.call();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cookieSettingsSaved),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cookieSettingsError),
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