import 'package:flutter/material.dart';
import '../../core/loyalty/models/loyalty_program.dart';

class RewardCard extends StatelessWidget {
  final Reward reward;
  final VoidCallback onRedeem;

  const RewardCard({
    Key? key,
    required this.reward,
    required this.onRedeem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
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
          // Reward Image
          if (reward.imageUrl != null)
            Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                image: DecorationImage(
                  image: NetworkImage(reward.imageUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _getCategoryColor(reward.category),
                    _getCategoryColor(reward.category).withOpacity(0.7),
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  _getCategoryIcon(reward.category),
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),

          // Reward Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Reward Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reward.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            reward.formattedDiscount,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.green[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Points Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber[200]!),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.stars,
                            size: 16,
                            color: Colors.amber[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${reward.pointsRequired}',
                            style: TextStyle(
                              color: Colors.amber[800],
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Description
                Text(
                  reward.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 16),

                // Reward Details
                _buildRewardDetails(context),

                const SizedBox(height: 16),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: reward.isAvailable ? onRedeem : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: reward.isAvailable 
                          ? Theme.of(context).primaryColor 
                          : Colors.grey[300],
                      foregroundColor: reward.isAvailable 
                          ? Colors.white 
                          : Colors.grey[600],
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      reward.isAvailable ? 'Redeem Reward' : 'Not Available',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardDetails(BuildContext context) {
    return Column(
      children: [
        // Terms and Conditions
        if (reward.minOrderAmount != null)
          _buildDetailRow(
            context,
            icon: Icons.shopping_cart,
            label: 'Min. order',
            value: '\$${reward.minOrderAmount!.toStringAsFixed(2)}',
          ),
        
        if (reward.maxDiscount != null)
          _buildDetailRow(
            context,
            icon: Icons.money_off,
            label: 'Max. discount',
            value: '\$${reward.maxDiscount!.toStringAsFixed(2)}',
          ),

        if (reward.validUntil != null)
          _buildDetailRow(
            context,
            icon: Icons.schedule,
            label: 'Valid until',
            value: _formatDate(reward.validUntil!),
          ),

        if (reward.usageLimit != null)
          _buildDetailRow(
            context,
            icon: Icons.repeat,
            label: 'Usage limit',
            value: '${reward.usageLimit! - reward.timesUsed} remaining',
          ),
      ],
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'discounts':
        return Colors.green;
      case 'services':
        return Colors.blue;
      case 'products':
        return Colors.purple;
      case 'experiences':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'discounts':
        return Icons.local_offer;
      case 'services':
        return Icons.spa;
      case 'products':
        return Icons.shopping_bag;
      case 'experiences':
        return Icons.stars;
      default:
        return Icons.card_giftcard;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}