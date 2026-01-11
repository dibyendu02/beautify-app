import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../core/gdpr/models/gdpr_models.dart';
import '../../core/gdpr/services/gdpr_service.dart';

class PrivacySettingsScreen extends ConsumerStatefulWidget {
  const PrivacySettingsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends ConsumerState<PrivacySettingsScreen> {
  PrivacySettings? _settings;
  bool _isLoading = false;
  bool _hasChanges = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final privacySettingsAsync = ref.watch(privacySettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacySettings),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        actions: [
          if (_hasChanges)
            IconButton(
              onPressed: _isLoading ? null : _saveSettings,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
            ),
        ],
      ),
      body: privacySettingsAsync.when(
        data: (settings) {
          if (_settings == null) {
            _settings = settings;
          }
          return _buildContent(context, l10n, theme);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildError(context, l10n, error),
      ),
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, l10n.marketingCommunications, Icons.campaign),
          _buildSettingTile(
            context,
            l10n.emailMarketing,
            l10n.emailMarketingDescription,
            _settings!.emailMarketing,
            (value) => _updateSetting((s) => s.copyWith(emailMarketing: value)),
          ),
          _buildSettingTile(
            context,
            l10n.smsMarketing,
            l10n.smsMarketingDescription,
            _settings!.smsMarketing,
            (value) => _updateSetting((s) => s.copyWith(smsMarketing: value)),
          ),
          _buildSettingTile(
            context,
            l10n.pushNotifications,
            l10n.pushNotificationsDescription,
            _settings!.pushNotifications,
            (value) => _updateSetting((s) => s.copyWith(pushNotifications: value)),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, l10n.dataProcessing, Icons.data_usage),
          _buildSettingTile(
            context,
            l10n.analyticsProcessing,
            l10n.analyticsProcessingDescription,
            _settings!.dataProcessingAnalytics,
            (value) => _updateSetting((s) => s.copyWith(dataProcessingAnalytics: value)),
          ),
          _buildSettingTile(
            context,
            l10n.personalizationProcessing,
            l10n.personalizationProcessingDescription,
            _settings!.dataProcessingPersonalization,
            (value) => _updateSetting((s) => s.copyWith(dataProcessingPersonalization: value)),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, l10n.locationAndSocial, Icons.location_on),
          _buildSettingTile(
            context,
            l10n.locationTracking,
            l10n.locationTrackingDescription,
            _settings!.locationTracking,
            (value) => _updateSetting((s) => s.copyWith(locationTracking: value)),
          ),
          _buildSettingTile(
            context,
            l10n.socialMediaIntegration,
            l10n.socialMediaIntegrationDescription,
            _settings!.socialMediaIntegration,
            (value) => _updateSetting((s) => s.copyWith(socialMediaIntegration: value)),
          ),
          
          const SizedBox(height: 32),
          _buildActionsSection(context, l10n, theme),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String description,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.gdprActions,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        _buildActionTile(
          context,
          l10n.downloadMyData,
          l10n.downloadMyDataDescription,
          Icons.download,
          () => _navigateToDataExport(),
        ),
        _buildActionTile(
          context,
          l10n.correctMyData,
          l10n.correctMyDataDescription,
          Icons.edit,
          () => _navigateToDataCorrection(),
        ),
        _buildActionTile(
          context,
          l10n.deleteMyAccount,
          l10n.deleteMyAccountDescription,
          Icons.delete_forever,
          () => _navigateToAccountDeletion(),
          isDestructive: true,
        ),
        _buildActionTile(
          context,
          l10n.viewPrivacyPolicy,
          l10n.viewPrivacyPolicyDescription,
          Icons.policy,
          () => _navigateToPrivacyPolicy(),
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDestructive 
              ? theme.colorScheme.error.withOpacity(0.3)
              : theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? theme.colorScheme.error : theme.colorScheme.primary,
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDestructive ? theme.colorScheme.error : null,
          ),
        ),
        subtitle: Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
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
              l10n.errorLoadingPrivacySettings,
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
              onPressed: () => ref.refresh(privacySettingsProvider),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  void _updateSetting(PrivacySettings Function(PrivacySettings) updater) {
    setState(() {
      _settings = updater(_settings!);
      _hasChanges = true;
    });
  }

  Future<void> _saveSettings() async {
    if (_settings == null) return;

    setState(() => _isLoading = true);

    try {
      final updatedSettings = await ref.read(gdprServiceProvider).updatePrivacySettings(_settings!);
      
      setState(() {
        _settings = updatedSettings;
        _hasChanges = false;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.privacySettingsSaved),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }

      // Refresh the provider
      ref.refresh(privacySettingsProvider);
    } catch (e) {
      setState(() => _isLoading = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.privacySettingsError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _navigateToDataExport() {
    Navigator.of(context).pushNamed('/gdpr/data-export');
  }

  void _navigateToDataCorrection() {
    Navigator.of(context).pushNamed('/gdpr/data-correction');
  }

  void _navigateToAccountDeletion() {
    Navigator.of(context).pushNamed('/gdpr/account-deletion');
  }

  void _navigateToPrivacyPolicy() {
    Navigator.of(context).pushNamed('/gdpr/privacy-policy');
  }
}