import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';

class ServiceDiscoveryWidget extends ConsumerStatefulWidget {
  const ServiceDiscoveryWidget({super.key});

  @override
  ConsumerState<ServiceDiscoveryWidget> createState() => _ServiceDiscoveryWidgetState();
}

class _ServiceDiscoveryWidgetState extends ConsumerState<ServiceDiscoveryWidget> {
  String selectedCategory = 'all';
  String selectedLocation = 'nearby';
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Mock data - would come from API in real app
    final services = [
      {
        'id': '1',
        'name': 'Classic Hair Cut',
        'merchantName': 'Elite Beauty Salon',
        'price': 35.00,
        'duration': 45,
        'rating': 4.8,
        'reviews': 124,
        'distance': '0.8 km',
        'category': 'hair',
        'image': 'assets/images/service1.jpg',
        'isPopular': true
      },
      {
        'id': '2',
        'name': 'Deep Cleansing Facial',
        'merchantName': 'Luxury Spa',
        'price': 75.00,
        'duration': 90,
        'rating': 4.9,
        'reviews': 89,
        'distance': '1.2 km',
        'category': 'facial',
        'image': 'assets/images/service2.jpg',
        'isPopular': false
      },
      {
        'id': '3',
        'name': 'Relaxing Massage',
        'merchantName': 'Wellness Center',
        'price': 60.00,
        'duration': 60,
        'rating': 4.7,
        'reviews': 156,
        'distance': '2.1 km',
        'category': 'massage',
        'image': 'assets/images/service3.jpg',
        'isPopular': true
      },
    ];

    final filteredServices = services.where((service) {
      if (selectedCategory != 'all' && service['category'] != selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter Section
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(l10n.language == 'Language' ? 'All Categories' : 'Kõik kategooriad'),
                      ),
                      DropdownMenuItem(
                        value: 'hair',
                        child: Text(l10n.language == 'Language' ? 'Hair Care' : 'Juukseteenused'),
                      ),
                      DropdownMenuItem(
                        value: 'facial',
                        child: Text(l10n.language == 'Language' ? 'Facial' : 'Näoteenus'),
                      ),
                      DropdownMenuItem(
                        value: 'massage',
                        child: Text(l10n.language == 'Language' ? 'Massage' : 'Massaaž'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5FBF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.tune,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Services List
        ...filteredServices.map((service) => Container(
          margin: const EdgeInsets.only(bottom: 16),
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
          child: InkWell(
            onTap: () => context.go('/service/${service['id']}'),
            borderRadius: BorderRadius.circular(15),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Service Image
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF8B5FBF).withValues(alpha: 0.3),
                          const Color(0xFF051850).withValues(alpha: 0.3),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.spa,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Service Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                service['name'] as String,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            if (service['isPopular'] as bool)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF9800),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  l10n.language == 'Language' ? 'Popular' : 'Populaarne',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 4),
                        
                        Text(
                          service['merchantName'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Color(0xFFFF9800),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${service['rating']}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${service['reviews']})',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 2),
                            Text(
                              service['distance'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '€${(service['price'] as double).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF8B5FBF),
                                  ),
                                ),
                                Text(
                                  '${service['duration']} min',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              onPressed: () => context.go('/booking/create/${service['id']}'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B5FBF),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                              child: Text(
                                l10n.language == 'Language' ? 'Book' : 'Broneeri',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )).toList(),

        // Load More Button
        if (filteredServices.isNotEmpty)
          Center(
            child: TextButton(
              onPressed: () => context.go('/services'),
              child: Text(
                l10n.language == 'Language' ? 'View All Services' : 'Vaata kõiki teenuseid',
                style: const TextStyle(
                  color: Color(0xFF8B5FBF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}