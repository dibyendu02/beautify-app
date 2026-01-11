import 'dart:math';
import 'package:flutter/material.dart';
import '../models/salon.dart';
import '../models/booking.dart';
import '../models/product.dart';

class DummyDataService {
  static final Random _random = Random();

  // Stock image URLs from Unsplash for beauty salons
  static const List<String> _salonImages = [
    'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1595475038665-3fa689ac86c6?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=400&h=300&fit=crop',
    'https://images.unsplash.com/photo-1559599101-f09722fb4948?w=400&h=300&fit=crop',
  ];

  // Beauty product images
  static const List<String> _productImages = [
    'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1625019030820-e4ed970a6c95?w=400&h=400&fit=crop',
  ];

  // Staff member avatars
  static const List<String> _staffImages = [
    'https://images.unsplash.com/photo-1494790108755-2616b612b47c?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=150&h=150&fit=crop&crop=face',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&h=150&fit=crop&crop=face',
  ];

  // Service images
  static const List<String> _serviceImages = [
    'https://images.unsplash.com/photo-1559599101-f09722fb4948?w=300&h=200&fit=crop',
    'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?w=300&h=200&fit=crop',
    'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=300&h=200&fit=crop',
    'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=300&h=200&fit=crop',
    'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=300&h=200&fit=crop',
    'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=300&h=200&fit=crop',
  ];

  static const List<String> _salonNames = [
    'Luxe Beauty Salon & Spa',
    'Elite Wellness Center',
    'Golden Glow Studio',
    'Serenity Beauty Lounge',
    'Crystal Clear Aesthetics',
    'Radiant Beauty Hub',
    'Pure Bliss Spa',
    'Glamour Palace',
    'Velvet Touch Salon',
    'Diamond Beauty Studio',
    'Pristine Beauty Bar',
    'Royal Treatment Spa',
    'Enchanted Beauty',
    'Platinum Hair & Beauty',
    'Oasis Beauty Retreat',
  ];

  static const List<String> _addresses = [
    '123 Main Street, Downtown',
    '456 Oak Avenue, City Center',
    '789 Pine Boulevard, Uptown',
    '321 Elm Street, Westside',
    '654 Maple Drive, Eastside',
    '987 Cedar Lane, Midtown',
    '147 Birch Road, Northside',
    '258 Willow Way, Southside',
    '369 Cherry Circle, Old Town',
    '741 Ash Avenue, New District',
  ];

  static const List<String> _firstNames = [
    'Emma', 'Sophia', 'Olivia', 'Isabella', 'Ava', 'Mia', 'Abigail', 'Emily',
    'Charlotte', 'Harper', 'Madison', 'Elizabeth', 'Avery', 'Sofia', 'Ella',
    'James', 'Robert', 'John', 'Michael', 'David', 'William', 'Richard',
    'Joseph', 'Thomas', 'Christopher', 'Charles', 'Daniel', 'Matthew',
  ];

  static const List<String> _lastNames = [
    'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis',
    'Rodriguez', 'Martinez', 'Hernandez', 'Lopez', 'Gonzalez', 'Wilson',
    'Anderson', 'Thomas', 'Taylor', 'Moore', 'Jackson', 'Martin', 'Lee',
  ];

