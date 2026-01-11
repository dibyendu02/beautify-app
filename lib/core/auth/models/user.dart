import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class Address {
  final String street;
  final String city;
  final String state;
  @JsonKey(name: 'postal_code')
  final String postalCode;
  final String country;

  const Address({
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);
}

@JsonSerializable()
class UserPreferences {
  @JsonKey(name: 'push_notifications')
  final bool pushNotifications;
  @JsonKey(name: 'email_notifications')
  final bool emailNotifications;
  @JsonKey(name: 'sms_notifications')
  final bool smsNotifications;
  final String language;
  final String currency;

  const UserPreferences({
    this.pushNotifications = true,
    this.emailNotifications = true,
    this.smsNotifications = false,
    this.language = 'en',
    this.currency = 'USD',
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesToJson(this);
}

@JsonSerializable()
class NotificationSettings {
  @JsonKey(name: 'booking_reminders')
  final bool bookingReminders;
  @JsonKey(name: 'promotional_offers')
  final bool promotionalOffers;
  @JsonKey(name: 'new_services')
  final bool newServices;
  @JsonKey(name: 'price_drops')
  final bool priceDrops;

  const NotificationSettings({
    this.bookingReminders = true,
    this.promotionalOffers = false,
    this.newServices = false,
    this.priceDrops = false,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsToJson(this);
}

@JsonSerializable()
class User {
  final String id;
  final String email;
  @JsonKey(name: 'firstName')
  final String firstName;
  @JsonKey(name: 'lastName')
  final String lastName;
  final String? phone;
  @JsonKey(name: 'avatar')
  final String? profilePicture;
  @JsonKey(name: 'date_of_birth')
  final DateTime? dateOfBirth;
  final String? gender;
  final Address? address;
  final UserPreferences? preferences;
  @JsonKey(name: 'notification_settings')
  final NotificationSettings? notificationSettings;
  @JsonKey(name: 'isVerified')
  final bool isVerified;
  @JsonKey(name: 'isActive')
  final bool? isActive;
  final String role;
  @JsonKey(name: 'createdAt')
  final DateTime? createdAt;
  @JsonKey(name: 'updatedAt')
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.profilePicture,
    this.dateOfBirth,
    this.gender,
    this.address,
    this.preferences,
    this.notificationSettings,
    this.isVerified = false,
    this.isActive,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? profilePicture,
    DateTime? dateOfBirth,
    String? gender,
    Address? address,
    UserPreferences? preferences,
    NotificationSettings? notificationSettings,
    bool? isVerified,
    bool? isActive,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      profilePicture: profilePicture ?? this.profilePicture,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      preferences: preferences ?? this.preferences,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods for role checking
  bool get isCustomer => role == 'customer';
  bool get isMerchant => role == 'merchant' || role == 'provider';
}