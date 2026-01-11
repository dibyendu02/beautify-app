import 'package:flutter/material.dart';
import '../../core/loyalty/models/referral.dart';

class ReferralStatsCard extends StatelessWidget {
  final ReferralStats stats;

  const ReferralStatsCard({
    Key? key,
    required this.stats,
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
            'Your Referral Impact',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 20),

          // Main Stats Grid
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  title: 'Total Referrals',
                  value: stats.totalReferrals.toString(),
                  color: Colors.blue,
                  icon: Icons.people,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  context,
                  title: 'Points Earned',
                  value: _formatNumber(stats.totalPointsEarned),
                  color: Colors.green,
                  icon: Icons.stars,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  title: 'Successful',
                  value: stats.successfulReferrals.toString(),
                  color: Colors.purple,
                  icon: Icons.check_circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  context,
                  title: 'This Month',
                  value: stats.thisMonthReferrals.toString(),
                  color: Colors.orange,
                  icon: Icons.calendar_month,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Conversion Rate
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.indigo[50]!,
                  Colors.indigo[100]!,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.indigo[600],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.trending_up,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conversion Rate',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.indigo[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(stats.conversionRate * 100).toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.indigo[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Conversion Rate Indicator
                _buildConversionIndicator(context, stats.conversionRate),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Progress to Next Milestone
          _buildMilestoneProgress(context),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversionIndicator(BuildContext context, double conversionRate) {
    Color indicatorColor;
    IconData indicatorIcon;
    
    if (conversionRate >= 0.7) {
      indicatorColor = Colors.green;
      indicatorIcon = Icons.trending_up;
    } else if (conversionRate >= 0.4) {
      indicatorColor = Colors.orange;
      indicatorIcon = Icons.trending_flat;
    } else {
      indicatorColor = Colors.red;
      indicatorIcon = Icons.trending_down;
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: indicatorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        indicatorIcon,
        color: indicatorColor,
        size: 20,
      ),
    );
  }

  Widget _buildMilestoneProgress(BuildContext context) {
    final milestones = [5, 10, 25, 50, 100];
    final currentReferrals = stats.successfulReferrals;
    
    int? nextMilestone;
    for (final milestone in milestones) {
      if (currentReferrals < milestone) {
        nextMilestone = milestone;
        break;
      }
    }

    if (nextMilestone == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Congratulations! You\'ve reached the highest milestone!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.amber[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final progress = currentReferrals / nextMilestone;
    final remaining = nextMilestone - currentReferrals;

    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Next Milestone',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.blue[800],
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$remaining more to $nextMilestone',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.blue[200],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            'Reach $nextMilestone successful referrals to unlock special rewards!',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.blue[600],
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return number.toString();
    }
  }
}