  static const Map<String, List<String>> _serviceNames = {
    'hair': [
      'Classic Haircut & Style',
      'Hair Color & Highlights',
      'Keratin Treatment',
      'Hair Extensions',
      'Bridal Hair Styling',
      'Men\'s Haircut & Beard Trim',
      'Wash & Blowdry',
      'Hair Perm',
      'Hair Straightening',
      'Scalp Treatment',
    ],
    'facial': [
      'Deep Cleansing Facial',
      'Anti-Aging Facial',
      'Hydrating Facial',
      'Acne Treatment Facial',
      'Brightening Facial',
      'Oxygen Facial',
      'Microdermabrasion',
      'Chemical Peel',
      'LED Light Therapy',
      'Diamond Facial',
    ],
    'nails': [
      'Classic Manicure',
      'Gel Manicure',
      'French Manicure',
      'Nail Art Design',
      'Pedicure',
      'Gel Pedicure',
      'Nail Extensions',
      'Nail Repair',
      'Cuticle Care',
      'Hand & Foot Massage',
    ],
    'massage': [
      'Swedish Massage',
      'Deep Tissue Massage',
      'Hot Stone Massage',
      'Aromatherapy Massage',
      'Thai Massage',
      'Prenatal Massage',
      'Sports Massage',
      'Reflexology',
      'Couples Massage',
      'Chair Massage',
    ],
    'makeup': [
      'Bridal Makeup',
      'Evening Makeup',
      'Natural Day Makeup',
      'Special Event Makeup',
      'Makeup Lesson',
      'Photoshoot Makeup',
      'Contouring & Highlighting',
      'Eye Makeup',
      'Lip Makeup',
      'Makeup Trial',
    ],
    'eyebrows': [
      'Eyebrow Threading',
      'Eyebrow Waxing',
      'Eyebrow Tinting',
      'Eyebrow Lamination',
      'Microblading',
      'Eyebrow Shaping',
      'Henna Brows',
      'Eyebrow Extensions',
      'Brow Mapping',
      'Eyebrow Touch-up',
    ],
    'eyelashes': [
      'Classic Lash Extensions',
      'Volume Lash Extensions',
      'Hybrid Lash Extensions',
      'Lash Lift & Tint',
      'Lash Removal',
      'Lash Fill',
      'Lash Tinting',
      'Lash Perm',
      'Express Lashes',
      'Magnetic Lashes',
    ],
  };

  static const List<String> _productNames = [
    'Luxury Face Cream',
    'Vitamin C Serum',
    'Hydrating Face Mask',
    'Anti-Aging Night Cream',
    'Brightening Eye Cream',
    'Gentle Cleanser',
    'Exfoliating Scrub',
    'Moisturizing Toner',
    'Sunscreen SPF 50',
    'Lip Balm',
    'Hair Growth Serum',
    'Keratin Hair Mask',
    'Nail Strengthener',
    'Cuticle Oil',
    'Makeup Remover',
    'Foundation',
    'Concealer',
    'Mascara',
    'Lipstick',
    'Eyeshadow Palette',
  ];

  static const List<String> _reviewComments = [
    'Amazing service! The staff was so professional and friendly. I love my new look!',
    'Best salon experience I\'ve ever had. Highly recommend!',
    'The atmosphere is so relaxing and the results exceeded my expectations.',
    'Great value for money. Will definitely be coming back!',
    'The stylist really understood what I wanted and delivered perfectly.',
    'Clean, modern salon with excellent customer service.',
    'I\'ve been coming here for years and they never disappoint.',
    'Professional staff and high-quality products. Love it!',
    'The facial was incredibly relaxing and my skin looks amazing.',
    'Quick service without compromising on quality. Perfect!',
    'The staff went above and beyond to make me feel comfortable.',
    'Beautiful salon with talented professionals. Couldn\'t be happier!',
  ];

  static List<Map<String, dynamic>> getFeaturedSalons() {
    return List.generate(8, (index) {
      final name = _salonNames[index % _salonNames.length];
      return {
        'id': 'salon_${index + 1}',
        'name': name,
        'address': _addresses[index % _addresses.length],
        'rating': (3.5 + _random.nextDouble() * 1.5).clamp(3.5, 5.0),
        'reviews': _random.nextInt(200) + 50,
        'distance': (_random.nextDouble() * 5.0 + 0.5).clamp(0.5, 5.0),
        'isOpen': _random.nextBool() || index < 6, // Most salons are open
        'image': _salonImages[index % _salonImages.length],
        'services': _getRandomServices(),
        'category': 'Full Service Salon',
        'priceRange': '\$${20 + _random.nextInt(30)} - \$${80 + _random.nextInt(120)}',
      };
    });
  }

