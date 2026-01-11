import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/app_localizations.dart';
import '../models/gdpr_models.dart';
import '../services/gdpr_service.dart';

class ConsentDialog extends ConsumerStatefulWidget {
  final List<ProcessingPurpose> requiredPurposes;
  final String? title;
  final String? description;
  final VoidCallback? onConsentGiven;
  final VoidCallback? onConsentDeclined;

  const ConsentDialog({
    Key? key,
    required this.requiredPurposes,
    this.title,
    this.description,
    this.onConsentGiven,
    this.onConsentDeclined,
  }) : super(key: key);

  @override
  ConsumerState<ConsentDialog> createState() => _ConsentDialogState();
}

class _ConsentDialogState extends ConsumerState<ConsentDialog> {
  Map<ProcessingPurpose, bool> _consents = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize consents - essential purposes are required
    for (final purpose in widget.requiredPurposes) {
      _consents[purpose] = purpose == ProcessingPurpose.essential;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        widget.title ?? l10n.gdprConsentRequired,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.description != null) ...[
              Text(
                widget.description!,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
            ],
            Text(
              l10n.gdprConsentPurposes,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...widget.requiredPurposes.map((purpose) => 
              _buildConsentTile(context, purpose),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.gdprConsentNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () {
            Navigator.of(context).pop(false);
            widget.onConsentDeclined?.call();
          },
          child: Text(l10n.decline),
        ),
        ElevatedButton(
          onPressed: _isLoading || !_canProceed() ? null : _giveConsent,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.acceptConsent),
        ),
      ],
    );
  }

  Widget _buildConsentTile(BuildContext context, ProcessingPurpose purpose) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isRequired = purpose == ProcessingPurpose.essential;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Checkbox(
            value: _consents[purpose] ?? false,
            onChanged: isRequired ? null : (value) {
              setState(() {
                _consents[purpose] = value ?? false;
              });
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _getPurposeTitle(l10n, purpose),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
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
                Text(
                  _getPurposeDescription(l10n, purpose),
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

  bool _canProceed() {
    // Essential purposes must be accepted
    for (final purpose in widget.requiredPurposes) {
      if (purpose == ProcessingPurpose.essential) {
        if (!(_consents[purpose] ?? false)) {
          return false;
        }
      }
    }
    return true;
  }

  Future<void> _giveConsent() async {
    setState(() => _isLoading = true);

    try {
      final gdprService = ref.read(gdprServiceProvider);
      final acceptedPurposes = _consents.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      await gdprService.giveConsent(ConsentRequest(
        purposes: acceptedPurposes,
        version: '1.0',
      ));

      if (mounted) {
        Navigator.of(context).pop(true);
        widget.onConsentGiven?.call();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.gdprConsentGiven),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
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

/// Shows a consent dialog and returns true if consent was given
Future<bool?> showConsentDialog(
  BuildContext context, {
  required List<ProcessingPurpose> requiredPurposes,
  String? title,
  String? description,
  VoidCallback? onConsentGiven,
  VoidCallback? onConsentDeclined,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ConsentDialog(
      requiredPurposes: requiredPurposes,
      title: title,
      description: description,
      onConsentGiven: onConsentGiven,
      onConsentDeclined: onConsentDeclined,
    ),
  );
}