import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/services/bookings_api_service.dart';

class BookingsRepository {
  final BookingsApiService _apiService;

  BookingsRepository(this._apiService);

  // Get user bookings with filters
  Future<Map<String, dynamic>> getBookings({
    int page = 1,
    int limit = 20,
    String? status,
    String? startDate,
    String? endDate,
    String? sortBy = 'createdAt',
    String? sortOrder = 'desc',
  }) async {
    final result = await _apiService.getBookings(
      page: page,
      limit: limit,
      status: status,
      startDate: startDate,
      endDate: endDate,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    return _transformBookingsResponse(result);
  }

  // Get booking by ID
  Future<Map<String, dynamic>> getBookingById(String bookingId) async {
    final result = await _apiService.getBookingById(bookingId);
    return result['booking'] ?? result;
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
    final result = await _apiService.createBooking(
      serviceId: serviceId,
      merchantId: merchantId,
      appointmentTime: appointmentTime,
      totalAmount: totalAmount,
      notes: notes,
      customerInfo: customerInfo,
      paymentMethodId: paymentMethodId,
      promoCode: promoCode,
    );

    return result['booking'] ?? result;
  }

  // Update booking
  Future<Map<String, dynamic>> updateBooking(
    String bookingId, {
    String? appointmentTime,
    String? status,
    String? notes,
    Map<String, dynamic>? metadata,
  }) async {
    final result = await _apiService.updateBooking(
      bookingId,
      appointmentTime: appointmentTime,
      status: status,
      notes: notes,
      metadata: metadata,
    );

    return result['booking'] ?? result;
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(
    String bookingId, {
    String? reason,
    bool? requestRefund = false,
  }) async {
    final result = await _apiService.cancelBooking(
      bookingId,
      reason: reason,
      requestRefund: requestRefund,
    );

    return result;
  }

  // Reschedule booking
  Future<Map<String, dynamic>> rescheduleBooking(
    String bookingId, {
    required String newAppointmentTime,
    String? reason,
  }) async {
    final result = await _apiService.rescheduleBooking(
      bookingId,
      newAppointmentTime: newAppointmentTime,
      reason: reason,
    );

    return result['booking'] ?? result;
  }

  // Get upcoming bookings
  Future<List<Map<String, dynamic>>> getUpcomingBookings({
    int limit = 10,
    int? days = 7,
  }) async {
    final result = await _apiService.getUpcomingBookings(
      limit: limit,
      days: days,
    );

    return List<Map<String, dynamic>>.from(result['bookings'] ?? []);
  }

  // Get past bookings
  Future<Map<String, dynamic>> getPastBookings({
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _apiService.getPastBookings(
      page: page,
      limit: limit,
    );

    return _transformBookingsResponse(result);
  }

  // Get booking availability
  Future<Map<String, dynamic>> getAvailability({
    required String serviceId,
    required String date,
    int? duration,
  }) async {
    return await _apiService.getAvailability(
      serviceId: serviceId,
      date: date,
      duration: duration,
    );
  }

  // Get booking stats (for merchants)
  Future<Map<String, dynamic>> getBookingStats({
    String? startDate,
    String? endDate,
    String? groupBy = 'day',
  }) async {
    return await _apiService.getBookingStats(
      startDate: startDate,
      endDate: endDate,
      groupBy: groupBy,
    );
  }

  // Reviews and feedback
  Future<Map<String, dynamic>> addBookingReview(
    String bookingId, {
    required int rating,
    String? comment,
    List<String>? images,
    Map<String, dynamic>? criteria,
  }) async {
    final result = await _apiService.addBookingReview(
      bookingId,
      rating: rating,
      comment: comment,
      images: images,
      criteria: criteria,
    );

    return result['review'] ?? result;
  }

  // Get booking invoice
  Future<Map<String, dynamic>> getBookingInvoice(String bookingId) async {
    return await _apiService.getBookingInvoice(bookingId);
  }

  // Request refund
  Future<Map<String, dynamic>> requestRefund(
    String bookingId, {
    required String reason,
    double? amount,
    String? additionalInfo,
  }) async {
    return await _apiService.requestRefund(
      bookingId,
      reason: reason,
      amount: amount,
      additionalInfo: additionalInfo,
    );
  }

  // Merchant-specific methods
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
    final result = await _apiService.getMerchantBookings(
      page: page,
      limit: limit,
      status: status,
      startDate: startDate,
      endDate: endDate,
      serviceId: serviceId,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    return _transformBookingsResponse(result);
  }

  Future<Map<String, dynamic>> confirmBooking(String bookingId) async {
    final result = await _apiService.confirmBooking(bookingId);
    return result['booking'] ?? result;
  }

  Future<Map<String, dynamic>> completeBooking(
    String bookingId, {
    String? notes,
    List<String>? images,
    Map<String, dynamic>? serviceDetails,
  }) async {
    final result = await _apiService.completeBooking(
      bookingId,
      notes: notes,
      images: images,
      serviceDetails: serviceDetails,
    );

    return result['booking'] ?? result;
  }

  // Notifications
  Future<Map<String, dynamic>> getBookingNotifications({
    int page = 1,
    int limit = 20,
    bool? read,
  }) async {
    final result = await _apiService.getBookingNotifications(
      page: page,
      limit: limit,
      read: read,
    );

    return _transformNotificationsResponse(result);
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _apiService.markNotificationAsRead(notificationId);
  }

  // Helper methods for data transformation
  Map<String, dynamic> _transformBookingsResponse(Map<String, dynamic> apiResponse) {
    return {
      'bookings': List<Map<String, dynamic>>.from(apiResponse['bookings'] ?? []),
      'pagination': {
        'page': apiResponse['page'] ?? 1,
        'limit': apiResponse['limit'] ?? 20,
        'total': apiResponse['total'] ?? 0,
        'totalPages': apiResponse['totalPages'] ?? 1,
        'hasNext': apiResponse['hasNext'] ?? false,
        'hasPrev': apiResponse['hasPrev'] ?? false,
      },
      'meta': apiResponse['meta'] ?? {},
    };
  }

  Map<String, dynamic> _transformNotificationsResponse(Map<String, dynamic> apiResponse) {
    return {
      'notifications': List<Map<String, dynamic>>.from(apiResponse['notifications'] ?? []),
      'pagination': {
        'page': apiResponse['page'] ?? 1,
        'limit': apiResponse['limit'] ?? 20,
        'total': apiResponse['total'] ?? 0,
        'totalPages': apiResponse['totalPages'] ?? 1,
        'hasNext': apiResponse['hasNext'] ?? false,
        'hasPrev': apiResponse['hasPrev'] ?? false,
      },
      'unreadCount': apiResponse['unreadCount'] ?? 0,
    };
  }
}

// Provider for bookings repository
final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  final apiService = ref.watch(bookingsApiServiceProvider);
  return BookingsRepository(apiService);
});