  static List<Map<String, dynamic>> getNearbySalons() {
    return List.generate(6, (index) {
      final name = _salonNames[(index + 8) % _salonNames.length];
      return {
        'id': 'nearby_salon_${index + 1}',
        'name': name,
        'address': _addresses[index % _addresses.length],
        'rating': (3.8 + _random.nextDouble() * 1.2).clamp(3.8, 5.0),
        'reviews': _random.nextInt(150) + 30,
        'distance': (_random.nextDouble() * 2.0 + 0.2).clamp(0.2, 2.0),
        'isOpen': _random.nextBool() || index < 4,
        'image': _salonImages[(index + 4) % _salonImages.length],
        'services': _getRandomServices(),
        'category': 'Neighborhood Salon',
        'priceRange': '\$${15 + _random.nextInt(25)} - \$${60 + _random.nextInt(80)}',
      };
    });
  }

  static List<String> _getRandomServices() {
    final allCategories = _serviceNames.keys.toList();
    final numCategories = _random.nextInt(4) + 2; // 2-5 categories
    final selectedCategories = (allCategories..shuffle()).take(numCategories);
    return selectedCategories.toList();
  }

  static SalonDetail getSalonDetail(String salonId) {
    final index = int.tryParse(salonId.split('_').last) ?? 1;
    final name = _salonNames[(index - 1) % _salonNames.length];
    
    return SalonDetail(
      id: salonId,
      name: name,
      rating: (4.0 + _random.nextDouble() * 1.0).clamp(4.0, 5.0),
      reviewCount: _random.nextInt(300) + 100,
      description: 'Welcome to $name, where beauty meets excellence. Our experienced team of professionals is dedicated to providing you with the highest quality beauty services in a relaxing and luxurious environment. We use only premium products and the latest techniques to ensure you leave feeling confident and beautiful.',
      address: _addresses[(index - 1) % _addresses.length],
      phone: '+1 ${_random.nextInt(900) + 100}-${_random.nextInt(900) + 100}-${_random.nextInt(9000) + 1000}',
      website: 'www.${name.toLowerCase().replaceAll(' ', '').replaceAll('&', 'and')}.com',
      images: _salonImages.take(4).toList(),
      services: _generateSalonServices(),
      staff: _generateStaffMembers(),
      reviews: _generateReviews(),
      hours: _generateBusinessHours(),
      priceRange: PriceRange(
        min: 20 + _random.nextInt(30).toDouble(),
        max: 80 + _random.nextInt(120).toDouble(),
        currency: '\$',
      ),
      specialties: _getRandomServices(),
      isOpen: _random.nextBool() || index <= 8,
      distance: (_random.nextDouble() * 5.0 + 0.5).clamp(0.5, 5.0),
      category: 'Full Service Salon',
      awards: [
        'Best Salon 2023',
        'Customer Choice Award',
        'Excellence in Beauty',
      ],
      yearsInBusiness: _random.nextInt(15) + 3,
      latitude: 40.7128 + (_random.nextDouble() - 0.5) * 0.1,
      longitude: -74.0060 + (_random.nextDouble() - 0.5) * 0.1,
    );
  }

  static List<Service> _generateSalonServices() {
    final services = <Service>[];
    
    for (final entry in _serviceNames.entries) {
      final category = entry.key;
      final serviceList = entry.value;
      final numServices = _random.nextInt(3) + 2; // 2-4 services per category
      final selectedServices = (serviceList.toList()..shuffle()).take(numServices);
      
      for (final serviceName in selectedServices) {
        services.add(Service(
          id: 'service_${services.length + 1}',
          name: serviceName,
          description: _getServiceDescription(serviceName),
          price: _getServicePrice(category),
          duration: _getServiceDuration(category),
          category: category,
          isAvailable: _random.nextBool() || services.length < 8,
          images: [_serviceImages[services.length % _serviceImages.length]],
        ));
      }
    }

    return services.take(12).toList(); // Limit to 12 services per salon
  }

