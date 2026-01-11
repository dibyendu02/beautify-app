import 'package:flutter/material.dart';
import '../screens/salon_detail_screen.dart';

/// Demo screen to showcase the Salon Detail Screen
/// This demonstrates all the features implemented in the salon detail screen
class SalonDetailDemo extends StatelessWidget {
  const SalonDetailDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salon Detail Demo'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Salon Detail Screen Features',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            _buildFeatureCard(
              'Hero Image & Floating Header',
              'Large salon photo with gradient overlay, transparent header with back button and favorite/share actions',
              Icons.image,
            ),
            
            _buildFeatureCard(
              'Comprehensive Information',
              'Salon details, rating, address, contact info, business hours, and price range',
              Icons.info,
            ),
            
            _buildFeatureCard(
              'Tabbed Content',
              'Four main sections: About, Services, Staff, and Reviews with smooth tab navigation',
              Icons.tab,
            ),
            
            _buildFeatureCard(
              'Service Booking',
              'Multi-service selection, floating book button, and booking bottom sheet',
              Icons.book_online,
            ),
            
            _buildFeatureCard(
              'Staff Profiles',
              'Individual staff member cards with specialties, ratings, and book options',
              Icons.people,
            ),
            
            _buildFeatureCard(
              'Reviews & Ratings',
              'Customer reviews with rating breakdown and visual rating distribution',
              Icons.star,
            ),
            
            _buildFeatureCard(
              'Interactive Features',
              'Call, directions, website links, photo gallery, and social sharing',
              Icons.touch_app,
            ),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SalonDetailScreen(
                        salonId: 'demo_salon_1',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5FBF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Open Salon Detail Screen',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              'Navigation Flow:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '1. Home Screen → Tap any salon card\n'
              '2. Search Results → Tap any salon result\n'
              '3. Direct navigation with salon ID\n\n'
              'The salon detail screen includes sample data and demonstrates all the implemented features.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5FBF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF8B5FBF),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}