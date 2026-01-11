/// Base exception class for API-related errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  ApiException(this.message, [this.statusCode, this.details]);

  @override
  String toString() => 'ApiException: $message';
}

/// Network-related exceptions
class NetworkException extends ApiException {
  NetworkException(String message) : super(message);

  @override
  String toString() => 'NetworkException: $message';
}

/// Authentication-related exceptions
class UnauthorizedException extends ApiException {
  UnauthorizedException(String message) : super(message, 401);

  @override
  String toString() => 'UnauthorizedException: $message';
}

/// Authorization-related exceptions
class ForbiddenException extends ApiException {
  ForbiddenException(String message) : super(message, 403);

  @override
  String toString() => 'ForbiddenException: $message';
}

/// Resource not found exceptions
class NotFoundException extends ApiException {
  NotFoundException(String message) : super(message, 404);

  @override
  String toString() => 'NotFoundException: $message';
}

/// Bad request exceptions
class BadRequestException extends ApiException {
  BadRequestException(String message, [dynamic errors]) : super(message, 400, errors);

  @override
  String toString() => 'BadRequestException: $message';
}

/// Validation exceptions
class ValidationException extends ApiException {
  final Map<String, List<String>>? fieldErrors;

  ValidationException(String message, [this.fieldErrors]) : super(message, 422, fieldErrors);

  @override
  String toString() => 'ValidationException: $message';
  
  String? getFieldError(String field) {
    final errors = fieldErrors?[field];
    return errors?.isNotEmpty == true ? errors!.first : null;
  }
  
  List<String> getFieldErrors(String field) {
    return fieldErrors?[field] ?? [];
  }
  
  List<String> get allErrors {
    final errors = <String>[];
    fieldErrors?.values.forEach((fieldErrors) {
      errors.addAll(fieldErrors);
    });
    return errors;
  }
}

/// Server error exceptions
class ServerException extends ApiException {
  ServerException(String message) : super(message, 500);

  @override
  String toString() => 'ServerException: $message';
}

/// Rate limiting exceptions
class RateLimitException extends ApiException {
  final Duration? retryAfter;

  RateLimitException(String message, [this.retryAfter]) : super(message, 429);

  @override
  String toString() => 'RateLimitException: $message';
}

/// Cache-related exceptions
class CacheException extends ApiException {
  CacheException(String message) : super(message);

  @override
  String toString() => 'CacheException: $message';
}

/// Payment-related exceptions
class PaymentException extends ApiException {
  final String? paymentIntentId;
  final String? errorCode;

  PaymentException(
    String message, {
    this.paymentIntentId,
    this.errorCode,
    int? statusCode,
  }) : super(message, statusCode);

  @override
  String toString() => 'PaymentException: $message';
}

/// Booking-related exceptions
class BookingException extends ApiException {
  final String? bookingId;

  BookingException(String message, [this.bookingId]) : super(message);

  @override
  String toString() => 'BookingException: $message';
}

/// Location-related exceptions
class LocationException extends ApiException {
  LocationException(String message) : super(message);

  @override
  String toString() => 'LocationException: $message';
}