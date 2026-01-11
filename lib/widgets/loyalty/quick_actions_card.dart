import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class QuickActionsCard extends StatelessWidget {
  const QuickActionsCard({Key? key}) : super(key: key);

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
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),

          // Action Grid
          Row(
            children: [
              Expanded(
                child: _buildActionItem(
                  context,
                  icon: Icons.card_giftcard,
                  label: 'Browse Rewards',
                  color: Colors.purple,
                  onTap: () => context.push('/loyalty/rewards'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionItem(
                  context,
                  icon: Icons.share,
                  label: 'Refer Friends',
                  color: Colors.blue,
                  onTap: () => context.push('/referrals'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildActionItem(
                  context,
                  icon: Icons.history,
                  label: 'Points History',
                  color: Colors.green,
                  onTap: () => context.push('/loyalty/history'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionItem(
                  context,
                  icon: Icons.help_outline,
                  label: 'How it Works',
                  color: Colors.orange,
                  onTap: () => _showHowItWorks(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
          ),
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
              textAlign: TextAlign.center,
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

  void _showHowItWorks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),

                Text(
                  'How Loyalty Program Works',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 24),

                // Earning Points
                _buildHowItWorksSection(
                  context,
                  title: '💎 Earn Points',
                  items: [
                    'Book services and earn 1 point per \$1 spent',
                    'Get bonus points on your first booking',
                    'Earn extra points during special promotions',
                    'Refer friends and earn 500 points per referral',
                  ],
                ),

                const SizedBox(height: 20),

                // Using Points
                _buildHowItWorksSection(
                  context,
                  title: '🎁 Use Points',
                  items: [
                    '100 points = \$1 discount on your next booking',
                    'Redeem points for exclusive rewards',
                    'Get special tier-based discounts',
                    'Use points for premium add-on services',
                  ],
                ),

                const SizedBox(height: 20),

                // Tier Benefits
                _buildHowItWorksSection(
                  context,
                  title: '🏆 Tier Benefits',
                  items: [
                    'Bronze: 1x points, basic rewards',
                    'Silver: 1.2x points, early access to promotions',
                    'Gold: 1.5x points, priority booking, exclusive rewards',
                    'Platinum: 2x points, concierge service, VIP events',
                  ],
                ),

                const SizedBox(height: 20),

                // Important Notes
                _buildHowItWorksSection(
                  context,
                  title: '⚠️ Important Notes',
                  items: [
                    'Points expire after 12 months of inactivity',
                    'Minimum 100 points required for redemption',
                    'Points cannot be transferred between accounts',
                    'Some restrictions may apply to certain rewards',
                  ],
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Got it!'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHowItWorksSection(
    BuildContext context, {
    required String title,
    required List<String> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 6, right: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}