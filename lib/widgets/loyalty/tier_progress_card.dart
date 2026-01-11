import 'package:flutter/material.dart';
import '../../core/loyalty/models/loyalty_program.dart';

class TierProgressCard extends StatelessWidget {
  final LoyaltyStatus status;

  const TierProgressCard({
    Key? key,
    required this.status,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasNextTier = status.nextTier != null;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hasNextTier ? 'Progress to ${status.nextTier!.name}' : 'Maximum Tier Reached!',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (hasNextTier)
                Text(
                  '${status.pointsToNextTier} points to go',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          if (hasNextTier) ...[
            // Progress Bar
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTierIndicator(
                      context,
                      status.currentTier,
                      isActive: true,
                    ),
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        child: LinearProgressIndicator(
                          value: status.progressToNextTier,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getTierColor(status.nextTier!.color),
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    _buildTierIndicator(
                      context,
                      status.nextTier!,
                      isActive: false,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Progress Text
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${status.currentTier.minPoints} pts',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '${status.nextTier!.minPoints} pts',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Next Tier Benefits Preview
            _buildNextTierBenefits(context),
          ] else ...[
            // Maximum tier reached
            _buildMaxTierReached(context),
          ],
        ],
      ),
    );
  }

  Widget _buildTierIndicator(
    BuildContext context,
    LoyaltyTier tier,
    {required bool isActive}
  ) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isActive ? _getTierColor(tier.color) : Colors.grey[300],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? _getTierColor(tier.color) : Colors.grey[400]!,
          width: 2,
        ),
      ),
      child: Icon(
        _getTierIcon(tier.icon),
        color: isActive ? Colors.white : Colors.grey[600],
        size: 20,
      ),
    );
  }

  Widget _buildNextTierBenefits(BuildContext context) {
    final nextTier = status.nextTier!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Unlock ${nextTier.name} Benefits:',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: _getTierColor(nextTier.color),
          ),
        ),
        const SizedBox(height: 8),
        ...nextTier.benefits.take(3).map((benefit) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Icon(
                  Icons.star,
                  size: 16,
                  color: _getTierColor(nextTier.color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    benefit,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        
        if (nextTier.benefits.length > 3)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '+${nextTier.benefits.length - 3} more benefits',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _getTierColor(nextTier.color),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMaxTierReached(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: _getTierColor(status.currentTier.color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Icon(
            Icons.emoji_events,
            size: 40,
            color: _getTierColor(status.currentTier.color),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Congratulations!',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: _getTierColor(status.currentTier.color),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'You have reached the highest tier in our loyalty program. Keep earning points to enjoy exclusive benefits!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Color _getTierColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'bronze':
        return const Color(0xFFCD7F32);
      case 'silver':
        return const Color(0xFF999999);
      case 'gold':
        return const Color(0xFFFFD700);
      case 'platinum':
        return const Color(0xFF666666);
      case 'diamond':
        return const Color(0xFF00BFFF);
      default:
        return Colors.blue;
    }
  }

  IconData _getTierIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'star':
        return Icons.star;
      case 'diamond':
        return Icons.diamond;
      case 'crown':
        return Icons.workspace_premium;
      case 'trophy':
        return Icons.emoji_events;
      case 'medal':
        return Icons.military_tech;
      default:
        return Icons.star;
    }
  }
}