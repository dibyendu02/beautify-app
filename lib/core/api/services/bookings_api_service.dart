import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';

class BookingsApiService {
  final ApiClient _apiClient;

  BookingsApiService(this._apiClient);

  // Get user bookings
  Future<Map<String, dynamic>> getBookings({
    int page = 1,
    int limit = 20,
    String? status,
    String? startDate,
    String? endDate,
    String? sortBy = 'createdAt',
    String? sortOrder = 'desc',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get booking by ID
  Future<Map<String, dynamic>> getBookingById(String bookingId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings/$bookingId',
    );

    return response.data!;
  }

  // Create new booking
  Future<Map<String, dynamic>> createBooking({
    required String serviceId,
    required String merchantId,
    required String appointmentTime,
    required double totalAmount,
    String? notes,
    Map<String, dynamic>? customerInfo,
    String? paymentMethodId,
    String? promoCode,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings',
      data: {
        'serviceId': serviceId,
        'merchantId': merchantId,
        'appointmentTime': appointmentTime,
        'totalAmount': totalAmount,
        if (notes != null) 'notes': notes,
        if (customerInfo != null) 'customerInfo': customerInfo,
        if (paymentMethodId != null) 'paymentMethodId': paymentMethodId,
        if (promoCode != null) 'promoCode': promoCode,
      },
    );

    return response.data!;
  }

  // Update booking
  Future<Map<String, dynamic>> updateBooking(
    String bookingId, {
    String? appointmentTime,
    String? status,
    String? notes,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/bookings/$bookingId',
      data: {
        if (appointmentTime != null) 'appointmentTime': appointmentTime,
        if (status != null) 'status': status,
        if (notes != null) 'notes': notes,
        if (metadata != null) 'metadata': metadata,
      },
    );

    return response.data!;
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(
    String bookingId, {
    String? reason,
    bool? requestRefund = false,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings/$bookingId/cancel',
      data: {
        if (reason != null) 'reason': reason,
        'requestRefund': requestRefund,
      },
    );

    return response.data!;
  }

  // Reschedule booking
  Future<Map<String, dynamic>> rescheduleBooking(
    String bookingId, {
    required String newAppointmentTime,
    String? reason,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings/$bookingId/reschedule',
      data: {
        'newAppointmentTime': newAppointmentTime,
        if (reason != null) 'reason': reason,
      },
    );

    return response.data!;
  }

  // Confirm booking (for merchants)
  Future<Map<String, dynamic>> confirmBooking(String bookingId) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings/$bookingId/confirm',
    );

    return response.data!;
  }

  // Complete booking (for merchants)
  Future<Map<String, dynamic>> completeBooking(
    String bookingId, {
    String? notes,
    List<String>? images,
    Map<String, dynamic>? serviceDetails,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings/$bookingId/complete',
      data: {
        if (notes != null) 'notes': notes,
        if (images != null) 'images': images,
        if (serviceDetails != null) 'serviceDetails': serviceDetails,
      },
    );

    return response.data!;
  }

  // Get booking availability
  Future<Map<String, dynamic>> getAvailability({
    required String serviceId,
    required String date,
    int? duration,
  }) async {
    final queryParams = <String, dynamic>{
      'serviceId': serviceId,
      'date': date,
      if (duration != null) 'duration': duration,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings/availability',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get booking stats (for merchants)
  Future<Map<String, dynamic>> getBookingStats({
    String? startDate,
    String? endDate,
    String? groupBy = 'day', // day, week, month
  }) async {
    final queryParams = <String, dynamic>{
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      'groupBy': groupBy,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings/stats',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get upcoming bookings
  Future<Map<String, dynamic>> getUpcomingBookings({
    int limit = 10,
    int? days = 7,
  }) async {
    final queryParams = <String, dynamic>{
      'status': 'confirmed',
      'upcoming': true,
      'limit': limit,
      if (days != null) 'days': days,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get past bookings
  Future<Map<String, dynamic>> getPastBookings({
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      'past': true,
      'sortBy': 'appointmentTime',
      'sortOrder': 'desc',
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Add review to booking
  Future<Map<String, dynamic>> addBookingReview(
    String bookingId, {
    required int rating,
    String? comment,
    List<String>? images,
    Map<String, dynamic>? criteria,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings/$bookingId/review',
      data: {
        'rating': rating,
        if (comment != null) 'comment': comment,
        if (images != null) 'images': images,
        if (criteria != null) 'criteria': criteria,
      },
    );

    return response.data!;
  }

  // Get booking invoice
  Future<Map<String, dynamic>> getBookingInvoice(String bookingId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings/$bookingId/invoice',
    );

    return response.data!;
  }

  // Request booking refund
  Future<Map<String, dynamic>> requestRefund(
    String bookingId, {
    required String reason,
    double? amount,
    String? additionalInfo,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/bookings/$bookingId/refund',
      data: {
        'reason': reason,
        if (amount != null) 'amount': amount,
        if (additionalInfo != null) 'additionalInfo': additionalInfo,
      },
    );

    return response.data!;
  }

  // Get merchant bookings (for merchant users)
  Future<Map<String, dynamic>> getMerchantBookings({
    int page = 1,
    int limit = 20,
    String? status,
    String? startDate,
    String? endDate,
    String? serviceId,
    String? sortBy = 'appointmentTime',
    String? sortOrder = 'asc',
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (serviceId != null) 'serviceId': serviceId,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/merchants/bookings',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get booking notifications
  Future<Map<String, dynamic>> getBookingNotifications({
    int page = 1,
    int limit = 20,
    bool? read,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (read != null) 'read': read,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/bookings/notifications',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    await _apiClient.put(
      '/bookings/notifications/$notificationId/read',
    );
  }
}

// Provider for bookings API service
final bookingsApiServiceProvider = Provider<BookingsApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return BookingsApiService(apiClient);
});