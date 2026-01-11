import 'package:flutter/material.dart';
import '../../core/loyalty/models/referral.dart';

class ShareOptionsCard extends StatelessWidget {
  final ReferralCode referralCode;
  final Function(String platform) onPlatformShare;

  const ShareOptionsCard({
    Key? key,
    required this.referralCode,
    required this.onPlatformShare,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share Your Code',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how you want to share your referral code:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(height: 20),

          // Share Options Grid
          Row(
            children: [
              Expanded(
                child: _buildShareOption(
                  context,
                  platform: 'whatsapp',
                  label: 'WhatsApp',
                  icon: Icons.chat,
                  color: Colors.green[600]!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShareOption(
                  context,
                  platform: 'sms',
                  label: 'SMS',
                  icon: Icons.sms,
                  color: Colors.blue[600]!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShareOption(
                  context,
                  platform: 'email',
                  label: 'Email',
                  icon: Icons.email,
                  color: Colors.red[600]!,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildShareOption(
                  context,
                  platform: 'instagram',
                  label: 'Instagram',
                  icon: Icons.camera_alt,
                  color: Colors.purple[600]!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShareOption(
                  context,
                  platform: 'facebook',
                  label: 'Facebook',
                  icon: Icons.facebook,
                  color: Colors.indigo[600]!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShareOption(
                  context,
                  platform: 'more',
                  label: 'More',
                  icon: Icons.more_horiz,
                  color: Colors.grey[600]!,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Share Tips
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Colors.blue[600],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sharing Tips',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.blue[800],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTip(
                  context,
                  '• Share with friends and family who love beauty services',
                ),
                _buildTip(
                  context,
                  '• Mention the benefits they\'ll receive (200 points)',
                ),
                _buildTip(
                  context,
                  '• Share in beauty-focused groups or communities',
                ),
                _buildTip(
                  context,
                  '• Include a personal message about your experience',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareOption(
    BuildContext context, {
    required String platform,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () => onPlatformShare(platform),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(BuildContext context, String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        tip,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.blue[700],
        ),
      ),
    );
  }
}