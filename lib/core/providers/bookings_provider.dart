import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/bookings_repository.dart';

// Bookings providers using real API
final apiBookingsProvider = FutureProvider.family<Map<String, dynamic>, BookingsParams>((ref, params) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getBookings(
    page: params.page,
    limit: params.limit,
    status: params.status,
    startDate: params.startDate,
    endDate: params.endDate,
    sortBy: params.sortBy,
    sortOrder: params.sortOrder,
  );
});

// Upcoming bookings provider
final apiUpcomingBookingsProvider = FutureProvider.family<List<Map<String, dynamic>>, int>((ref, limit) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getUpcomingBookings(limit: limit);
});

// Past bookings provider
final apiPastBookingsProvider = FutureProvider.family<Map<String, dynamic>, PaginationParams>((ref, params) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getPastBookings(
    page: params.page,
    limit: params.limit,
  );
});

// Booking details provider
final apiBookingDetailsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, bookingId) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getBookingById(bookingId);
});

// Booking availability provider
final apiBookingAvailabilityProvider = FutureProvider.family<Map<String, dynamic>, AvailabilityParams>((ref, params) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getAvailability(
    serviceId: params.serviceId,
    date: params.date,
    duration: params.duration,
  );
});

// Booking stats provider (for merchants)
final apiBookingStatsProvider = FutureProvider.family<Map<String, dynamic>, StatsParams>((ref, params) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getBookingStats(
    startDate: params.startDate,
    endDate: params.endDate,
    groupBy: params.groupBy,
  );
});

// Merchant bookings provider
final apiMerchantBookingsProvider = FutureProvider.family<Map<String, dynamic>, MerchantBookingsParams>((ref, params) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getMerchantBookings(
    page: params.page,
    limit: params.limit,
    status: params.status,
    startDate: params.startDate,
    endDate: params.endDate,
    serviceId: params.serviceId,
    sortBy: params.sortBy,
    sortOrder: params.sortOrder,
  );
});

// Booking notifications provider
final apiBookingNotificationsProvider = FutureProvider.family<Map<String, dynamic>, NotificationParams>((ref, params) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getBookingNotifications(
    page: params.page,
    limit: params.limit,
    read: params.read,
  );
});

// Booking invoice provider
final apiBookingInvoiceProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, bookingId) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getBookingInvoice(bookingId);
});