  static String _getServiceDescription(String serviceName) {
    final descriptions = {
      'Classic Haircut & Style': 'Professional haircut and styling tailored to your face shape and lifestyle.',
      'Hair Color & Highlights': 'Transform your look with our expert coloring and highlighting techniques.',
      'Deep Cleansing Facial': 'Intensive facial treatment to cleanse and purify your skin.',
      'Gel Manicure': 'Long-lasting gel polish application for beautiful, chip-resistant nails.',
      'Swedish Massage': 'Relaxing full-body massage to relieve tension and stress.',
      'Bridal Makeup': 'Complete bridal makeup package for your special day.',
      'Eyebrow Threading': 'Precise eyebrow shaping using traditional threading technique.',
      'Classic Lash Extensions': 'Individual lash extensions for natural-looking volume.',
    };
    
    return descriptions[serviceName] ?? 'Professional $serviceName service performed by our expert team.';
  }

  static double _getServicePrice(String category) {
    final basePrices = {
      'hair': 45.0,
      'facial': 65.0,
      'nails': 25.0,
      'massage': 80.0,
      'makeup': 55.0,
      'eyebrows': 20.0,
      'eyelashes': 75.0,
    };
    
    final basePrice = basePrices[category] ?? 40.0;
    return basePrice + (_random.nextDouble() * basePrice * 0.5);
  }

  static int _getServiceDuration(String category) {
    final baseDurations = {
      'hair': 60,
      'facial': 60,
      'nails': 30,
      'massage': 60,
      'makeup': 45,
      'eyebrows': 20,
      'eyelashes': 90,
    };
    
    return baseDurations[category] ?? 45;
  }

  static List<StaffMember> _generateStaffMembers() {
    return List.generate(_random.nextInt(4) + 3, (index) { // 3-6 staff members
      final firstName = _firstNames[_random.nextInt(_firstNames.length)];
      final lastName = _lastNames[_random.nextInt(_lastNames.length)];
      
      return StaffMember(
        id: 'staff_${index + 1}',
        name: '$firstName $lastName',
        title: _getRandomTitle(),
        imageUrl: _staffImages[index % _staffImages.length],
        specialties: _getRandomSpecialties(),
        rating: (4.2 + _random.nextDouble() * 0.8).clamp(4.2, 5.0),
        reviewCount: _random.nextInt(150) + 20,
        yearsExperience: _random.nextInt(15) + 2,
        isAvailable: _random.nextBool() || index < 3,
        description: 'Experienced beauty professional passionate about helping clients look and feel their best.',
      );
    });
  }

  static String _getRandomTitle() {
    final titles = [
      'Senior Hair Stylist',
      'Master Colorist',
      'Nail Technician',
      'Esthetician',
      'Massage Therapist',
      'Makeup Artist',
      'Beauty Specialist',
      'Lash Technician',
    ];
    return titles[_random.nextInt(titles.length)];
  }

  static List<String> _getRandomSpecialties() {
    final specialties = [
      'Hair Cutting', 'Hair Coloring', 'Facials', 'Manicures', 'Pedicures',
      'Massage', 'Makeup', 'Eyebrows', 'Eyelashes', 'Hair Extensions',
    ];
    
    final numSpecialties = _random.nextInt(3) + 2; // 2-4 specialties
    return (specialties..shuffle()).take(numSpecialties).toList();
  }

