import 'package:flutter_test/flutter_test.dart';

// Mock User model classes for testing
enum UserRole { customer, merchant, admin }

class UserPreferences {
  final bool notifications;
  final bool marketing;
  final String language;
  final String theme;
  final String currency;
  final String timezone;

  UserPreferences({
    this.notifications = true,
    this.marketing = false,
    this.language = 'en',
    this.theme = 'light',
    this.currency = 'EUR',
    this.timezone = 'UTC',
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      notifications: json['notifications'] ?? true,
      marketing: json['marketing'] ?? false,
      language: json['language'] ?? 'en',
      theme: json['theme'] ?? 'light',
      currency: json['currency'] ?? 'EUR',
      timezone: json['timezone'] ?? 'UTC',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notifications': notifications,
      'marketing': marketing,
      'language': language,
      'theme': theme,
      'currency': currency,
      'timezone': timezone,
    };
  }

  UserPreferences copyWith({
    bool? notifications,
    bool? marketing,
    String? language,
    String? theme,
    String? currency,
    String? timezone,
  }) {
    return UserPreferences(
      notifications: notifications ?? this.notifications,
      marketing: marketing ?? this.marketing,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      currency: currency ?? this.currency,
      timezone: timezone ?? this.timezone,
    );
  }
}

class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final UserRole role;
  final bool verified;
  final String? phone;
  final String? avatar;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final UserPreferences preferences;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.verified = false,
    this.phone,
    this.avatar,
    this.createdAt,
    this.updatedAt,
    UserPreferences? preferences,
  }) : preferences = preferences ?? UserPreferences();

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == json['role'],
      ),
      verified: json['verified'] ?? false,
      phone: json['phone'],
      avatar: json['avatar'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      preferences: json['preferences'] != null 
        ? UserPreferences.fromJson(json['preferences'])
        : UserPreferences(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role.toString().split('.').last,
      'verified': verified,
      'phone': phone,
      'avatar': avatar,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'preferences': preferences.toJson(),
    };
  }

  String get fullName => '$firstName $lastName';
  String get initials {
    String first = firstName.isNotEmpty ? firstName[0] : '';
    String last = lastName.isNotEmpty ? lastName[0] : '';
    return '$first$last'.toUpperCase();
  }

  bool get isCustomer => role == UserRole.customer;
  bool get isMerchant => role == UserRole.merchant;
  bool get isAdmin => role == UserRole.admin;

  User copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    UserRole? role,
    bool? verified,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserPreferences? preferences,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      verified: verified ?? this.verified,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      preferences: preferences ?? this.preferences,
    );
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  static bool isValidPhone(String phone) {
    return RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(phone.replaceAll(RegExp(r'[-\s]'), ''));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $fullName, role: $role)';
  }
}

