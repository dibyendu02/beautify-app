import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_localizations.dart';
import '../../core/gdpr/models/gdpr_models.dart';
import '../../core/gdpr/services/gdpr_service.dart';

class PrivacyPolicyScreen extends ConsumerStatefulWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends ConsumerState<PrivacyPolicyScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    _scrollController.addListener(() {
      final showBackToTop = _scrollController.offset > 200;
      if (showBackToTop != _showBackToTop) {
        setState(() => _showBackToTop = showBackToTop);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final privacyPolicyAsync = ref.watch(privacyPolicyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.viewPrivacyPolicy),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        actions: [
          IconButton(
            onPressed: () => _showSearchDialog(context),
            icon: const Icon(Icons.search),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'copy_link',
                child: Row(
                  children: [
                    const Icon(Icons.link),
                    const SizedBox(width: 8),
                    Text(l10n.copyLink ?? 'Copy Link'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    const Icon(Icons.share),
                    const SizedBox(width: 8),
                    Text(l10n.share ?? 'Share'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'text_size',
                child: Row(
                  children: [
                    const Icon(Icons.text_fields),
                    const SizedBox(width: 8),
                    Text(l10n.textSize ?? 'Text Size'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.privacyPolicy ?? 'Privacy Policy'),
            Tab(text: l10n.terms ?? 'Terms of Service'),
            Tab(text: l10n.dataProcessing ?? 'Data Processing'),
          ],
        ),
      ),
      body: privacyPolicyAsync.when(
        data: (policy) => _buildContent(context, l10n, theme, policy),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildError(context, l10n, error),
      ),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              onPressed: () {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              },
              child: const Icon(Icons.keyboard_arrow_up),
            )
          : null,
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    PrivacyPolicy policy,
  ) {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildPrivacyPolicyTab(context, l10n, theme, policy),
        _buildTermsOfServiceTab(context, l10n, theme),
        _buildDataProcessingTab(context, l10n, theme),
      ],
    );
  }

  Widget _buildPrivacyPolicyTab(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    PrivacyPolicy policy,
  ) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPolicyHeader(context, l10n, theme, policy),
          const SizedBox(height: 24),
          _buildTableOfContents(context, l10n, theme),
          const SizedBox(height: 32),
          _buildPolicyContent(context, l10n, theme, policy),
          const SizedBox(height: 32),
          _buildContactSection(context, l10n, theme),
        ],
      ),
    );
  }

  Widget _buildPolicyHeader(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    PrivacyPolicy policy,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.policy,
                color: theme.colorScheme.primary,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  policy.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPolicyMetadata(context, l10n, theme, policy),
        ],
      ),
    );
  }

  Widget _buildPolicyMetadata(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    PrivacyPolicy policy,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Version',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              policy.version,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Effective Date',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              _formatDate(policy.effectiveDate),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Last Updated',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              _formatDate(policy.updatedAt),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTableOfContents(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final sections = [
      'Information We Collect',
      'How We Use Your Information',
      'Information Sharing and Disclosure',
      'Data Retention',
      'Your Rights and Choices',
      'Security Measures',
      'International Data Transfers',
      'Changes to This Policy',
      'Contact Information',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Table of Contents',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...sections.asMap().entries.map((entry) {
            final index = entry.key + 1;
            final section = entry.value;
            
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: InkWell(
                onTap: () => _scrollToSection(index),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  child: Row(
                    children: [
                      Text(
                        '$index.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          section,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPolicyContent(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    PrivacyPolicy policy,
  ) {
    // In a real app, you would parse the policy content from HTML or Markdown
    // For this example, we'll show structured content
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection(
          theme,
          '1. Information We Collect',
          [
            'Personal Information: Name, email address, phone number, and payment information when you create an account or make a booking.',
            'Usage Information: How you interact with our app, including pages visited, features used, and time spent.',
            'Device Information: Device type, operating system, unique device identifiers, and mobile network information.',
            'Location Information: Your precise location when you enable location services to find nearby beauty services.',
          ],
        ),
        _buildSection(
          theme,
          '2. How We Use Your Information',
          [
            'Provide and improve our services, including booking management and customer support.',
            'Personalize your experience with relevant recommendations and content.',
            'Process payments and send booking confirmations and reminders.',
            'Communicate with you about your account, bookings, and promotional offers (with your consent).',
            'Analyze usage patterns to improve app performance and develop new features.',
            'Ensure security and prevent fraud or abuse of our services.',
          ],
        ),
        _buildSection(
          theme,
          '3. Information Sharing and Disclosure',
          [
            'Service Providers: We share information with beauty service providers to facilitate your bookings.',
            'Third-Party Services: We use trusted partners for payment processing, analytics, and customer support.',
            'Legal Requirements: We may disclose information when required by law or to protect our rights and safety.',
            'Business Transfers: Information may be transferred in connection with mergers, acquisitions, or asset sales.',
          ],
        ),
        _buildSection(
          theme,
          '4. Your Rights and Choices',
          [
            'Access: Request a copy of your personal data we hold.',
            'Rectification: Request correction of inaccurate or incomplete information.',
            'Erasure: Request deletion of your personal data, subject to legal retention requirements.',
            'Portability: Request transfer of your data to another service provider.',
            'Restriction: Request limitation of data processing in certain circumstances.',
            'Objection: Object to processing based on legitimate interests or for marketing purposes.',
          ],
        ),
      ],
    );
  }

  Widget _buildSection(ThemeData theme, String title, List<String> content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        ...content.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildContactSection(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Us',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'If you have any questions about this Privacy Policy or our data practices, please contact us:',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _buildContactItem(
            theme,
            Icons.email,
            'Email',
            'privacy@beautify.com',
            () => _copyToClipboard('privacy@beautify.com'),
          ),
          _buildContactItem(
            theme,
            Icons.location_on,
            'Address',
            '123 Beauty Street, City, Country',
            null,
          ),
          _buildContactItem(
            theme,
            Icons.phone,
            'Phone',
            '+1 (555) 123-4567',
            () => _copyToClipboard('+1 (555) 123-4567'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(
    ThemeData theme,
    IconData icon,
    String label,
    String value,
    VoidCallback? onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(
                icon,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: onTap != null ? theme.colorScheme.primary : null,
                    ),
                  ),
                ],
              ),
              if (onTap != null) ...[
                const Spacer(),
                Icon(
                  Icons.copy,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTermsOfServiceTab(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return const Center(
      child: Text('Terms of Service content would go here'),
    );
  }

  Widget _buildDataProcessingTab(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return const Center(
      child: Text('Data Processing information would go here'),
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
              'Error loading privacy policy',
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
              onPressed: () => ref.refresh(privacyPolicyProvider),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _scrollToSection(int sectionIndex) {
    // In a real implementation, you would scroll to the specific section
    // For now, we'll just scroll down a bit
    _scrollController.animateTo(
      200.0 * sectionIndex,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'copy_link':
        _copyToClipboard('https://beautify.com/privacy-policy');
        break;
      case 'share':
        // Share functionality would go here
        break;
      case 'text_size':
        _showTextSizeDialog();
        break;
    }
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Policy'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Enter search term...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showTextSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Text Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Small'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              title: const Text('Medium'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              title: const Text('Large'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied to clipboard: $text'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}