  static List<Review> _generateReviews() {
    return List.generate(_random.nextInt(8) + 5, (index) { // 5-12 reviews
      final firstName = _firstNames[_random.nextInt(_firstNames.length)];
      final lastName = _lastNames[_random.nextInt(_lastNames.length)];
      
      return Review(
        id: 'review_${index + 1}',
        customerName: '$firstName ${lastName[0]}.',
        customerImage: _staffImages[index % _staffImages.length],
        rating: (3.0 + _random.nextDouble() * 2.0).clamp(3.0, 5.0),
        comment: _reviewComments[_random.nextInt(_reviewComments.length)],
        date: DateTime.now().subtract(Duration(days: _random.nextInt(365))),
        images: _random.nextBool() ? [_serviceImages[index % _serviceImages.length]] : [],
        serviceName: index < 5 ? null : _getRandomServiceName(),
      );
    });
  }

  static String _getRandomServiceName() {
    final allServices = _serviceNames.values.expand((x) => x).toList();
    return allServices[_random.nextInt(allServices.length)];
  }

  static BusinessHours _generateBusinessHours() {
    return BusinessHours(hours: {
      'monday': DayHours(isOpen: true, openTime: const TimeOfDay(hour: 9, minute: 0), closeTime: const TimeOfDay(hour: 18, minute: 0)),
      'tuesday': DayHours(isOpen: true, openTime: const TimeOfDay(hour: 9, minute: 0), closeTime: const TimeOfDay(hour: 18, minute: 0)),
      'wednesday': DayHours(isOpen: true, openTime: const TimeOfDay(hour: 9, minute: 0), closeTime: const TimeOfDay(hour: 18, minute: 0)),
      'thursday': DayHours(isOpen: true, openTime: const TimeOfDay(hour: 9, minute: 0), closeTime: const TimeOfDay(hour: 19, minute: 0)),
      'friday': DayHours(isOpen: true, openTime: const TimeOfDay(hour: 9, minute: 0), closeTime: const TimeOfDay(hour: 19, minute: 0)),
      'saturday': DayHours(isOpen: true, openTime: const TimeOfDay(hour: 8, minute: 0), closeTime: const TimeOfDay(hour: 17, minute: 0)),
      'sunday': DayHours(isOpen: false, openTime: const TimeOfDay(hour: 10, minute: 0), closeTime: const TimeOfDay(hour: 16, minute: 0)),
    });
  }

  static List<Map<String, dynamic>> getBookings() {
    return List.generate(8, (index) {
      final salonName = _salonNames[index % _salonNames.length];
      final serviceName = _getRandomServiceName();
      final isUpcoming = index < 4;
      
      return {
        'id': 'BF982${1000 + index}',
        'salonName': salonName,
        'serviceName': serviceName,
        'date': isUpcoming 
          ? DateTime.now().add(Duration(days: _random.nextInt(30) + 1)).toIso8601String()
          : DateTime.now().subtract(Duration(days: _random.nextInt(90) + 1)).toIso8601String(),
        'time': '${9 + _random.nextInt(9)}:${_random.nextBool() ? '00' : '30'}',
        'status': isUpcoming 
          ? (['confirmed', 'pending'][_random.nextInt(2)])
          : (['completed', 'cancelled'][_random.nextInt(2)]),
        'totalPrice': (20 + _random.nextDouble() * 100).roundToDouble(),
        'address': _addresses[index % _addresses.length],
        'staffMember': '${_firstNames[_random.nextInt(_firstNames.length)]} ${_lastNames[_random.nextInt(_lastNames.length)]}',
        'image': _salonImages[index % _salonImages.length],
        'duration': _getServiceDuration('hair'), // Default duration
      };
    });
  }

  static List<Product> getProducts() {
    return List.generate(20, (index) {
      final name = _productNames[index % _productNames.length];
      final originalPrice = _random.nextBool() ? (15 + _random.nextDouble() * 120).roundToDouble() : null;
      final price = (10 + _random.nextDouble() * 90).roundToDouble();
      
      return Product(
        id: 'product_${index + 1}',
        name: name,
        description: _getProductDescription(name),
        price: originalPrice != null ? (originalPrice * 0.8).roundToDouble() : price,
        originalPrice: originalPrice,
        rating: (3.5 + _random.nextDouble() * 1.5).clamp(3.5, 5.0),
        reviewCount: _random.nextInt(500) + 10,
        imageUrl: _productImages[index % _productImages.length],
        category: _getProductCategory(name),
        brand: _getRandomBrand(),
        inStock: _random.nextBool() || index < 15, // Most products in stock
        isFavorite: _random.nextBool() && index < 8, // Some products are favorited
        tags: _getProductTags(name),
      );
    });
  }

