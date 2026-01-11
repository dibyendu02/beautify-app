import 'package:flutter/material.dart';

class SalonDetail {
  final String id;
  final String name;
  final double rating;
  final int reviewCount;
  final String description;
  final String address;
  final String phone;
  final String? website;
  final List<String> images;
  final List<Service> services;
  final List<StaffMember> staff;
  final List<Review> reviews;
  final BusinessHours hours;
  final PriceRange priceRange;
  final List<String> specialties;
  final bool isOpen;
  final double distance;
  final String category;
  final List<String> awards;
  final int yearsInBusiness;
  final double latitude;
  final double longitude;

  const SalonDetail({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.address,
    required this.phone,
    this.website,
    required this.images,
    required this.services,
    required this.staff,
    required this.reviews,
    required this.hours,
    required this.priceRange,
    required this.specialties,
    required this.isOpen,
    required this.distance,
    required this.category,
    required this.awards,
    required this.yearsInBusiness,
    required this.latitude,
    required this.longitude,
  });

  factory SalonDetail.fromJson(Map<String, dynamic> json) {
    return SalonDetail(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      website: json['website'],
      images: List<String>.from(json['images'] ?? []),
      services: (json['services'] as List<dynamic>? ?? [])
          .map((s) => Service.fromJson(s))
          .toList(),
      staff: (json['staff'] as List<dynamic>? ?? [])
          .map((s) => StaffMember.fromJson(s))
          .toList(),
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((r) => Review.fromJson(r))
          .toList(),
      hours: BusinessHours.fromJson(json['hours'] ?? {}),
      priceRange: PriceRange.fromJson(json['priceRange'] ?? {}),
      specialties: List<String>.from(json['specialties'] ?? []),
      isOpen: json['isOpen'] ?? false,
      distance: (json['distance'] ?? 0.0).toDouble(),
      category: json['category'] ?? '',
      awards: List<String>.from(json['awards'] ?? []),
      yearsInBusiness: json['yearsInBusiness'] ?? 0,
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rating': rating,
      'reviewCount': reviewCount,
      'description': description,
      'address': address,
      'phone': phone,
      'website': website,
      'images': images,
      'services': services.map((s) => s.toJson()).toList(),
      'staff': staff.map((s) => s.toJson()).toList(),
      'reviews': reviews.map((r) => r.toJson()).toList(),
      'hours': hours.toJson(),
      'priceRange': priceRange.toJson(),
      'specialties': specialties,
      'isOpen': isOpen,
      'distance': distance,
      'category': category,
      'awards': awards,
      'yearsInBusiness': yearsInBusiness,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class Service {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? priceFrom;
  final int duration;
  final String category;
  final bool isAvailable;
  final List<String> images;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.priceFrom,
    required this.duration,
    required this.category,
    required this.isAvailable,
    required this.images,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      priceFrom: json['priceFrom']?.toDouble(),
      duration: json['duration'] ?? 0,
      category: json['category'] ?? '',
      isAvailable: json['isAvailable'] ?? true,
      images: List<String>.from(json['images'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'priceFrom': priceFrom,
      'duration': duration,
      'category': category,
      'isAvailable': isAvailable,
      'images': images,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Service &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class StaffMember {
  final String id;
  final String name;
  final String title;
  final String? imageUrl;
  final List<String> specialties;
  final double rating;
  final int reviewCount;
  final int yearsExperience;
  final bool isAvailable;
  final String description;

  const StaffMember({
    required this.id,
    required this.name,
    required this.title,
    this.imageUrl,
    required this.specialties,
    required this.rating,
    required this.reviewCount,
    required this.yearsExperience,
    required this.isAvailable,
    required this.description,
  });

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      title: json['title'] ?? 'Beauty Specialist',
      imageUrl: json['imageUrl'],
      specialties: List<String>.from(json['specialties'] ?? []),
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      yearsExperience: json['yearsExperience'] ?? 0,
      isAvailable: json['isAvailable'] ?? true,
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'imageUrl': imageUrl,
      'specialties': specialties,
      'rating': rating,
      'reviewCount': reviewCount,
      'yearsExperience': yearsExperience,
      'isAvailable': isAvailable,
      'description': description,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StaffMember &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Review {
  final String id;
  final String customerName;
  final String? customerImage;
  final double rating;
  final String comment;
  final DateTime date;
  final List<String> images;
  final String? serviceName;

  const Review({
    required this.id,
    required this.customerName,
    this.customerImage,
    required this.rating,
    required this.comment,
    required this.date,
    required this.images,
    this.serviceName,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      customerName: json['customerName'] ?? '',
      customerImage: json['customerImage'],
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      images: List<String>.from(json['images'] ?? []),
      serviceName: json['serviceName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'customerImage': customerImage,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
      'images': images,
      'serviceName': serviceName,
    };
  }
}

class BusinessHours {
  final Map<String, DayHours> hours;

  const BusinessHours({required this.hours});

  factory BusinessHours.fromJson(Map<String, dynamic> json) {
    final Map<String, DayHours> hours = {};
    json.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        hours[key] = DayHours.fromJson(value);
      }
    });
    return BusinessHours(hours: hours);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = {};
    hours.forEach((key, value) {
      result[key] = value.toJson();
    });
    return result;
  }

  bool isOpenNow() {
    final now = DateTime.now();
    final dayName = _getDayName(now.weekday);
    final dayHours = hours[dayName];
    
    if (dayHours == null || !dayHours.isOpen) return false;
    
    final currentTime = TimeOfDay.fromDateTime(now);
    return _isTimeBetween(currentTime, dayHours.openTime, dayHours.closeTime);
  }

  String _getDayName(int weekday) {
    const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    return days[weekday - 1];
  }

  bool _isTimeBetween(TimeOfDay current, TimeOfDay start, TimeOfDay end) {
    final currentMinutes = current.hour * 60 + current.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    
    if (startMinutes <= endMinutes) {
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    } else {
      return currentMinutes >= startMinutes || currentMinutes <= endMinutes;
    }
  }
}

class DayHours {
  final bool isOpen;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;

  const DayHours({
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  factory DayHours.fromJson(Map<String, dynamic> json) {
    return DayHours(
      isOpen: json['isOpen'] ?? false,
      openTime: _parseTimeOfDay(json['openTime'] ?? '09:00'),
      closeTime: _parseTimeOfDay(json['closeTime'] ?? '17:00'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isOpen': isOpen,
      'openTime': '${openTime.hour.toString().padLeft(2, '0')}:${openTime.minute.toString().padLeft(2, '0')}',
      'closeTime': '${closeTime.hour.toString().padLeft(2, '0')}:${closeTime.minute.toString().padLeft(2, '0')}',
    };
  }

  static TimeOfDay _parseTimeOfDay(String timeString) {
    final parts = timeString.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }
}

class PriceRange {
  final double min;
  final double max;
  final String currency;

  const PriceRange({
    required this.min,
    required this.max,
    required this.currency,
  });

  factory PriceRange.fromJson(Map<String, dynamic> json) {
    return PriceRange(
      min: (json['min'] ?? 0.0).toDouble(),
      max: (json['max'] ?? 0.0).toDouble(),
      currency: json['currency'] ?? '\$',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min,
      'max': max,
      'currency': currency,
    };
  }

  String get displayRange {
    if (min == max) return '$currency${min.toInt()}';
    return '$currency${min.toInt()} - $currency${max.toInt()}';
  }
}