import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../core/gdpr/models/gdpr_models.dart';
import '../../core/gdpr/services/gdpr_service.dart';
import '../../core/gdpr/widgets/consent_dialog.dart';

class ConsentManagementScreen extends ConsumerStatefulWidget {
  const ConsentManagementScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ConsentManagementScreen> createState() => _ConsentManagementScreenState();
}

class _ConsentManagementScreenState extends ConsumerState<ConsentManagementScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final consentsAsync = ref.watch(userConsentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.consentManagement),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: consentsAsync.when(
        data: (consents) => _buildContent(context, l10n, theme, consents),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildError(context, l10n, error),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    List<GdprConsent> consents,
  ) {
    // Group consents by purpose
    final consentMap = <ProcessingPurpose, GdprConsent>{};
    for (final consent in consents) {
      consentMap[consent.purpose] = consent;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, l10n, theme),
          const SizedBox(height: 24),
          
          // Current consents
          Text(
            l10n.currentConsents,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          ...ProcessingPurpose.values.map((purpose) {
            final consent = consentMap[purpose];
            return _buildConsentCard(context, l10n, theme, purpose, consent);
          }),
          
          const SizedBox(height: 32),
          _buildActionsSection(context, l10n, theme),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withOpacity(0.1),
            theme.colorScheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.security,
            color: theme.colorScheme.primary,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.yourDataRights,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.consentManagementDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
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

  Widget _buildConsentCard(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ProcessingPurpose purpose,
    GdprConsent? consent,
  ) {
    final isActive = consent?.isActive ?? false;
    final isRequired = purpose == ProcessingPurpose.essential;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive
              ? theme.colorScheme.primary.withOpacity(0.3)
              : theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _getPurposeTitle(l10n, purpose),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isRequired) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                l10n.required,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getPurposeDescription(l10n, purpose),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    _buildStatusChip(theme, isActive, isRequired),
                    const SizedBox(height: 8),
                    if (!isRequired)
                      _buildActionButton(context, l10n, theme, purpose, isActive),
                  ],
                ),
              ],
            ),
            if (consent != null) ...[
              const SizedBox(height: 12),
              _buildConsentDetails(context, l10n, theme, consent),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(ThemeData theme, bool isActive, bool isRequired) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? theme.colorScheme.primary.withOpacity(0.1)
            : theme.colorScheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Active' : (isRequired ? 'Required' : 'Withdrawn'),
        style: theme.textTheme.labelSmall?.copyWith(
          color: isActive ? theme.colorScheme.primary : theme.colorScheme.error,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ProcessingPurpose purpose,
    bool isActive,
  ) {
    return SizedBox(
      width: 80,
      child: OutlinedButton(
        onPressed: _isLoading ? null : () => _toggleConsent(purpose, isActive),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 4),
          visualDensity: VisualDensity.compact,
        ),
        child: Text(
          isActive ? l10n.withdraw : l10n.grant,
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildConsentDetails(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    GdprConsent consent,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.givenOn,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                _formatDate(consent.givenAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (consent.withdrawnAt != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.withdrawnOn,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _formatDate(consent.withdrawnAt!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          if (consent.expiresAt != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.expiresOn,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _formatDate(consent.expiresAt!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.quickActions,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _revokeAllOptionalConsents,
          icon: const Icon(Icons.block),
          label: Text(l10n.revokeAllOptional),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _showConsentDialog,
          icon: const Icon(Icons.edit),
          label: Text(l10n.updateConsents),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, AppLocalizations l10n, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.errorLoadingConsents,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.refresh(userConsentsProvider),
              child: Text(l10n.retry),
            ),
          ],
        ),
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _toggleConsent(ProcessingPurpose purpose, bool isCurrentlyActive) async {
    setState(() => _isLoading = true);

    try {
      final gdprService = ref.read(gdprServiceProvider);
      
      if (isCurrentlyActive) {
        await gdprService.withdrawConsent([purpose]);
      } else {
        await gdprService.giveConsent(ConsentRequest(
          purposes: [purpose],
          version: '1.0',
        ));
      }

      // Refresh the consents
      ref.refresh(userConsentsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCurrentlyActive 
                  ? AppLocalizations.of(context)!.consentWithdrawn
                  : AppLocalizations.of(context)!.consentGiven,
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.consentUpdateError),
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

  Future<void> _revokeAllOptionalConsents() async {
    setState(() => _isLoading = true);

    try {
      final gdprService = ref.read(gdprServiceProvider);
      final optionalPurposes = ProcessingPurpose.values
          .where((p) => p != ProcessingPurpose.essential)
          .toList();

      await gdprService.withdrawConsent(optionalPurposes);

      // Refresh the consents
      ref.refresh(userConsentsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.allOptionalConsentsRevoked),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.consentUpdateError),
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

  void _showConsentDialog() {
    showConsentDialog(
      context,
      requiredPurposes: ProcessingPurpose.values,
      title: AppLocalizations.of(context)!.updateConsents,
      description: AppLocalizations.of(context)!.updateConsentsDescription,
      onConsentGiven: () {
        ref.refresh(userConsentsProvider);
      },
    );
  }
}