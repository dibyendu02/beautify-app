import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/loyalty/providers/loyalty_providers.dart';
import '../../core/loyalty/models/loyalty_program.dart';

class PointsRedemptionWidget extends ConsumerStatefulWidget {
  final double orderAmount;
  final Function(int points, double discount) onPointsApplied;
  final VoidCallback onPointsRemoved;

  const PointsRedemptionWidget({
    Key? key,
    required this.orderAmount,
    required this.onPointsApplied,
    required this.onPointsRemoved,
  }) : super(key: key);

  @override
  ConsumerState<PointsRedemptionWidget> createState() => _PointsRedemptionWidgetState();
}

class _PointsRedemptionWidgetState extends ConsumerState<PointsRedemptionWidget> {
  final TextEditingController _pointsController = TextEditingController();
  bool _isExpanded = false;
  bool _isPointsApplied = false;

  @override
  void dispose() {
    _pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loyaltyStatus = ref.watch(loyaltyStatusProvider);
    final redemptionState = ref.watch(pointsRedemptionProvider);

    return loyaltyStatus.when(
      data: (status) => _buildRedemptionWidget(context, status, redemptionState),
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildRedemptionWidget(
    BuildContext context,
    LoyaltyStatus status,
    PointsRedemptionState redemptionState,
  ) {
    if (status.points.availablePoints < 100) {
      return const SizedBox(); // Don't show if less than minimum redemption
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.stars,
                      color: Colors.amber[600],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Use Loyalty Points',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${status.points.availablePoints} points available',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isPointsApplied)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '-\$${redemptionState.discountAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),

          // Expanded Content
          if (_isExpanded) ...[
            Divider(height: 1, color: Colors.grey[200]),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Points Input
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pointsController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Points to use',
                            hintText: 'Min 100 points',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _pointsController.clear();
                                _removePoints();
                              },
                            ),
                          ),
                          onChanged: (value) {
                            if (value.isNotEmpty) {
                              _calculateDiscount(int.tryParse(value) ?? 0);
                            } else {
                              _removePoints();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          final maxPoints = _calculateMaxUsablePoints(
                            status.points.availablePoints,
                            widget.orderAmount,
                          );
                          _pointsController.text = maxPoints.toString();
                          _calculateDiscount(maxPoints);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber[600],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Max'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Quick Select Options
                  Text(
                    'Quick Select:',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _getQuickSelectOptions(status.points.availablePoints)
                        .map((points) => ChoiceChip(
                              label: Text('$points pts'),
                              selected: _pointsController.text == points.toString(),
                              onSelected: (selected) {
                                if (selected) {
                                  _pointsController.text = points.toString();
                                  _calculateDiscount(points);
                                }
                              },
                              selectedColor: Colors.amber[200],
                              labelStyle: TextStyle(
                                color: _pointsController.text == points.toString()
                                    ? Colors.amber[800]
                                    : Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ))
                        .toList(),
                  ),

                  if (redemptionState.error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red[600], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              redemptionState.error!,
                              style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (redemptionState.canRedeem && redemptionState.discountAmount > 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green[600], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'You\'ll save \$${redemptionState.discountAmount.toStringAsFixed(2)} with ${redemptionState.selectedPoints} points',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Apply/Remove Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: redemptionState.isLoading
                          ? null
                          : _isPointsApplied
                              ? _removePoints
                              : _applyPoints,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isPointsApplied
                            ? Colors.red[600]
                            : Colors.amber[600],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: redemptionState.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              _isPointsApplied ? 'Remove Points' : 'Apply Points',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<int> _getQuickSelectOptions(int availablePoints) {
    final options = <int>[];
    final maxUsable = _calculateMaxUsablePoints(availablePoints, widget.orderAmount);
    
    for (final amount in [100, 250, 500, 1000]) {
      if (amount <= maxUsable) {
        options.add(amount);
      }
    }
    
    return options;
  }

  int _calculateMaxUsablePoints(int availablePoints, double orderAmount) {
    // Assuming 1 point = $0.01, and max 50% of order can be paid with points
    final maxPointsByOrder = (orderAmount * 0.5 * 100).toInt();
    return availablePoints < maxPointsByOrder ? availablePoints : maxPointsByOrder;
  }

  void _calculateDiscount(int points) {
    if (points >= 100) {
      ref.read(pointsRedemptionProvider.notifier).calculateDiscount(
        points,
        widget.orderAmount,
      );
    } else {
      ref.read(pointsRedemptionProvider.notifier).resetRedemption();
    }
  }

  void _applyPoints() {
    final redemptionState = ref.read(pointsRedemptionProvider);
    if (redemptionState.canRedeem && redemptionState.discountAmount > 0) {
      setState(() {
        _isPointsApplied = true;
        _isExpanded = false;
      });
      widget.onPointsApplied(
        redemptionState.selectedPoints,
        redemptionState.discountAmount,
      );
    }
  }

  void _removePoints() {
    setState(() {
      _isPointsApplied = false;
    });
    ref.read(pointsRedemptionProvider.notifier).resetRedemption();
    widget.onPointsRemoved();
  }
}