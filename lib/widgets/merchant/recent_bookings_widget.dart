import 'package:flutter/material.dart';
import '../../models/booking.dart';

class RecentBookingsWidget extends StatelessWidget {
  const RecentBookingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock recent bookings data
    final List<Booking> recentBookings = [
      Booking(
        id: '1',
        customerName: 'Sarah Johnson',
        service: 'Hair Cut & Styling',
        appointmentTime: DateTime.now().add(const Duration(hours: 2)),
        status: 'confirmed',
        totalPrice: 85.0,
        customerPhoto: null,
      ),
      Booking(
        id: '2',
        customerName: 'Emma Davis',
        service: 'Facial Treatment',
        appointmentTime: DateTime.now().add(const Duration(hours: 4)),
        status: 'pending',
        totalPrice: 120.0,
        customerPhoto: null,
      ),
      Booking(
        id: '3',
        customerName: 'Michael Brown',
        service: 'Massage Therapy',
        appointmentTime: DateTime.now().add(const Duration(days: 1)),
        status: 'confirmed',
        totalPrice: 95.0,
        customerPhoto: null,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentBookings.length,
        separatorBuilder: (context, index) => Divider(
          color: Colors.grey[200],
          height: 1,
        ),
        itemBuilder: (context, index) {
          final booking = recentBookings[index];
          return _BookingListItem(booking: booking);
        },
      ),
    );
  }
}

class _BookingListItem extends StatelessWidget {
  final Booking booking;

  const _BookingListItem({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Customer Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFF8B5FBF).withValues(alpha: 0.1),
            child: booking.customerPhoto != null
                ? ClipOval(
                    child: Image.network(
                      booking.customerPhoto!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  )
                : Text(
                    booking.customerName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF8B5FBF),
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          
          // Booking Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.customerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.service,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDateTime(booking.appointmentTime),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Status and Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(booking.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  booking.status.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(booking.status),
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${booking.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF8B5FBF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);
    
    if (difference.inDays == 0) {
      return 'Today at ${_formatTime(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'Tomorrow at ${_formatTime(dateTime)}';
    } else {
      return '${dateTime.day}/${dateTime.month} at ${_formatTime(dateTime)}';
    }
  }
  
  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour == 0 ? 12 : dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
  
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}