void main() {
  group('User Model Tests', () {
    test('should create User from JSON correctly', () {
      // Arrange
      final json = {
        'id': 'user-123',
        'email': 'test@example.com',
        'firstName': 'John',
        'lastName': 'Doe',
        'role': 'customer',
        'verified': true,
        'phone': '+491234567890',
        'avatar': 'https://example.com/avatar.jpg',
        'createdAt': '2024-01-01T00:00:00.000Z',
        'updatedAt': '2024-01-02T00:00:00.000Z',
        'preferences': {
          'notifications': true,
          'marketing': false,
          'language': 'en'
        }
      };

      // Act
      final user = User.fromJson(json);

      // Assert
      expect(user.id, equals('user-123'));
      expect(user.email, equals('test@example.com'));
      expect(user.firstName, equals('John'));
      expect(user.lastName, equals('Doe'));
      expect(user.role, equals(UserRole.customer));
      expect(user.verified, isTrue);
      expect(user.phone, equals('+491234567890'));
      expect(user.avatar, equals('https://example.com/avatar.jpg'));
      expect(user.preferences.notifications, isTrue);
      expect(user.preferences.marketing, isFalse);
      expect(user.preferences.language, equals('en'));
    });

    test('should convert User to JSON correctly', () {
      // Arrange
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
        verified: true,
        phone: '+491234567890',
        preferences: UserPreferences(
          notifications: true,
          marketing: false,
          language: 'en',
        ),
      );

      // Act
      final json = user.toJson();

      // Assert
      expect(json['id'], equals('user-123'));
      expect(json['email'], equals('test@example.com'));
      expect(json['firstName'], equals('John'));
      expect(json['lastName'], equals('Doe'));
      expect(json['role'], equals('customer'));
      expect(json['verified'], isTrue);
      expect(json['phone'], equals('+491234567890'));
      expect(json['preferences']['notifications'], isTrue);
      expect(json['preferences']['marketing'], isFalse);
      expect(json['preferences']['language'], equals('en'));
    });

    test('should handle null values in JSON', () {
      // Arrange
      final json = {
        'id': 'user-123',
        'email': 'test@example.com',
        'firstName': 'John',
        'lastName': 'Doe',
        'role': 'customer',
        'verified': false,
        'phone': null,
        'avatar': null,
      };

      // Act
      final user = User.fromJson(json);

      // Assert
      expect(user.id, equals('user-123'));
      expect(user.phone, isNull);
      expect(user.avatar, isNull);
      expect(user.verified, isFalse);
    });

    test('should get full name correctly', () {
      // Arrange
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
      );

      // Act & Assert
      expect(user.fullName, equals('John Doe'));
    });

    test('should get initials correctly', () {
      // Arrange
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
      );

      // Act & Assert
      expect(user.initials, equals('JD'));
    });

    test('should handle single name for initials', () {
      // Arrange
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: '',
        role: UserRole.customer,
      );

      // Act & Assert
      expect(user.initials, equals('J'));
    });

    test('should validate different user roles', () {
      // Test customer role
      final customer = User(
        id: 'user-1',
        email: 'customer@example.com',
        firstName: 'Customer',
        lastName: 'User',
        role: UserRole.customer,
      );
      expect(customer.isCustomer, isTrue);
      expect(customer.isMerchant, isFalse);
      expect(customer.isAdmin, isFalse);

      // Test merchant role
      final merchant = User(
        id: 'user-2',
        email: 'merchant@example.com',
        firstName: 'Merchant',
        lastName: 'User',
        role: UserRole.merchant,
      );
      expect(merchant.isCustomer, isFalse);
      expect(merchant.isMerchant, isTrue);
      expect(merchant.isAdmin, isFalse);

      // Test admin role
      final admin = User(
        id: 'user-3',
        email: 'admin@example.com',
        firstName: 'Admin',
        lastName: 'User',
        role: UserRole.admin,
      );
      expect(admin.isCustomer, isFalse);
      expect(admin.isMerchant, isFalse);
      expect(admin.isAdmin, isTrue);
    });

    test('should copy user with updated values', () {
      // Arrange
      final originalUser = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
        verified: false,
      );

      // Act
      final updatedUser = originalUser.copyWith(
        firstName: 'Jane',
        verified: true,
      );

      // Assert
      expect(updatedUser.id, equals(originalUser.id));
      expect(updatedUser.email, equals(originalUser.email));
      expect(updatedUser.firstName, equals('Jane'));
      expect(updatedUser.lastName, equals(originalUser.lastName));
      expect(updatedUser.verified, isTrue);
    });

    test('should validate email format', () {
      expect(User.isValidEmail('test@example.com'), isTrue);
      expect(User.isValidEmail('user.name+tag@domain.co.uk'), isTrue);
      expect(User.isValidEmail('invalid-email'), isFalse);
      expect(User.isValidEmail(''), isFalse);
      expect(User.isValidEmail('test@'), isFalse);
      expect(User.isValidEmail('@example.com'), isFalse);
    });

    test('should validate phone number format', () {
      expect(User.isValidPhone('+491234567890'), isTrue);
      expect(User.isValidPhone('+1-555-123-4567'), isTrue);
      expect(User.isValidPhone('123456789'), isFalse);
      expect(User.isValidPhone(''), isFalse);
      expect(User.isValidPhone('invalid-phone'), isFalse);
    });

    test('should handle user preferences correctly', () {
      // Arrange
      final preferences = UserPreferences(
        notifications: true,
        marketing: false,
        language: 'en',
        theme: 'dark',
        currency: 'EUR',
        timezone: 'Europe/Berlin',
      );

      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
        preferences: preferences,
      );

      // Act & Assert
      expect(user.preferences.notifications, isTrue);
      expect(user.preferences.marketing, isFalse);
      expect(user.preferences.language, equals('en'));
      expect(user.preferences.theme, equals('dark'));
      expect(user.preferences.currency, equals('EUR'));
      expect(user.preferences.timezone, equals('Europe/Berlin'));
    });

    test('should handle equality correctly', () {
      final user1 = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
      );

      final user2 = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
      );

      final user3 = User(
        id: 'user-456',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
      );

      expect(user1, equals(user2));
      expect(user1, isNot(equals(user3)));
      expect(user1.hashCode, equals(user2.hashCode));
    });

    test('should handle toString correctly', () {
      final user = User(
        id: 'user-123',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        role: UserRole.customer,
      );

      final toString = user.toString();
      expect(toString, contains('User'));
      expect(toString, contains('user-123'));
      expect(toString, contains('test@example.com'));
      expect(toString, contains('John Doe'));
    });
  });

  group('UserPreferences Tests', () {
    test('should create UserPreferences from JSON', () {
      final json = {
        'notifications': true,
        'marketing': false,
        'language': 'en',
        'theme': 'dark',
        'currency': 'EUR',
        'timezone': 'Europe/Berlin',
      };

      final preferences = UserPreferences.fromJson(json);

      expect(preferences.notifications, isTrue);
      expect(preferences.marketing, isFalse);
      expect(preferences.language, equals('en'));
      expect(preferences.theme, equals('dark'));
      expect(preferences.currency, equals('EUR'));
      expect(preferences.timezone, equals('Europe/Berlin'));
    });

    test('should convert UserPreferences to JSON', () {
      final preferences = UserPreferences(
        notifications: true,
        marketing: false,
        language: 'en',
        theme: 'dark',
        currency: 'EUR',
        timezone: 'Europe/Berlin',
      );

      final json = preferences.toJson();

      expect(json['notifications'], isTrue);
      expect(json['marketing'], isFalse);
      expect(json['language'], equals('en'));
      expect(json['theme'], equals('dark'));
      expect(json['currency'], equals('EUR'));
      expect(json['timezone'], equals('Europe/Berlin'));
    });

    test('should handle default values', () {
      final preferences = UserPreferences();

      expect(preferences.notifications, isTrue);
      expect(preferences.marketing, isFalse);
      expect(preferences.language, equals('en'));
      expect(preferences.theme, equals('light'));
      expect(preferences.currency, equals('EUR'));
      expect(preferences.timezone, equals('UTC'));
    });

    test('should copy preferences with updated values', () {
      final original = UserPreferences(
        notifications: true,
        marketing: false,
        language: 'en',
      );

      final updated = original.copyWith(
        marketing: true,
        language: 'de',
      );

      expect(updated.notifications, equals(original.notifications));
      expect(updated.marketing, isTrue);
      expect(updated.language, equals('de'));
    });
  });
}