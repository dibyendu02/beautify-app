import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Optimized category widget with RepaintBoundary for performance
/// Implements proper key management for efficient rebuilds
class OptimizedCategoryWidget extends StatelessWidget {
  final String label;
  final dynamic iconOrAsset;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const OptimizedCategoryWidget({
    super.key,
    required this.label,
    required this.iconOrAsset,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 16),
          child: Column(
            children: [
              // Icon container
              RepaintBoundary(
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? color : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? color : Colors.grey[300]!,
                      width: 2,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ] : null,
                  ),
                  child: _buildIcon(),
                ),
              ),
              const SizedBox(height: 8),
              // Label
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? color : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (iconOrAsset is String) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: SvgPicture.asset(
          'assets/icons/$iconOrAsset',
          colorFilter: ColorFilter.mode(
            isSelected ? Colors.white : Colors.grey[600]!,
            BlendMode.srcIn,
          ),
          // Fallback for missing SVG files
          placeholderBuilder: (context) => Icon(
            Icons.spa,
            color: isSelected ? Colors.white : Colors.grey[600],
            size: 24,
          ),
        ),
      );
    } else {
      return Icon(
        iconOrAsset as IconData,
        color: isSelected ? Colors.white : Colors.grey[600],
        size: 24,
      );
    }
  }
}