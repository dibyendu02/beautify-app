import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Customer Booking Flow Integration Tests', () {
    // Helper methods
    Future<void> _performLogin(WidgetTester tester) async {
      // Navigate to login if not already logged in
      if (find.byKey(const Key('login_screen')).evaluate().isNotEmpty) {
        await tester.enterText(find.byKey(const Key('email_field')), 'customer@example.com');
        await tester.enterText(find.byKey(const Key('password_field')), 'password123');
        await tester.tap(find.byKey(const Key('login_button')));
        await tester.pumpAndSettle();
      }
    }

    Future<void> _searchForServices(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('search_input')));
      await tester.enterText(find.byKey(const Key('search_input')), 'hair salon');
      await tester.tap(find.byKey(const Key('search_button')));
      await tester.pumpAndSettle();
    }

    Future<void> _selectService(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('service_item')).first);
      await tester.pumpAndSettle();
    }

    Future<void> _chooseDateAndTime(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('book_now_button')));
      await tester.pumpAndSettle();
      
      // Select tomorrow
      await tester.tap(find.byKey(const Key('calendar_day_tomorrow')));
      await tester.pumpAndSettle();
      
      // Select first available time slot
      await tester.tap(find.byKey(const Key('available_time_slot')).first);
      await tester.pumpAndSettle();
      
      await tester.tap(find.byKey(const Key('continue_button')));
      await tester.pumpAndSettle();
    }

    Future<void> _enterCustomerDetails(WidgetTester tester) async {
      await tester.enterText(find.byKey(const Key('customer_notes')), 'Looking forward to the appointment!');
      await tester.tap(find.byKey(const Key('continue_to_payment')));
      await tester.pumpAndSettle();
    }

    Future<void> _proceedToPayment(WidgetTester tester) async {
      // Payment details are entered in the payment test
      await tester.tap(find.byKey(const Key('proceed_to_payment')));
      await tester.pumpAndSettle();
    }

    Future<void> _confirmBooking(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('confirm_booking_button')));
      await tester.pumpAndSettle();
    }

    Future<void> _verifyBookingSuccess(WidgetTester tester) async {
      expect(find.byKey(const Key('booking_success_screen')), findsOneWidget);
      expect(find.byKey(const Key('booking_confirmation_id')), findsOneWidget);
    }

    Future<void> _navigateToServiceDetail(WidgetTester tester) async {
      await _searchForServices(tester);
      await _selectService(tester);
    }

    Future<void> _navigateToBooking(WidgetTester tester) async {
      await _navigateToServiceDetail(tester);
      await tester.tap(find.byKey(const Key('book_now_button')));
      await tester.pumpAndSettle();
    }

    Future<void> _completeBookingToPayment(WidgetTester tester) async {
      await _navigateToBooking(tester);
      await _chooseDateAndTime(tester);
      await _enterCustomerDetails(tester);
    }

    Future<void> _navigateToBookingDetail(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('bookings_tab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('booking_item')).first);
      await tester.pumpAndSettle();
    }

    testWidgets('Complete customer booking journey', (tester) async {
      // This would normally load your actual app
      // For this example, we'll create a mock app structure
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      // Step 1: Login/Register
      await _performLogin(tester);

      // Step 2: Search for services
      await _searchForServices(tester);

      // Step 3: Select a service
      await _selectService(tester);

      // Step 4: Choose date and time
      await _chooseDateAndTime(tester);

      // Step 5: Enter customer details
      await _enterCustomerDetails(tester);

      // Step 6: Proceed to payment
      await _proceedToPayment(tester);

      // Step 7: Confirm booking
      await _confirmBooking(tester);

      // Step 8: Verify booking success
      await _verifyBookingSuccess(tester);
    });

    testWidgets('Search and filter services', (tester) async {
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      await _performLogin(tester);

      // Test location-based search
      await tester.tap(find.byKey(const Key('search_input')));
      await tester.enterText(find.byKey(const Key('search_input')), 'Berlin');
      await tester.tap(find.byKey(const Key('search_button')));
      await tester.pumpAndSettle();

      // Verify search results
      expect(find.byKey(const Key('service_list')), findsOneWidget);
      expect(find.byKey(const Key('service_item')), findsWidgets);

      // Test category filter
      await tester.tap(find.byKey(const Key('filter_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('category_hair')));
      await tester.tap(find.byKey(const Key('apply_filters')));
      await tester.pumpAndSettle();

      // Verify filtered results
      expect(find.textContaining('Hair'), findsWidgets);

      // Test price range filter
      await tester.tap(find.byKey(const Key('filter_button')));
      await tester.pumpAndSettle();
      
      // Adjust price range slider
      final priceSlider = find.byKey(const Key('price_range_slider'));
      await tester.drag(priceSlider, const Offset(100, 0));
      await tester.tap(find.byKey(const Key('apply_filters')));
      await tester.pumpAndSettle();

      // Test sort options
      await tester.tap(find.byKey(const Key('sort_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sort_by_rating')));
      await tester.pumpAndSettle();

      // Verify sorting is applied
      expect(find.byKey(const Key('sort_indicator')), findsOneWidget);
    });

    testWidgets('Service details and merchant info', (tester) async {
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      await _performLogin(tester);
      await _navigateToServiceDetail(tester);

      // Verify service details are displayed
      expect(find.byKey(const Key('service_name')), findsOneWidget);
      expect(find.byKey(const Key('service_price')), findsOneWidget);
      expect(find.byKey(const Key('service_duration')), findsOneWidget);
      expect(find.byKey(const Key('service_description')), findsOneWidget);

      // Check merchant information
      expect(find.byKey(const Key('merchant_name')), findsOneWidget);
      expect(find.byKey(const Key('merchant_rating')), findsOneWidget);
      expect(find.byKey(const Key('merchant_location')), findsOneWidget);

      // Test image gallery
      await tester.tap(find.byKey(const Key('service_image')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('image_gallery')), findsOneWidget);
      
      // Close gallery
      await tester.tap(find.byKey(const Key('close_gallery')));
      await tester.pumpAndSettle();

      // Test reviews section
      await tester.scrollUntilVisible(
        find.byKey(const Key('reviews_section')),
        500.0,
      );
      expect(find.byKey(const Key('review_item')), findsWidgets);

      // Test merchant profile
      await tester.tap(find.byKey(const Key('view_merchant_profile')));
      await tester.pumpAndSettle();
      
      expect(find.byKey(const Key('merchant_profile')), findsOneWidget);
      expect(find.byKey(const Key('merchant_services')), findsOneWidget);
      expect(find.byKey(const Key('merchant_about')), findsOneWidget);
    });

    testWidgets('Booking calendar and time slots', (tester) async {
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      await _performLogin(tester);
      await _navigateToBooking(tester);

      // Test calendar navigation
      expect(find.byKey(const Key('booking_calendar')), findsOneWidget);
      
      // Navigate to next month
      await tester.tap(find.byKey(const Key('calendar_next_month')));
      await tester.pumpAndSettle();

      // Select a future date
      await tester.tap(find.byKey(const Key('calendar_day_15')));
      await tester.pumpAndSettle();

      // Verify time slots are loaded
      expect(find.byKey(const Key('time_slots_container')), findsOneWidget);
      expect(find.byKey(const Key('time_slot')), findsWidgets);

      // Test time slot availability
      final availableSlots = find.byKey(const Key('available_time_slot'));
      final bookedSlots = find.byKey(const Key('booked_time_slot'));
      
      expect(availableSlots, findsWidgets);
      
      // Select an available time slot
      await tester.tap(availableSlots.first);
      await tester.pumpAndSettle();

      // Verify selection is highlighted
      expect(find.byKey(const Key('selected_time_slot')), findsOneWidget);

      // Test time slot details
      expect(find.byKey(const Key('selected_date_display')), findsOneWidget);
      expect(find.byKey(const Key('selected_time_display')), findsOneWidget);
      expect(find.byKey(const Key('booking_duration')), findsOneWidget);
    });

    testWidgets('Payment flow and confirmation', (tester) async {
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      await _performLogin(tester);
      await _completeBookingToPayment(tester);

      // Verify payment screen
      expect(find.byKey(const Key('payment_screen')), findsOneWidget);
      expect(find.byKey(const Key('booking_summary')), findsOneWidget);
      expect(find.byKey(const Key('total_amount')), findsOneWidget);

      // Test payment methods
      await tester.tap(find.byKey(const Key('credit_card_option')));
      await tester.pumpAndSettle();

      // Enter card details
      await tester.enterText(find.byKey(const Key('card_number')), '4242424242424242');
      await tester.enterText(find.byKey(const Key('card_expiry')), '12/25');
      await tester.enterText(find.byKey(const Key('card_cvc')), '123');
      await tester.enterText(find.byKey(const Key('card_name')), 'John Doe');

      // Test promo code
      await tester.tap(find.byKey(const Key('promo_code_field')));
      await tester.enterText(find.byKey(const Key('promo_code_field')), 'WELCOME10');
      await tester.tap(find.byKey(const Key('apply_promo_code')));
      await tester.pumpAndSettle();

      // Verify discount is applied
      expect(find.byKey(const Key('discount_applied')), findsOneWidget);

      // Process payment
      await tester.tap(find.byKey(const Key('pay_now_button')));
      await tester.pumpAndSettle();

      // Wait for payment processing
      expect(find.byKey(const Key('payment_processing')), findsOneWidget);
      
      // Wait for success or failure
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify booking confirmation
      expect(find.byKey(const Key('booking_success')), findsOneWidget);
      expect(find.byKey(const Key('booking_id')), findsOneWidget);
      expect(find.byKey(const Key('confirmation_details')), findsOneWidget);
    });

    testWidgets('Booking management and cancellation', (tester) async {
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      await _performLogin(tester);
      
      // Navigate to bookings
      await tester.tap(find.byKey(const Key('bookings_tab')));
      await tester.pumpAndSettle();

      // Verify bookings list
      expect(find.byKey(const Key('bookings_list')), findsOneWidget);
      expect(find.byKey(const Key('booking_item')), findsWidgets);

      // Test booking filters
      await tester.tap(find.byKey(const Key('filter_upcoming')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Upcoming'), findsWidgets);

      await tester.tap(find.byKey(const Key('filter_completed')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Completed'), findsWidgets);

      // View booking details
      await tester.tap(find.byKey(const Key('booking_item')).first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('booking_detail_screen')), findsOneWidget);
      expect(find.byKey(const Key('service_details')), findsOneWidget);
      expect(find.byKey(const Key('merchant_details')), findsOneWidget);
      expect(find.byKey(const Key('booking_status')), findsOneWidget);

      // Test rescheduling
      await tester.tap(find.byKey(const Key('reschedule_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('reschedule_calendar')), findsOneWidget);
      
      // Select new date and time
      await tester.tap(find.byKey(const Key('calendar_day_20')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('time_slot')).first);
      await tester.pumpAndSettle();
      
      await tester.tap(find.byKey(const Key('confirm_reschedule')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('reschedule_success')), findsOneWidget);

      // Test cancellation
      await tester.tap(find.byKey(const Key('cancel_booking_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cancellation_dialog')), findsOneWidget);
      
      await tester.enterText(find.byKey(const Key('cancellation_reason')), 'Schedule conflict');
      await tester.tap(find.byKey(const Key('confirm_cancellation')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cancellation_success')), findsOneWidget);
    });

    testWidgets('Real-time chat with merchant', (tester) async {
      await tester.pumpWidget(const BeautifyApp());
      await tester.pumpAndSettle();

      await _performLogin(tester);
      await _navigateToBookingDetail(tester);

      // Open chat
      await tester.tap(find.byKey(const Key('chat_with_merchant')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('chat_screen')), findsOneWidget);
      expect(find.byKey(const Key('chat_messages')), findsOneWidget);

      // Send a message
      await tester.enterText(find.byKey(const Key('message_input')), 'Hello, I have a question about my appointment.');
      await tester.tap(find.byKey(const Key('send_button')));
      await tester.pumpAndSettle();

      // Verify message is sent
      expect(find.textContaining('Hello, I have a question'), findsOneWidget);
      expect(find.byKey(const Key('sent_message')), findsOneWidget);

      // Test image sharing
      await tester.tap(find.byKey(const Key('attach_image_button')));
      await tester.pumpAndSettle();
      
      // Select from gallery option
      await tester.tap(find.byKey(const Key('select_from_gallery')));
      await tester.pumpAndSettle();

      // Verify image is attached (mocked)
      expect(find.byKey(const Key('attached_image')), findsOneWidget);

      // Test typing indicator
      await tester.enterText(find.byKey(const Key('message_input')), 'Another message');
      // Don't send yet to test typing indicator
      expect(find.byKey(const Key('typing_indicator')), findsOneWidget);

      // Send the message
      await tester.tap(find.byKey(const Key('send_button')));
      await tester.pumpAndSettle();

      // Test message status
      expect(find.byKey(const Key('message_delivered')), findsOneWidget);
    });
  });
}

// Mock App Widget
class BeautifyApp extends StatelessWidget {
  const BeautifyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beautify',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MockHomeScreen(),
    );
  }
}

class MockHomeScreen extends StatelessWidget {
  const MockHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beautify')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              key: const Key('search_input'),
              decoration: const InputDecoration(
                hintText: 'Search for services...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              key: const Key('search_button'),
              onPressed: () {},
              child: const Text('Search'),
            ),
            const SizedBox(height: 32),
            Container(
              key: const Key('service_list'),
              height: 200,
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) => ListTile(
                  key: Key('service_item_$index'),
                  title: Text('Service ${index + 1}'),
                  subtitle: Text('Description for service ${index + 1}'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MockServiceDetailScreen()),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class MockServiceDetailScreen extends StatelessWidget {
  const MockServiceDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Service Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Premium Hair Cut',
              style: Theme.of(context).textTheme.headlineSmall,
              key: const Key('service_name'),
            ),
            const SizedBox(height: 8),
            const Text('€45.00', key: Key('service_price')),
            const Text('60 minutes', key: Key('service_duration')),
            const SizedBox(height: 16),
            const Text(
              'Professional haircut with styling.',
              key: Key('service_description'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('book_now_button'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MockBookingScreen()),
                );
              },
              child: const Text('Book Now'),
            ),
          ],
        ),
      ),
    );
  }
}

class MockBookingScreen extends StatelessWidget {
  const MockBookingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Select Date & Time', key: Key('booking_title')),
            SizedBox(height: 16),
            // Mock calendar would go here
            Text('Calendar Widget', key: Key('booking_calendar')),
            SizedBox(height: 16),
            Text('Available Times', key: Key('time_slots_container')),
            // Mock time slots would go here
          ],
        ),
      ),
    );
  }
}