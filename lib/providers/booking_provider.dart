import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/salon.dart';

// Booking state model
class BookingState {
  final int currentStep;
  final List<Service> selectedServices;
  final StaffMember? selectedStaff;
  final DateTime? selectedDate;
  final String? selectedTimeSlot;
  final List<String> availableTimeSlots;
  final bool isLoading;
  final String? error;

  const BookingState({
    this.currentStep = 0,
    this.selectedServices = const [],
    this.selectedStaff,
    this.selectedDate,
    this.selectedTimeSlot,
    this.availableTimeSlots = const [],
    this.isLoading = false,
    this.error,
  });

  BookingState copyWith({
    int? currentStep,
    List<Service>? selectedServices,
    StaffMember? selectedStaff,
    DateTime? selectedDate,
    String? selectedTimeSlot,
    List<String>? availableTimeSlots,
    bool? isLoading,
    String? error,
  }) {
    return BookingState(
      currentStep: currentStep ?? this.currentStep,
      selectedServices: selectedServices ?? this.selectedServices,
      selectedStaff: selectedStaff ?? this.selectedStaff,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  bool canContinueToNextStep() {
    switch (currentStep) {
      case 0:
        return selectedServices.isNotEmpty;
      case 1:
        return selectedStaff != null;
      case 2:
        return selectedDate != null && selectedTimeSlot != null;
      case 3:
        return true;
      default:
        return false;
    }
  }
}

// Booking state notifier
class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier() : super(const BookingState());

  // Available time slots for simulation
  final List<String> _allTimeSlots = [
    '09:00 AM', '09:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM',
    '12:00 PM', '12:30 PM', '01:00 PM', '01:30 PM', '02:00 PM', '02:30 PM',
    '03:00 PM', '03:30 PM', '04:00 PM', '04:30 PM', '05:00 PM', '05:30 PM',
  ];

  void initializeWithService(Service service) {
    state = state.copyWith(
      selectedServices: [service],
      currentStep: 0, // Start at service selection with pre-selected service
    );
  }

  void selectService(Service service) {
    final currentServices = List<Service>.from(state.selectedServices);
    if (currentServices.contains(service)) {
      currentServices.remove(service);
    } else {
      currentServices.add(service);
    }
    state = state.copyWith(selectedServices: currentServices);
  }

  void removeService(Service service) {
    final currentServices = List<Service>.from(state.selectedServices);
    currentServices.remove(service);
    state = state.copyWith(selectedServices: currentServices);
  }

  void clearServices() {
    state = state.copyWith(selectedServices: []);
  }

  void selectStaff(StaffMember staff) {
    state = state.copyWith(selectedStaff: staff);
  }

  void selectDate(DateTime date) {
    state = state.copyWith(
      selectedDate: date,
      selectedTimeSlot: null, // Reset time selection
      isLoading: true,
    );

    // Simulate API call to get available time slots
    Future.delayed(const Duration(milliseconds: 500), () {
      // Simulate some unavailable slots
      final availableSlots = _allTimeSlots.where((slot) {
        final index = _allTimeSlots.indexOf(slot);
        return index % 3 != 0; // Make every 3rd slot unavailable
      }).toList();

      state = state.copyWith(
        availableTimeSlots: availableSlots,
        isLoading: false,
        error: null,
      );
    });
  }

  void selectTimeSlot(String timeSlot) {
    state = state.copyWith(selectedTimeSlot: timeSlot);
  }

  void nextStep() {
    if (state.canContinueToNextStep() && state.currentStep < 3) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void goToStep(int step) {
    if (step >= 0 && step <= 3) {
      state = state.copyWith(currentStep: step);
    }
  }

  Future<bool> confirmBooking() async {
    if (!state.canContinueToNextStep()) return false;

    state = state.copyWith(isLoading: true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      state = state.copyWith(
        isLoading: false,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const BookingState();
  }
}

// Provider for booking state
final bookingProvider = StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  return BookingNotifier();
});