  static String _getProductDescription(String name) {
    final descriptions = {
      'Luxury Face Cream': 'Rich, nourishing face cream that deeply moisturizes and rejuvenates your skin.',
      'Vitamin C Serum': 'Powerful antioxidant serum that brightens skin and reduces signs of aging.',
      'Hydrating Face Mask': 'Intensive hydrating mask that plumps and refreshes tired skin.',
      'Anti-Aging Night Cream': 'Advanced night cream that works while you sleep to reduce fine lines.',
      'Hair Growth Serum': 'Clinically proven serum that promotes healthy hair growth and thickness.',
      'Keratin Hair Mask': 'Deep conditioning mask that repairs and strengthens damaged hair.',
      'Nail Strengthener': 'Fortifying treatment that strengthens weak and brittle nails.',
      'Foundation': 'Full coverage foundation that provides a flawless, natural finish.',
      'Mascara': 'Volumizing mascara that lengthens and defines lashes for dramatic eyes.',
    };
    
    return descriptions[name] ?? 'Premium beauty product crafted with high-quality ingredients for optimal results.';
  }

  static String _getProductCategory(String name) {
    if (name.contains('Hair')) return 'Hair Care';
    if (name.contains('Face') || name.contains('Serum') || name.contains('Cream')) return 'Skincare';
    if (name.contains('Nail')) return 'Nail Care';
    if (name.contains('Makeup') || name.contains('Foundation') || name.contains('Mascara') || name.contains('Lipstick')) return 'Makeup';
    return 'Beauty';
  }

  static String _getRandomBrand() {
    final brands = [
      'Luxe Beauty', 'Pure Glow', 'Elite Care', 'Radiant', 'Crystal Clear',
      'Golden Hour', 'Serenity', 'Pristine', 'Velvet Touch', 'Diamond Beauty',
    ];
    return brands[_random.nextInt(brands.length)];
  }

  static List<String> _getProductTags(String name) {
    final allTags = [
      'Natural', 'Organic', 'Cruelty-Free', 'Vegan', 'Dermatologist Tested',
      'Hypoallergenic', 'Anti-Aging', 'Hydrating', 'Nourishing', 'Gentle',
      'Long-Lasting', 'Waterproof', 'Sulfate-Free', 'Paraben-Free',
    ];
    
    final numTags = _random.nextInt(4) + 2; // 2-5 tags
    return (allTags..shuffle()).take(numTags).toList();
  }


