import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/booking.dart';
import '../../widgets/merchant/booking_card.dart';

class MerchantBookingsScreen extends ConsumerStatefulWidget {
  const MerchantBookingsScreen({super.key});

  @override
  ConsumerState<MerchantBookingsScreen> createState() => _MerchantBookingsScreenState();
}

class _MerchantBookingsScreenState extends ConsumerState<MerchantBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8B5FBF), Color(0xFF051850)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bookings',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  // Show calendar view
                                },
                                icon: const Icon(
                                  Icons.calendar_view_month,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  // Filter bookings
                                },
                                icon: const Icon(
                                  Icons.filter_list,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Stats Row
                    const Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Today',
                            count: '8',
                            subtitle: 'bookings',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Pending',
                            count: '3',
                            subtitle: 'requests',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Revenue',
                            count: '\$850',
                            subtitle: 'today',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: const Color(0xFF8B5FBF),
                  unselectedLabelColor: Colors.white,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Today'),
                    Tab(text: 'Pending'),
                    Tab(text: 'Completed'),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: TabBarView(
                    controller: _tabController,
                    children: const [
                      _BookingsList(filter: 'all'),
                      _BookingsList(filter: 'today'),
                      _BookingsList(filter: 'pending'),
                      _BookingsList(filter: 'completed'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String count;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.count,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final String filter;

  const _BookingsList({required this.filter});

  @override
  Widget build(BuildContext context) {
    // Mock bookings data
    final allBookings = _getMockBookings();
    
    List<Booking> filteredBookings;
    switch (filter) {
      case 'today':
        filteredBookings = allBookings.where((b) => b.isToday).toList();
        break;
      case 'pending':
        filteredBookings = allBookings.where((b) => b.isPending).toList();
        break;
      case 'completed':
        filteredBookings = allBookings.where((b) => b.isCompleted).toList();
        break;
      default:
        filteredBookings = allBookings;
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: filteredBookings.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BookingCard(
            booking: filteredBookings[index],
            onAccept: () => _handleBookingAction(filteredBookings[index], 'accept'),
            onDecline: () => _handleBookingAction(filteredBookings[index], 'decline'),
            onComplete: () => _handleBookingAction(filteredBookings[index], 'complete'),
          ),
        );
      },
    );
  }

  List<Booking> _getMockBookings() {
    final now = DateTime.now();
    return [
      Booking(
        id: '1',
        customerName: 'Sarah Johnson',
        customerPhone: '+1234567890',
        customerEmail: 'sarah@email.com',
        service: 'Hair Cut & Styling',
        appointmentTime: now.add(const Duration(hours: 2)),
        status: 'pending',
        totalPrice: 85.0,
        duration: 90,
      ),
      Booking(
        id: '2',
        customerName: 'Emma Davis',
        customerPhone: '+1234567891',
        customerEmail: 'emma@email.com',
        service: 'Facial Treatment',
        appointmentTime: now.add(const Duration(hours: 4)),
        status: 'confirmed',
        totalPrice: 120.0,
        duration: 60,
      ),
      Booking(
        id: '3',
        customerName: 'Michael Brown',
        customerPhone: '+1234567892',
        customerEmail: 'michael@email.com',
        service: 'Massage Therapy',
        appointmentTime: now.add(const Duration(days: 1)),
        status: 'confirmed',
        totalPrice: 95.0,
        duration: 60,
      ),
      Booking(
        id: '4',
        customerName: 'Lisa Wilson',
        customerPhone: '+1234567893',
        customerEmail: 'lisa@email.com',
        service: 'Manicure & Pedicure',
        appointmentTime: now.subtract(const Duration(hours: 2)),
        status: 'completed',
        totalPrice: 65.0,
        duration: 75,
      ),
      Booking(
        id: '5',
        customerName: 'James Miller',
        customerPhone: '+1234567894',
        customerEmail: 'james@email.com',
        service: 'Hair Cut',
        appointmentTime: now.add(const Duration(hours: 6)),
        status: 'pending',
        totalPrice: 45.0,
        duration: 45,
      ),
    ];
  }

  void _handleBookingAction(Booking booking, String action) {
    // Handle booking actions (accept, decline, complete)
    print('Action: $action on booking ${booking.id}');
  }
}