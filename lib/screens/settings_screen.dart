import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../core/navigation/navigation_helpers.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _locationServices = true;
  bool _darkMode = false;
  String _language = 'English';
  String _currency = 'USD';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF051850),
              Color(0xFF630164),
              Color(0xFF6437B2),
            ],
            stops: [0.0, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    child: _buildSettingsList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.safeGoBack(fallbackRoute: '/customer-home'),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.settings,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Settings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
            'Notifications',
            [
              _buildSwitchTile(
                'Push Notifications',
                'Receive booking updates and promotions',
                _pushNotifications,
                (value) => setState(() => _pushNotifications = value),
                Icons.notifications_outlined,
              ),
              _buildSwitchTile(
                'Email Notifications',
                'Get updates via email',
                _emailNotifications,
                (value) => setState(() => _emailNotifications = value),
                Icons.email_outlined,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSection(
            'Privacy & Permissions',
            [
              _buildSwitchTile(
                'Location Services',
                'Find nearby salons and services',
                _locationServices,
                (value) => setState(() => _locationServices = value),
                Icons.location_on_outlined,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSection(
            'App Preferences',
            [
              _buildDropdownTile(
                'Language',
                _language,
                ['English', 'Spanish', 'French', 'German'],
                (value) => setState(() => _language = value!),
                Icons.language,
              ),
              _buildDropdownTile(
                'Currency',
                _currency,
                ['USD', 'EUR', 'GBP', 'CAD'],
                (value) => setState(() => _currency = value!),
                Icons.attach_money,
              ),
              _buildSwitchTile(
                'Dark Mode',
                'Use dark theme',
                _darkMode,
                (value) => setState(() => _darkMode = value),
                Icons.dark_mode_outlined,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSection(
            'Account',
            [
              _buildNavigationTile(
                'Payment Methods',
                'Manage your cards and payment options',
                Icons.credit_card,
                () => _showComingSoon('Payment Methods'),
              ),
              _buildNavigationTile(
                'Privacy Policy',
                'Read our privacy policy',
                Icons.privacy_tip_outlined,
                () => _showComingSoon('Privacy Policy'),
              ),
              _buildNavigationTile(
                'Terms of Service',
                'Read our terms and conditions',
                Icons.article_outlined,
                () => _showComingSoon('Terms of Service'),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSection(
            'Support',
            [
              _buildNavigationTile(
                'Help Center',
                'Get help and find answers',
                Icons.help_outline,
                () => context.go('/help-support'),
              ),
              _buildNavigationTile(
                'Contact Us',
                'Reach out to our support team',
                Icons.contact_support,
                () => context.go('/help-support'),
              ),
              _buildNavigationTile(
                'Rate the App',
                'Share your feedback on the app store',
                Icons.star_outline,
                () => _showComingSoon('App Rating'),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          _buildSection(
            'About',
            [
              _buildInfoTile('App Version', '1.0.0'),
              _buildInfoTile('Build Number', '100'),
            ],
          ),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.h6.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.primary,
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: DropdownButton<String>(
        value: value,
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(option),
          );
        }).toList(),
        onChanged: onChanged,
        underline: const SizedBox(),
      ),
    );
  }

  Widget _buildNavigationTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(
        title,
        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: Text(
        value,
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: AppColors.info,
      ),
    );
  }
}