  static List<Map<String, dynamic>> getNotifications() {
    final notifications = <Map<String, dynamic>>[];
    final now = DateTime.now();

    // Recent notifications (last 24 hours)
    notifications.addAll([
      {
        'id': 'notif_1',
        'title': 'Booking Confirmed',
        'message': 'Your appointment at Luxe Beauty Salon tomorrow at 2:30 PM has been confirmed.',
        'type': 'booking',
        'timestamp': now.subtract(const Duration(hours: 2)),
        'isRead': false,
        'icon': 'check_circle',
        'color': 0xFF4CAF50,
      },
      {
        'id': 'notif_2', 
        'title': 'Special Offer',
        'message': '20% off all facial treatments this weekend at Elite Wellness Center!',
        'type': 'promotion',
        'timestamp': now.subtract(const Duration(hours: 6)),
        'isRead': false,
        'icon': 'local_offer',
        'color': 0xFFE91E63,
      },
      {
        'id': 'notif_3',
        'title': 'Reminder',
        'message': 'Don\'t forget your appointment tomorrow at 2:30 PM with Sarah at Luxe Beauty Salon.',
        'type': 'reminder',
        'timestamp': now.subtract(const Duration(hours: 12)),
        'isRead': true,
        'icon': 'schedule',
        'color': 0xFF2196F3,
      },
    ]);

    // Older notifications (last week)
    notifications.addAll([
      {
        'id': 'notif_4',
        'title': 'New Review',
        'message': 'Please rate your recent experience at Golden Glow Studio.',
        'type': 'review',
        'timestamp': now.subtract(const Duration(days: 2)),
        'isRead': true,
        'icon': 'star',
        'color': 0xFFFF9800,
      },
      {
        'id': 'notif_5',
        'title': 'Payment Processed',
        'message': 'Payment of \$85.00 for your hair treatment has been processed successfully.',
        'type': 'payment',
        'timestamp': now.subtract(const Duration(days: 3)),
        'isRead': true,
        'icon': 'payment',
        'color': 0xFF4CAF50,
      },
      {
        'id': 'notif_6',
        'title': 'New Products Available',
        'message': 'Check out the latest skincare collection now available for purchase.',
        'type': 'product',
        'timestamp': now.subtract(const Duration(days: 5)),
        'isRead': true,
        'icon': 'shopping_bag',
        'color': 0xFF6437B2,
      },
      {
        'id': 'notif_7',
        'title': 'Loyalty Reward',
        'message': 'Congratulations! You\'ve earned 50 points. Redeem for your next service.',
        'type': 'reward',
        'timestamp': now.subtract(const Duration(days: 7)),
        'isRead': true,
        'icon': 'card_giftcard',
        'color': 0xFFE91E63,
      },
    ]);

    return notifications;
  }

  static List<Map<String, dynamic>> getOrders() {
    return List.generate(6, (index) {
      final isRecent = index < 3;
      final products = List.generate(_random.nextInt(3) + 1, (i) => {
        'name': _productNames[(_random.nextInt(_productNames.length))],
        'quantity': _random.nextInt(3) + 1,
        'price': (10 + _random.nextDouble() * 40).roundToDouble(),
      });
      
      final subtotal = products.fold<double>(0, (sum, p) => sum + ((p['price'] as double) * (p['quantity'] as int)));
      
      return {
        'id': 'ORD-${1000 + index}',
        'date': isRecent 
          ? DateTime.now().subtract(Duration(days: _random.nextInt(30)))
          : DateTime.now().subtract(Duration(days: _random.nextInt(180) + 30)),
        'status': isRecent 
          ? (['delivered', 'shipped', 'processing'][_random.nextInt(3)])
          : 'delivered',
        'items': products,
        'subtotal': subtotal,
        'shipping': 5.99,
        'tax': subtotal * 0.08,
        'total': subtotal + 5.99 + (subtotal * 0.08),
        'trackingNumber': 'TRK${1000000 + _random.nextInt(999999)}',
        'estimatedDelivery': isRecent 
          ? DateTime.now().add(Duration(days: _random.nextInt(7) + 1))
          : null,
      };
    });
  }