// Bookings state notifier for managing booking operations
class BookingsNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final BookingsRepository _repository;

  BookingsNotifier(this._repository) : super(const AsyncValue.loading());

  // Create new booking
  Future<Map<String, dynamic>?> createBooking({
    required String serviceId,
    required String merchantId,
    required String appointmentTime,
    required double totalAmount,
    String? notes,
    Map<String, dynamic>? customerInfo,
    String? paymentMethodId,
    String? promoCode,
  }) async {
    try {
      final booking = await _repository.createBooking(
        serviceId: serviceId,
        merchantId: merchantId,
        appointmentTime: appointmentTime,
        totalAmount: totalAmount,
        notes: notes,
        customerInfo: customerInfo,
        paymentMethodId: paymentMethodId,
        promoCode: promoCode,
      );

      // Refresh bookings list
      await refreshBookings();
      
      return booking;
    } catch (e) {
      print('Failed to create booking: $e');
      return null;
    }
  }

  // Update booking
  Future<Map<String, dynamic>?> updateBooking(
    String bookingId, {
    String? appointmentTime,
    String? status,
    String? notes,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final booking = await _repository.updateBooking(
        bookingId,
        appointmentTime: appointmentTime,
        status: status,
        notes: notes,
        metadata: metadata,
      );

      // Refresh bookings list
      await refreshBookings();
      
      return booking;
    } catch (e) {
      print('Failed to update booking: $e');
      return null;
    }
  }

  // Cancel booking
  Future<bool> cancelBooking(
    String bookingId, {
    String? reason,
    bool? requestRefund = false,
  }) async {
    try {
      await _repository.cancelBooking(
        bookingId,
        reason: reason,
        requestRefund: requestRefund,
      );

      // Refresh bookings list
      await refreshBookings();
      
      return true;
    } catch (e) {
      print('Failed to cancel booking: $e');
      return false;
    }
  }

  // Reschedule booking
  Future<Map<String, dynamic>?> rescheduleBooking(
    String bookingId, {
    required String newAppointmentTime,
    String? reason,
  }) async {
    try {
      final booking = await _repository.rescheduleBooking(
        bookingId,
        newAppointmentTime: newAppointmentTime,
        reason: reason,
      );

      // Refresh bookings list
      await refreshBookings();
      
      return booking;
    } catch (e) {
      print('Failed to reschedule booking: $e');
      return null;
    }
  }

  // Confirm booking (for merchants)
  Future<Map<String, dynamic>?> confirmBooking(String bookingId) async {
    try {
      final booking = await _repository.confirmBooking(bookingId);

      // Refresh bookings list
      await refreshBookings();
      
      return booking;
    } catch (e) {
      print('Failed to confirm booking: $e');
      return null;
    }
  }

  // Complete booking (for merchants)
  Future<Map<String, dynamic>?> completeBooking(
    String bookingId, {
    String? notes,
    List<String>? images,
    Map<String, dynamic>? serviceDetails,
  }) async {
    try {
      final booking = await _repository.completeBooking(
        bookingId,
        notes: notes,
        images: images,
        serviceDetails: serviceDetails,
      );

      // Refresh bookings list
      await refreshBookings();
      
      return booking;
    } catch (e) {
      print('Failed to complete booking: $e');
      return null;
    }
  }

  // Add review to booking
  Future<Map<String, dynamic>?> addBookingReview(
    String bookingId, {
    required int rating,
    String? comment,
    List<String>? images,
    Map<String, dynamic>? criteria,
  }) async {
    try {
      final review = await _repository.addBookingReview(
        bookingId,
        rating: rating,
        comment: comment,
        images: images,
        criteria: criteria,
      );

      return review;
    } catch (e) {
      print('Failed to add booking review: $e');
      return null;
    }
  }

  // Request refund
  Future<bool> requestRefund(
    String bookingId, {
    required String reason,
    double? amount,
    String? additionalInfo,
  }) async {
    try {
      await _repository.requestRefund(
        bookingId,
        reason: reason,
        amount: amount,
        additionalInfo: additionalInfo,
      );

      return true;
    } catch (e) {
      print('Failed to request refund: $e');
      return false;
    }
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _repository.markNotificationAsRead(notificationId);
    } catch (e) {
      print('Failed to mark notification as read: $e');
    }
  }

  // Refresh bookings list
  Future<void> refreshBookings() async {
    try {
      state = const AsyncValue.loading();
      final result = await _repository.getBookings();
      final bookings = List<Map<String, dynamic>>.from(result['bookings'] ?? []);
      state = AsyncValue.data(bookings);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // Load bookings with parameters
  Future<void> loadBookings({
    int page = 1,
    int limit = 20,
    String? status,
    String? startDate,
    String? endDate,
    String? sortBy = 'createdAt',
    String? sortOrder = 'desc',
  }) async {
    try {
      state = const AsyncValue.loading();
      final result = await _repository.getBookings(
        page: page,
        limit: limit,
        status: status,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );
      final bookings = List<Map<String, dynamic>>.from(result['bookings'] ?? []);
      state = AsyncValue.data(bookings);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

// Provider for bookings notifier
final bookingsNotifierProvider = StateNotifierProvider<BookingsNotifier, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  final repository = ref.watch(bookingsRepositoryProvider);
  return BookingsNotifier(repository);
});

// Parameter classes
class BookingsParams {
  final int page;
  final int limit;
  final String? status;
  final String? startDate;
  final String? endDate;
  final String? sortBy;
  final String? sortOrder;

  const BookingsParams({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.startDate,
    this.endDate,
    this.sortBy = 'createdAt',
    this.sortOrder = 'desc',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingsParams &&
          runtimeType == other.runtimeType &&
          page == other.page &&
          limit == other.limit &&
          status == other.status &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          sortBy == other.sortBy &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(page, limit, status, startDate, endDate, sortBy, sortOrder);
}

class PaginationParams {
  final int page;
  final int limit;

  const PaginationParams({
    this.page = 1,
    this.limit = 20,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginationParams &&
          runtimeType == other.runtimeType &&
          page == other.page &&
          limit == other.limit;

  @override
  int get hashCode => Object.hash(page, limit);
}

class AvailabilityParams {
  final String serviceId;
  final String date;
  final int? duration;

  const AvailabilityParams({
    required this.serviceId,
    required this.date,
    this.duration,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AvailabilityParams &&
          runtimeType == other.runtimeType &&
          serviceId == other.serviceId &&
          date == other.date &&
          duration == other.duration;

  @override
  int get hashCode => Object.hash(serviceId, date, duration);
}

class StatsParams {
  final String? startDate;
  final String? endDate;
  final String? groupBy;

  const StatsParams({
    this.startDate,
    this.endDate,
    this.groupBy = 'day',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatsParams &&
          runtimeType == other.runtimeType &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          groupBy == other.groupBy;

  @override
  int get hashCode => Object.hash(startDate, endDate, groupBy);
}

class MerchantBookingsParams {
  final int page;
  final int limit;
  final String? status;
  final String? startDate;
  final String? endDate;
  final String? serviceId;
  final String? sortBy;
  final String? sortOrder;

  const MerchantBookingsParams({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.startDate,
    this.endDate,
    this.serviceId,
    this.sortBy = 'appointmentTime',
    this.sortOrder = 'asc',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MerchantBookingsParams &&
          runtimeType == other.runtimeType &&
          page == other.page &&
          limit == other.limit &&
          status == other.status &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          serviceId == other.serviceId &&
          sortBy == other.sortBy &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(page, limit, status, startDate, endDate, serviceId, sortBy, sortOrder);
}

class NotificationParams {
  final int page;
  final int limit;
  final bool? read;

  const NotificationParams({
    this.page = 1,
    this.limit = 20,
    this.read,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationParams &&
          runtimeType == other.runtimeType &&
          page == other.page &&
          limit == other.limit &&
          read == other.read;

  @override
  int get hashCode => Object.hash(page, limit, read);
}