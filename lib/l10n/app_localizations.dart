import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_et.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    _AppLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('et')
  ];

  // Common texts
  String get appName;
  String get loading;
  String get error;
  String get success;
  String get cancel;
  String get confirm;
  String get save;
  String get delete;
  String get edit;
  String get add;
  String get search;
  String get filter;
  String get retry;
  String get back;
  String get next;
  String get previous;
  String get done;
  String get close;
  String get ok;
  String get yes;
  String get no;

  // Authentication
  String get login;
  String get logout;
  String get register;
  String get email;
  String get password;
  String get confirmPassword;
  String get forgotPassword;
  String get resetPassword;
  String get firstName;
  String get lastName;
  String get phone;
  String get loginToContinue;
  String get createAccount;
  String get alreadyHaveAccount;
  String get dontHaveAccount;
  String get invalidEmail;
  String get passwordTooShort;
  String get passwordsDontMatch;
  String get loginSuccess;
  String get loginFailed;
  String get registrationSuccess;
  String get registrationFailed;

  // Social Authentication
  String get continueWithGoogle;
  String get continueWithFacebook;
  String get continueWithApple;
  String get orContinueWith;

  // Profile
  String get profile;
  String get editProfile;
  String get personalInfo;
  String get changePassword;
  String get notifications;
  String get settings;
  String get language;
  String get privacy;
  String get terms;
  String get support;
  String get about;
  String get version;

  // Merchant Dashboard
  String get dashboard;
  String get overview;
  String get bookings;
  String get services;
  String get customers;
  String get analytics;
  String get calendar;
  String get earnings;
  String get reviews;
  String get messages;
  String get businessProfile;

  // Bookings
  String get newBooking;
  String get upcomingBookings;
  String get pastBookings;
  String get todaysBookings;
  String get bookingDetails;
  String get customerDetails;
  String get serviceDetails;
  String get bookingTime;
  String get bookingDate;
  String get bookingStatus;
  String get confirmBooking;
  String get cancelBooking;
  String get rescheduleBooking;
  String get completeBooking;
  String get pendingStatus;
  String get confirmed;
  String get completed;
  String get cancelled;
  String get rescheduled;

  // Services
  String get addService;
  String get editService;
  String get serviceName;
  String get serviceDescription;
  String get servicePrice;
  String get serviceDuration;
  String get serviceCategory;
  String get serviceImages;
  String get availableServices;
  String get popularServices;
  String get featuredServices;

  // Calendar
  String get selectDate;
  String get selectTime;
  String get availability;
  String get workingHours;
  String get breakTime;
  String get dayOff;
  String get setAvailability;

  // Payments
  String get payment;
  String get paymentMethod;
  String get cardNumber;
  String get expiryDate;
  String get cvv;
  String get billingAddress;
  String get payNow;
  String get paymentSuccess;
  String get paymentFailed;
  String get refund;
  String get invoice;

  // Reviews
  String get rating;
  String get writeReview;
  String get submitReview;
  String get reviewSubmitted;
  String get customerReviews;
  String get averageRating;
  String get totalReviews;

  // Chat
  String get chat;
  String get conversations;
  String get newMessage;
  String get typeMessage;
  String get sendMessage;
  String get online;
  String get offline;
  String get lastSeen;

  // Notifications
  String get notification;
  String get notificationSettings;
  String get pushNotifications;
  String get emailNotifications;
  String get smsNotifications;
  String get marketingEmails;
  String get bookingReminders;
  String get promotionalOffers;

  // Business
  String get businessName;
  String get businessAddress;
  String get businessPhone;
  String get businessEmail;
  String get businessHours;
  String get businessDescription;
  String get businessCategory;
  String get businessImages;
  String get verificationStatus;
  String get verified;
  String get pendingVerification;
  String get rejected;

  // Analytics
  String get totalBookings;
  String get totalEarnings;
  String get totalCustomers;
  String get averageRatingAnalytics;
  String get thisMonthAnalytics;
  String get lastMonth;
  String get thisWeekAnalytics;
  String get lastWeek;
  String get todayAnalytics;
  String get yesterdayAnalytics;

  // Invoices
  String get invoices;
  String get createInvoice;
  String get invoiceNumber;
  String get invoiceDate;
  String get dueDate;
  String get invoiceAmount;
  String get paid;
  String get unpaid;
  String get overdue;
  String get sendInvoice;
  String get downloadInvoice;

  // Errors
  String get networkError;
  String get serverError;
  String get unknownError;
  String get validationError;
  String get authenticationError;
  String get permissionDenied;
  String get resourceNotFound;
  String get timeoutError;

  // Success Messages
  String get operationSuccessful;
  String get dataSaved;
  String get dataUpdated;
  String get dataDeleted;
  String get emailSent;
  String get passwordChanged;
  String get profileUpdated;

  // Time and Date
  String get morning;
  String get afternoon;
  String get evening;
  String get night;
  String get todayTime;
  String get tomorrow;
  String get yesterdayTime;
  String get thisWeekTime;
  String get nextWeek;
  String get thisMonthTime;
  String get nextMonth;

  // Status Messages
  String get active;
  String get inactive;
  String get available;
  String get unavailable;
  String get busy;
  String get free;

  // Currency and Numbers
  String get currency;
  String price(String amount);
  String discount(String percentage);
  String duration(int minutes);
  String reviewCount(int count);
  String bookingCount(int count);

  // GDPR Compliance
  String get privacySettings;
  String get consentManagement;
  String get downloadMyData;
  String get correctMyData;
  String get deleteMyAccount;
  String get viewPrivacyPolicy;
  String get gdprActions;
  String get required;
  String get decline;
  String get acceptConsent;
  String get acceptAll;
  String get rejectAll;
  String get customizeCookies;
  String get saveSettings;
  String get grant;
  String get withdraw;
  String get givenOn;
  String get withdrawnOn;
  String get expiresOn;
  String get currentConsents;
  String get quickActions;
  String get revokeAllOptional;
  String get updateConsents;
  String get updateConsentsDescription;
  String get yourDataRights;
  String get consentManagementDescription;
  String get errorLoadingConsents;
  String get errorLoadingPrivacySettings;
  String get consentWithdrawn;
  String get consentGiven;
  String get consentUpdateError;
  String get allOptionalConsentsRevoked;

  // GDPR Consent Purposes
  String get gdprConsentRequired;
  String get gdprConsentPurposes;
  String get gdprConsentNote;
  String get gdprConsentGiven;
  String get gdprConsentError;
  String get gdprEssentialPurpose;
  String get gdprAnalyticsPurpose;
  String get gdprMarketingPurpose;
  String get gdprPersonalizationPurpose;
  String get gdprCommunicationPurpose;
  String get gdprLocationPurpose;
  String get gdprSocialMediaPurpose;
  String get gdprEssentialDescription;
  String get gdprAnalyticsDescription;
  String get gdprMarketingDescription;
  String get gdprPersonalizationDescription;
  String get gdprCommunicationDescription;
  String get gdprLocationDescription;
  String get gdprSocialMediaDescription;

  // Privacy Settings Categories
  String get marketingCommunications;
  String get dataProcessing;
  String get locationAndSocial;
  String get emailMarketing;
  String get emailMarketingDescription;
  String get smsMarketing;
  String get smsMarketingDescription;
  String get pushNotificationsDescription;
  String get analyticsProcessing;
  String get analyticsProcessingDescription;
  String get personalizationProcessing;
  String get personalizationProcessingDescription;
  String get locationTracking;
  String get locationTrackingDescription;
  String get socialMediaIntegration;
  String get socialMediaIntegrationDescription;
  String get privacySettingsSaved;
  String get privacySettingsError;
  String get downloadMyDataDescription;
  String get correctMyDataDescription;
  String get deleteMyAccountDescription;
  String get viewPrivacyPolicyDescription;

  // Cookie Consent
  String get cookieConsentTitle;
  String get cookieConsentMessage;
  String get essentialCookies;
  String get essentialCookiesDescription;
  String get analyticsCookies;
  String get analyticsCookiesDescription;
  String get marketingCookies;
  String get marketingCookiesDescription;
  String get functionalCookies;
  String get functionalCookiesDescription;
  String get cookieSettingsSaved;
  String get cookieSettingsError;

  // Data Export
  String get dataExportTitle;
  String get dataExportDescription;
  String get requestDataExport;
  String get dataExportInfo;
  String get dataToInclude;
  String get personalInformation;
  String get personalInformationDesc;
  String get accountData;
  String get accountDataDesc;
  String get bookingHistory;
  String get bookingHistoryDesc;
  String get paymentInformation;
  String get paymentInformationDesc;
  String get communicationHistory;
  String get communicationHistoryDesc;
  String get preferences;
  String get preferencesDesc;
  String get submitRequest;
  String get activeRequest;
  String get requestHistory;
  String get requestId;
  String get submittedOn;
  String get status;
  String get completedOn;
  String get downloadFile;
  String get cancelRequest;
  String get checkStatus;
  String get dataExportRequested;
  String get dataExportError;
  String get errorLoadingRequests;
  String get fileDownloaded;
  String get downloadError;
  String get requestCancelled;
  String get cancelRequestError;

  // Account Deletion
  String get accountDeletionWarning;
  String get accountDeletionWarningDescription;
  String get deletionRequestExists;
  String get existingDeletionDescription;
  String get pendingDeletionRequest;
  String get whatHappensWhenDeleted;
  String get deletionItem1;
  String get deletionItem2;
  String get deletionItem3;
  String get deletionItem4;
  String get deletionItem5;
  String get dataRetentionInfo;
  String get importantNote;
  String get dataRetentionDescription;
  String get reasonForDeletion;
  String get additionalFeedback;
  String get feedbackOptional;
  String get feedbackHint;
  String get confirmAccountDeletion;
  String get confirmAccountDeletionDescription;
  String get deleteAccountPermanently;
  String get cancelDeletionRequest;
  String get cancelDeletionConfirmation;
  String get scheduledFor;
  String get reason;
  String get deletionRequestSubmitted;
  String get deletionRequestError;
  String get deletionRequestCancelled;
  String get cancelDeletionError;

  // Additional UI Actions
  String get share;
  String get copyLink;
  String get textSize;
  String get privacyPolicy;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'et'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'et': return AppLocalizationsEt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue on GitHub with a '
    'reproducible sample app and the gen-l10n configuration that was used.'
  );
}