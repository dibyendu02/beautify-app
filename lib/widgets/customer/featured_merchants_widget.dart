import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';

class FeaturedMerchantsWidget extends StatelessWidget {
  const FeaturedMerchantsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Mock data - in real app, this would come from API
    final merchants = [
      {
        'id': '1',
        'name': 'Elite Beauty Salon',
        'address': 'Tallinn City Center',
        'rating': 4.8,
        'reviews': 124,
        'distance': '0.8 km',
        'image': 'assets/images/salon1.jpg',
        'featured': true,
        'services': ['Hair Care', 'Facial', 'Massage']
      },
      {
        'id': '2',
        'name': 'Luxury Spa & Wellness',
        'address': 'Kristiine Centre',
        'rating': 4.9,
        'reviews': 89,
        'distance': '1.2 km',
        'image': 'assets/images/salon2.jpg',
        'featured': true,
        'services': ['Spa', 'Massage', 'Nails']
      },
      {
        'id': '3',
        'name': 'Modern Hair Studio',
        'address': 'Old Town',
        'rating': 4.7,
        'reviews': 156,
        'distance': '2.1 km',
        'image': 'assets/images/salon3.jpg',
        'featured': false,
        'services': ['Hair Care', 'Makeup']
      },
    ];

    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: merchants.length,
        itemBuilder: (context, index) {
          final merchant = merchants[index];
          return Container(
            width: 250,
            margin: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => context.go('/merchant/${merchant['id']}'),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      spreadRadius: 1,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image with featured badge
                    Stack(
                      children: [
                        Container(
                          height: 140,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              topRight: Radius.circular(15),
                            ),
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF8B5FBF).withValues(alpha: 0.3),
                                const Color(0xFF051850).withValues(alpha: 0.3),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Icon(
                            Icons.store,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        if (merchant['featured'] as bool)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF9800),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l10n.language == 'Language' ? 'Featured' : 'Esile tõstetud',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              merchant['distance'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            merchant['name'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            merchant['address'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          
                          // Rating and reviews
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFFF9800),
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${merchant['rating']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${merchant['reviews']})',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          
                          // Services
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: (merchant['services'] as List<String>)
                                .take(2)
                                .map((service) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8B5FBF).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    service,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF8B5FBF),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}