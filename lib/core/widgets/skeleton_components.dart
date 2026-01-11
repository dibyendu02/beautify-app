import 'package:flutter/material.dart';
import 'skeleton_loader.dart';

/// Skeleton for salon/merchant card
class SkeletonSalonCard extends StatelessWidget {
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;

  const SkeletonSalonCard({
    super.key,
    this.width,
    this.height,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 160,
      height: height ?? 240,
      margin: margin ?? const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SkeletonLoader(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image skeleton
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
            ),
            // Content skeleton
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title lines
                    Container(
                      height: 14,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 12,
                      width: 70,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Rating row
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          height: 10,
                          width: 30,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          height: 10,
                          width: 25,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Distance row
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          height: 10,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for service item in lists
class SkeletonServiceItem extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const SkeletonServiceItem({
    super.key,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Container(
        margin: margin ?? const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            // Service icon
            SkeletonBox(
              width: 48,
              height: 48,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(width: 12),
            // Service details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonLine(height: 16, width: 140),
                  const SizedBox(height: 6),
                  const SkeletonLine(height: 12, width: 200),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SkeletonCircle(radius: 6),
                      const SizedBox(width: 4),
                      const SkeletonLine(height: 10, width: 50),
                      const SizedBox(width: 16),
                      const SkeletonLine(height: 14, width: 40),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for chat message
class SkeletonChatMessage extends StatelessWidget {
  final bool isFromUser;
  final EdgeInsetsGeometry? margin;

  const SkeletonChatMessage({
    super.key,
    this.isFromUser = false,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Container(
        margin: margin ?? const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisAlignment: isFromUser 
              ? MainAxisAlignment.end 
              : MainAxisAlignment.start,
          children: [
            if (!isFromUser) ...[
              SkeletonCircle(radius: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(12),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SkeletonLine(
                      height: 12,
                      width: isFromUser ? 100 : 120,
                    ),
                    const SizedBox(height: 4),
                    SkeletonLine(
                      height: 12,
                      width: isFromUser ? 80 : 150,
                    ),
                  ],
                ),
              ),
            ),
            if (isFromUser) ...[
              const SizedBox(width: 8),
              SkeletonCircle(radius: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Skeleton for booking item
class SkeletonBookingItem extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const SkeletonBookingItem({
    super.key,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Container(
        margin: margin ?? const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                SkeletonBox(
                  width: 60,
                  height: 60,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SkeletonLine(height: 16, width: 140),
                      const SizedBox(height: 4),
                      const SkeletonLine(height: 12, width: 100),
                      const SizedBox(height: 4),
                      const SkeletonLine(height: 10, width: 80),
                    ],
                  ),
                ),
                SkeletonBox(
                  width: 60,
                  height: 24,
                  borderRadius: BorderRadius.circular(12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Details section
            const SkeletonLine(height: 12, width: 200),
            const SizedBox(height: 8),
            Row(
              children: [
                const SkeletonLine(height: 12, width: 80),
                const SizedBox(width: 20),
                const SkeletonLine(height: 12, width: 60),
                const Spacer(),
                const SkeletonLine(height: 14, width: 50),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for profile header
class SkeletonProfileHeader extends StatelessWidget {
  const SkeletonProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile picture
            SkeletonCircle(radius: 50),
            const SizedBox(height: 16),
            // Name
            const SkeletonLine(height: 20, width: 150),
            const SizedBox(height: 8),
            // Email/phone
            const SkeletonLine(height: 14, width: 200),
            const SizedBox(height: 16),
            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const SkeletonLine(height: 16, width: 30),
                    const SizedBox(height: 4),
                    const SkeletonLine(height: 12, width: 60),
                  ],
                ),
                Column(
                  children: [
                    const SkeletonLine(height: 16, width: 30),
                    const SizedBox(height: 4),
                    const SkeletonLine(height: 12, width: 60),
                  ],
                ),
                Column(
                  children: [
                    const SkeletonLine(height: 16, width: 30),
                    const SizedBox(height: 4),
                    const SkeletonLine(height: 12, width: 60),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for horizontal list
class SkeletonHorizontalList extends StatelessWidget {
  final String? title;
  final int itemCount;

  const SkeletonHorizontalList({
    super.key,
    this.title,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SkeletonLoader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: title!.length * 8.0,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              return const SkeletonSalonCard();
            },
          ),
        ),
      ],
    );
  }
}