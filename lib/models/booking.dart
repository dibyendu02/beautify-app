class Booking {
  final String id;
  final String customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String? customerPhoto;
  final String service;
  final String? serviceId;
  final String? salonId;
  final String? salonName;
  final DateTime appointmentTime;
  final int duration; // in minutes
  final String status; // pending, confirmed, in_progress, completed, cancelled
  final double totalPrice;
  final String? paymentStatus; // pending, paid, refunded
  final String? paymentMethod;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Booking({
    required this.id,
    required this.customerName,
    this.customerPhone,
    this.customerEmail,
    this.customerPhoto,
    required this.service,
    this.serviceId,
    this.salonId,
    this.salonName,
    required this.appointmentTime,
    this.duration = 60,
    required this.status,
    required this.totalPrice,
    this.paymentStatus,
    this.paymentMethod,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String?,
      customerEmail: json['customer_email'] as String?,
      customerPhoto: json['customer_photo'] as String?,
      service: json['service'] as String,
      serviceId: json['service_id'] as String?,
      salonId: json['salon_id'] as String?,
      salonName: json['salon_name'] as String?,
      appointmentTime: DateTime.parse(json['appointment_time'] as String),
      duration: json['duration'] as int? ?? 60,
      status: json['status'] as String,
      totalPrice: (json['total_price'] as num).toDouble(),
      paymentStatus: json['payment_status'] as String?,
      paymentMethod: json['payment_method'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'customer_photo': customerPhoto,
      'service': service,
      'service_id': serviceId,
      'salon_id': salonId,
      'salon_name': salonName,
      'appointment_time': appointmentTime.toIso8601String(),
      'duration': duration,
      'status': status,
      'total_price': totalPrice,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Booking copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? customerPhoto,
    String? service,
    String? serviceId,
    String? salonId,
    String? salonName,
    DateTime? appointmentTime,
    int? duration,
    String? status,
    double? totalPrice,
    String? paymentStatus,
    String? paymentMethod,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhoto: customerPhoto ?? this.customerPhoto,
      service: service ?? this.service,
      serviceId: serviceId ?? this.serviceId,
      salonId: salonId ?? this.salonId,
      salonName: salonName ?? this.salonName,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  
  bool get isToday {
    final now = DateTime.now();
    return appointmentTime.year == now.year &&
           appointmentTime.month == now.month &&
           appointmentTime.day == now.day;
  }
  
  bool get isUpcoming => appointmentTime.isAfter(DateTime.now());
  bool get isPast => appointmentTime.isBefore(DateTime.now());
  
  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}