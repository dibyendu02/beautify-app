import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/language_selector.dart';

class MerchantSettingsScreen extends ConsumerWidget {
  const MerchantSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: Text(
          l10n.settings,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [
          LanguageSwitcher(),
          SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            _buildSection(
              context: context,
              title: l10n.profile,
              icon: Icons.person_outline,
              children: [
                _buildSettingsItem(
                  icon: Icons.edit_outlined,
                  title: l10n.editProfile,
                  subtitle: l10n.personalInfo,
                  onTap: () => context.go('/merchant/profile/edit'),
                ),
                _buildSettingsItem(
                  icon: Icons.business_outlined,
                  title: l10n.businessProfile,
                  subtitle: l10n.businessName,
                  onTap: () => context.go('/merchant/business/profile'),
                ),
                _buildSettingsItem(
                  icon: Icons.security_outlined,
                  title: l10n.changePassword,
                  subtitle: l10n.language == 'Language' 
                      ? 'Update your account password'
                      : 'Uuenda oma konto parooli',
                  onTap: () => context.go('/change-password'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Business Section
            _buildSection(
              context: context,
              title: l10n.businessProfile,
              icon: Icons.store_outlined,
              children: [
                _buildSettingsItem(
                  icon: Icons.schedule_outlined,
                  title: l10n.workingHours,
                  subtitle: l10n.availability,
                  onTap: () => context.go('/merchant/working-hours'),
                ),
                _buildSettingsItem(
                  icon: Icons.room_service_outlined,
                  title: l10n.services,
                  subtitle: l10n.language == 'Language' 
                      ? 'Manage your services'
                      : 'Halda oma teenuseid',
                  onTap: () => context.go('/merchant/services'),
                ),
                _buildSettingsItem(
                  icon: Icons.image_outlined,
                  title: l10n.businessImages,
                  subtitle: l10n.language == 'Language' 
                      ? 'Update business photos'
                      : 'Uuenda äri fotosid',
                  onTap: () => context.go('/merchant/gallery'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Preferences Section
            _buildSection(
              context: context,
              title: l10n.language == 'Language' ? 'Preferences' : 'Eelistused',
              icon: Icons.tune_outlined,
              children: [
                _buildSettingsItem(
                  icon: Icons.language_outlined,
                  title: l10n.language,
                  subtitle: l10n.language == 'Language' 
                      ? 'Choose your language'
                      : 'Vali oma keel',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(
                          title: Text(l10n.language),
                        ),
                        body: const Padding(
                          padding: EdgeInsets.all(16),
                          child: LanguageSelector(),
                        ),
                      ),
                    ),
                  ),
                ),
                _buildSettingsItem(
                  icon: Icons.notifications_outlined,
                  title: l10n.notifications,
                  subtitle: l10n.notificationSettings,
                  onTap: () => context.go('/merchant/notifications'),
                ),
                _buildSettingsItem(
                  icon: Icons.analytics_outlined,
                  title: l10n.analytics,
                  subtitle: l10n.language == 'Language' 
                      ? 'View your business insights'
                      : 'Vaata oma äri ülevaateid',
                  onTap: () => context.go('/merchant/analytics'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Support Section
            _buildSection(
              context: context,
              title: l10n.support,
              icon: Icons.help_outline,
              children: [
                _buildSettingsItem(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.privacy,
                  subtitle: l10n.language == 'Language' 
                      ? 'Privacy policy'
                      : 'Privaatsuspoliitika',
                  onTap: () => context.go('/privacy'),
                ),
                _buildSettingsItem(
                  icon: Icons.description_outlined,
                  title: l10n.terms,
                  subtitle: l10n.language == 'Language' 
                      ? 'Terms of service'
                      : 'Kasutustingimused',
                  onTap: () => context.go('/terms'),
                ),
                _buildSettingsItem(
                  icon: Icons.info_outlined,
                  title: l10n.about,
                  subtitle: '${l10n.version} 1.0.0',
                  onTap: () => context.go('/about'),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Logout Button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!, width: 1),
              ),
              child: InkWell(
                onTap: () {
                  // Show logout confirmation dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(l10n.logout),
                      content: Text(
                        l10n.language == 'Language' 
                            ? 'Are you sure you want to logout?'
                            : 'Kas olete kindel, et soovite välja logida?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l10n.cancel),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            // Handle logout
                            context.go('/auth/login');
                          },
                          child: Text(
                            l10n.logout,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.exit_to_app_outlined,
                        color: Colors.red[700],
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.logout,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[700],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.language == 'Language' 
                                ? 'Sign out of your account'
                                : 'Logi oma kontost välja',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.red[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5FBF).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF8B5FBF),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.grey[700],
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }
}