  // Merchant dummy data
  static Map<String, dynamic> getMerchantAnalytics() {
    final now = DateTime.now();
    return {
      'todayBookings': _random.nextInt(15) + 5,
      'weeklyRevenue': (2500 + _random.nextDouble() * 2000).roundToDouble(),
      'monthlyRevenue': (12000 + _random.nextDouble() * 8000).roundToDouble(),
      'totalCustomers': _random.nextInt(500) + 200,
      'averageRating': (4.2 + _random.nextDouble() * 0.8).clamp(4.2, 5.0),
      'completedBookings': _random.nextInt(50) + 30,
      'revenueData': List.generate(7, (index) => {
        'day': _getDayName(now.subtract(Duration(days: 6 - index)).weekday),
        'revenue': (200 + _random.nextDouble() * 400).roundToDouble(),
      }),
      'bookingData': List.generate(7, (index) => {
        'day': _getDayName(now.subtract(Duration(days: 6 - index)).weekday),
        'bookings': _random.nextInt(8) + 2,
      }),
      'topServices': [
        {'name': 'Hair Cut & Style', 'bookings': _random.nextInt(20) + 10, 'revenue': (800 + _random.nextDouble() * 400).roundToDouble()},
        {'name': 'Hair Color', 'bookings': _random.nextInt(15) + 8, 'revenue': (600 + _random.nextDouble() * 300).roundToDouble()},
        {'name': 'Facial Treatment', 'bookings': _random.nextInt(12) + 6, 'revenue': (400 + _random.nextDouble() * 200).roundToDouble()},
        {'name': 'Manicure', 'bookings': _random.nextInt(18) + 12, 'revenue': (300 + _random.nextDouble() * 150).roundToDouble()},
        {'name': 'Massage', 'bookings': _random.nextInt(10) + 5, 'revenue': (500 + _random.nextDouble() * 250).roundToDouble()},
      ],
    };
  }

  static String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  static List<Map<String, dynamic>> getMerchantBookings() {
    return List.generate(12, (index) {
      final isToday = index < 4;
      final isUpcoming = index < 8;
      final customerName = '${_firstNames[_random.nextInt(_firstNames.length)]} ${_lastNames[_random.nextInt(_lastNames.length)]}';
      
      return {
        'id': 'MB${1000 + index}',
        'customerName': customerName,
        'customerImage': _staffImages[index % _staffImages.length],
        'serviceName': _getRandomServiceName(),
        'date': isUpcoming 
          ? (isToday ? DateTime.now() : DateTime.now().add(Duration(days: _random.nextInt(7) + 1)))
          : DateTime.now().subtract(Duration(days: _random.nextInt(30) + 1)),
        'time': '${9 + _random.nextInt(9)}:${_random.nextBool() ? '00' : '30'}',
        'duration': _getServiceDuration('hair'),
        'price': (30 + _random.nextDouble() * 70).roundToDouble(),
        'status': isUpcoming 
          ? (['confirmed', 'pending'][_random.nextInt(2)])
          : (['completed', 'cancelled', 'no-show'][_random.nextInt(3)]),
        'notes': _random.nextBool() ? 'Regular customer, prefers specific stylist' : null,
        'phone': '+1 ${_random.nextInt(900) + 100}-${_random.nextInt(900) + 100}-${_random.nextInt(9000) + 1000}',
        'email': '${customerName.toLowerCase().replaceAll(' ', '.')}@email.com',
      };
    });
  }

  static List<Map<String, dynamic>> getMerchantCustomers() {
    return List.generate(25, (index) {
      final firstName = _firstNames[_random.nextInt(_firstNames.length)];
      final lastName = _lastNames[_random.nextInt(_lastNames.length)];
      final name = '$firstName $lastName';
      
      return {
        'id': 'customer_${index + 1}',
        'name': name,
        'email': '${name.toLowerCase().replaceAll(' ', '.')}@email.com',
        'phone': '+1 ${_random.nextInt(900) + 100}-${_random.nextInt(900) + 100}-${_random.nextInt(9000) + 1000}',
        'image': _staffImages[index % _staffImages.length],
        'totalBookings': _random.nextInt(15) + 1,
        'totalSpent': (100 + _random.nextDouble() * 1000).roundToDouble(),
        'lastVisit': DateTime.now().subtract(Duration(days: _random.nextInt(90))),
        'joinDate': DateTime.now().subtract(Duration(days: _random.nextInt(365) + 30)),
        'favoriteServices': _getRandomServices().take(2).toList(),
        'notes': _random.nextBool() ? 'VIP customer, always books in advance' : null,
        'loyaltyPoints': _random.nextInt(500),
        'averageSpending': (45 + _random.nextDouble() * 55).roundToDouble(),
      };
    });
  }
}