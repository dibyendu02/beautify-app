import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../models/salon.dart';
import '../widgets/custom_button.dart';
import '../core/navigation/navigation_helpers.dart';
import 'service_booking_screen.dart';

class SalonDetailScreen extends StatefulWidget {
  final String salonId;
  final SalonDetail? salon;

  const SalonDetailScreen({
    super.key,
    required this.salonId,
    this.salon,
  });

  @override
  State<SalonDetailScreen> createState() => _SalonDetailScreenState();
}

class _SalonDetailScreenState extends State<SalonDetailScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  bool _isFavorite = false;
  SalonDetail? _salon;
  bool _isLoading = false;
  final List<Service> _selectedServices = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _salon = widget.salon ?? _createSampleSalon();
    if (widget.salon == null) {
      _loadSalonData();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSalonData() async {
    setState(() => _isLoading = true);
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  SalonDetail _createSampleSalon() {
    return SalonDetail(
      id: widget.salonId,
      name: 'Luxe Beauty Salon & Spa',
      rating: 4.8,
      reviewCount: 243,
      description: 'Experience luxury and relaxation at our premier beauty salon and spa. Our expert team provides personalized beauty services using premium products to enhance your natural beauty.',
      address: '123 Beauty Boulevard, Fashion District, NY 10001',
      phone: '+1 (555) 123-4567',
      website: 'https://luxebeauty.com',
      images: [
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800',
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800',
        'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=800',
        'https://images.unsplash.com/photo-1559599101-f09722fb4948?w=800',
      ],
      services: [
        const Service(
          id: '1',
          name: 'Hair Cut & Style',
          description: 'Professional haircut with personalized styling',
          price: 85.0,
          duration: 60,
          category: 'Hair',
          isAvailable: true,
          images: [],
        ),
        const Service(
          id: '2',
          name: 'Hair Color',
          description: 'Full hair coloring service with premium products',
          price: 150.0,
          priceFrom: 120.0,
          duration: 120,
          category: 'Hair',
          isAvailable: true,
          images: [],
        ),
        const Service(
          id: '3',
          name: 'Manicure',
          description: 'Classic manicure with nail art options',
          price: 45.0,
          duration: 45,
          category: 'Nails',
          isAvailable: true,
          images: [],
        ),
        const Service(
          id: '4',
          name: 'Facial Treatment',
          description: 'Rejuvenating facial with organic products',
          price: 120.0,
          duration: 75,
          category: 'Skincare',
          isAvailable: true,
          images: [],
        ),
      ],
      staff: [
        const StaffMember(
          id: '1',
          name: 'Sarah Johnson',
          title: 'Senior Hair Stylist',
          specialties: ['Hair Styling', 'Color Specialist'],
          rating: 4.9,
          reviewCount: 89,
          yearsExperience: 8,
          isAvailable: true,
          description: 'Master stylist specializing in modern cuts and color',
        ),
        const StaffMember(
          id: '2',
          name: 'Emma Rodriguez',
          title: 'Licensed Esthetician',
          specialties: ['Skincare', 'Facial Treatments'],
          rating: 4.8,
          reviewCount: 65,
          yearsExperience: 6,
          isAvailable: true,
          description: 'Licensed esthetician with expertise in organic treatments',
        ),
      ],
      reviews: [
        Review(
          id: '1',
          customerName: 'Jessica Kim',
          rating: 5.0,
          comment: 'Amazing experience! Sarah gave me the perfect haircut and the salon atmosphere is so relaxing.',
          date: DateTime.now().subtract(const Duration(days: 2)),
          images: [],
          serviceName: 'Hair Cut & Style',
        ),
        Review(
          id: '2',
          customerName: 'Michael Chen',
          rating: 4.5,
          comment: 'Great service and professional staff. Will definitely come back!',
          date: DateTime.now().subtract(const Duration(days: 7)),
          images: [],
        ),
      ],
      hours: const BusinessHours(hours: {
        'monday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 9, minute: 0), closeTime: TimeOfDay(hour: 19, minute: 0)),
        'tuesday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 9, minute: 0), closeTime: TimeOfDay(hour: 19, minute: 0)),
        'wednesday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 9, minute: 0), closeTime: TimeOfDay(hour: 19, minute: 0)),
        'thursday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 9, minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
        'friday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 9, minute: 0), closeTime: TimeOfDay(hour: 20, minute: 0)),
        'saturday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 8, minute: 0), closeTime: TimeOfDay(hour: 18, minute: 0)),
        'sunday': DayHours(isOpen: true, openTime: TimeOfDay(hour: 10, minute: 0), closeTime: TimeOfDay(hour: 17, minute: 0)),
      }),
      priceRange: const PriceRange(min: 45, max: 200, currency: '\$'),
      specialties: ['Hair Styling', 'Color Services', 'Skincare', 'Nail Art'],
      isOpen: true,
      distance: 2.3,
      category: 'Full Service Salon',
      awards: ['Best Salon 2023', 'Top Rated'],
      yearsInBusiness: 12,
      latitude: 40.7128,
      longitude: -74.0060,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_salon == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              _buildSliverAppBar(innerBoxIsScrolled),
              SliverToBoxAdapter(child: _buildSalonInfo()),
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyTabBarDelegate(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: _buildTabBar(),
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildAboutTab(),
                _buildServicesTab(),
                _buildStaffTab(),
                _buildReviewsTab(),
              ],
            ),
          ),
          _buildFloatingBookButton(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar([bool isCollapsed = false]) {
    // Always show navy background when tabs are visible (sticky) or when collapsed
    final bool showNavyBackground = isCollapsed;
    
    return SliverAppBar(
      expandedHeight: 300,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      elevation: showNavyBackground ? 1 : 0,
      title: Text(
        _salon!.name,
        style: const TextStyle(color: Colors.white),
      ),
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back,
          color: Colors.white,
        ),
        onPressed: () => context.safeGoBack(),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isFavorite ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite ? Colors.red : Colors.white,
          ),
          onPressed: () => setState(() => _isFavorite = !_isFavorite),
        ),
        IconButton(
          icon: const Icon(
            Icons.share,
            color: Colors.white,
          ),
          onPressed: _shareSalon,
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              _salon!.images.isNotEmpty ? _salon!.images[0] : 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.lightGrey,
                child: const Icon(Icons.image, size: 64, color: AppColors.grey),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black26,
                    Colors.black54,
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _salon!.isOpen ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (_salon!.isOpen ? Colors.green : Colors.red).withValues(alpha: 0.6),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _salon!.isOpen ? 'OPEN' : 'CLOSED',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalonInfo() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_salon!.name, style: AppTextStyles.h4),
                    const SizedBox(height: 4),
                    Text(_salon!.category, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text('${_salon!.rating}', style: AppTextStyles.h6),
                      const SizedBox(width: 4),
                      Text('(${_salon!.reviewCount})', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(_salon!.priceRange.displayRange, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_salon!.address, style: AppTextStyles.bodyMedium),
              ),
              TextButton(
                onPressed: _openMaps,
                child: Text('Directions', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.grey, size: 20),
              const SizedBox(width: 8),
              Text('${_salon!.distance.toStringAsFixed(1)} km away', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              const Spacer(),
              if (_salon!.phone.isNotEmpty) ...[
                IconButton(
                  onPressed: _callSalon,
                  icon: const Icon(Icons.phone, color: AppColors.primary),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withAlpha(25),
                    shape: const CircleBorder(),
                  ),
                ),
              ],
              if (_salon!.website != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _openWebsite,
                  icon: const Icon(Icons.language, color: AppColors.primary),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withAlpha(25),
                    shape: const CircleBorder(),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.white,
      child: TabBar(
        controller: _tabController,
        isScrollable: false,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelStyle: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTextStyles.labelMedium,
        tabs: const [
          Tab(text: 'About'),
          Tab(text: 'Services'),
          Tab(text: 'Staff'),
          Tab(text: 'Reviews'),
        ],
      ),
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('About Us'),
          const SizedBox(height: 12),
          Text(_salon!.description, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Specialties'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _salon!.specialties.map((specialty) => Chip(
              label: Text(specialty),
              backgroundColor: AppColors.primary.withAlpha(25),
              labelStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
            )).toList(),
          ),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Business Hours'),
          const SizedBox(height: 12),
          _buildBusinessHours(),
          const SizedBox(height: 24),
          
          if (_salon!.awards.isNotEmpty) ...[
            _buildSectionHeader('Awards & Recognition'),
            const SizedBox(height: 12),
            Column(
              children: _salon!.awards.map((award) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warning.withAlpha(51)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: AppColors.warning, size: 20),
                    const SizedBox(width: 12),
                    Text(award, style: AppTextStyles.bodyMedium),
                  ],
                ),
              )).toList(),
            ),
            const SizedBox(height: 24),
          ],
          
          _buildSectionHeader('Gallery'),
          const SizedBox(height: 12),
          _buildGallery(),
        ],
      ),
    );
  }

  Widget _buildServicesTab() {
    final serviceCategories = _salon!.services.fold<Map<String, List<Service>>>(
      {},
      (map, service) {
        if (!map.containsKey(service.category)) {
          map[service.category] = [];
        }
        map[service.category]!.add(service);
        return map;
      },
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: serviceCategories.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(entry.key),
              const SizedBox(height: 12),
              ...entry.value.map((service) => _buildServiceCard(service)),
              const SizedBox(height: 24),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStaffTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Our Team'),
          const SizedBox(height: 16),
          ..._salon!.staff.map((staff) => _buildStaffCard(staff)),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRatingOverview(),
          const SizedBox(height: 24),
          _buildSectionHeader('Recent Reviews'),
          const SizedBox(height: 16),
          ..._salon!.reviews.map((review) => _buildReviewCard(review)),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {
                // Navigate to all reviews
              },
              child: Text('See All Reviews', style: AppTextStyles.buttonMedium.copyWith(color: AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: AppTextStyles.h6);
  }

  Widget _buildBusinessHours() {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final dayKeys = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    
    return Column(
      children: List.generate(days.length, (index) {
        final dayHours = _salon!.hours.hours[dayKeys[index]];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(days[index], style: AppTextStyles.bodyMedium),
              Text(
                dayHours?.isOpen == true
                    ? '${dayHours!.openTime.format(context)} - ${dayHours.closeTime.format(context)}'
                    : 'Closed',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: dayHours?.isOpen == true ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildGallery() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _salon!.images.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _showImageGallery(index),
            child: Container(
              width: 120,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: NetworkImage(_salon!.images[index]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceCard(Service service) {
    final isSelected = _selectedServices.contains(service);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.name, style: AppTextStyles.h6),
                      const SizedBox(height: 4),
                      Text(service.description, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      service.priceFrom != null ? 'from \$${service.price.toInt()}' : '\$${service.price.toInt()}',
                      style: AppTextStyles.h6.copyWith(color: AppColors.primary),
                    ),
                    Text(
                      '${service.duration} min',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  if (isSelected) {
                    _toggleServiceSelection(service);
                  } else {
                    // Navigate directly to booking with this service
                    _navigateToBooking(service);
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: isSelected ? Colors.white : AppColors.primary,
                  backgroundColor: isSelected ? AppColors.primary : Colors.transparent,
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: Text(isSelected ? 'Remove from Booking' : 'Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffCard(StaffMember staff) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: staff.imageUrl != null ? NetworkImage(staff.imageUrl!) : null,
            backgroundColor: AppColors.lightGrey,
            child: staff.imageUrl == null ? const Icon(Icons.person, size: 30, color: AppColors.grey) : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(staff.name, style: AppTextStyles.h6),
                const SizedBox(height: 4),
                Text('${staff.yearsExperience} years experience', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: staff.specialties.take(2).map((specialty) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      specialty,
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text('${staff.rating}', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 80,
                child: OutlinedButton(
                  onPressed: () => _bookWithStaff(staff),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text('Book', style: AppTextStyles.labelSmall),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: review.customerImage != null ? NetworkImage(review.customerImage!) : null,
                backgroundColor: AppColors.lightGrey,
                child: review.customerImage == null 
                    ? Text(review.customerName[0].toUpperCase(), style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.customerName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (index) => Icon(
                            index < review.rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 16,
                          )),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${review.date.day}/${review.date.month}/${review.date.year}',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.serviceName != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                review.serviceName!,
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(review.comment, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildRatingOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text('${_salon!.rating}', style: AppTextStyles.h2.copyWith(color: AppColors.primary)),
              Row(
                children: List.generate(5, (index) => Icon(
                  index < _salon!.rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 20,
                )),
              ),
              Text(
                '${_salon!.reviewCount} reviews',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final star = 5 - index;
                final percentage = (star / 5.0); // Sample data
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text('$star', style: AppTextStyles.bodySmall),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: percentage,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBookButton() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlpha(51),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: CustomButton(
          text: _selectedServices.isEmpty ? 'Book Now' : 'Book ${_selectedServices.length} Service${_selectedServices.length > 1 ? 's' : ''}',
          onPressed: _showBookingBottomSheet,
          isLoading: _isLoading,
        ),
      ),
    );
  }

  void _toggleServiceSelection(Service service) {
    setState(() {
      if (_selectedServices.contains(service)) {
        _selectedServices.remove(service);
      } else {
        _selectedServices.add(service);
      }
    });
  }

  void _showBookingBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.grey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text('Book Your Appointment', style: AppTextStyles.h5),
                    const SizedBox(height: 20),
                    if (_selectedServices.isNotEmpty) ...[
                      Text('Selected Services', style: AppTextStyles.h6),
                      const SizedBox(height: 12),
                      ..._selectedServices.map((service) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(service.name, style: AppTextStyles.bodyMedium),
                            Text('\$${service.price.toInt()}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )),
                      const SizedBox(height: 20),
                    ],
                    CustomButton(
                      text: 'Select Date & Time',
                      onPressed: () {
                        Navigator.pop(context);
                        _navigateToBooking();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _bookWithStaff(StaffMember staff) {
    if (_salon != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ServiceBookingScreen(
            salon: _salon!,
          ),
        ),
      );
    }
  }
  
  void _navigateToBooking([Service? preSelectedService]) {
    if (_salon != null) {
      // If pre-selected service is provided, use it; otherwise use first selected service
      final serviceToPreselect = preSelectedService ?? 
          (_selectedServices.isNotEmpty ? _selectedServices.first : null);
      
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ServiceBookingScreen(
            salon: _salon!,
            preSelectedService: serviceToPreselect,
          ),
        ),
      );
    }
  }

  void _showImageGallery(int initialIndex) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: _salon!.images.length,
              controller: PageController(initialPage: initialIndex),
              itemBuilder: (context, index) => Center(
                child: Image.network(
                  _salon!.images[index],
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _callSalon() async {
    final Uri url = Uri(scheme: 'tel', path: _salon!.phone);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _openWebsite() async {
    if (_salon!.website != null) {
      final Uri url = Uri.parse(_salon!.website!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    }
  }

  void _openMaps() async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(_salon!.address)}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _shareSalon() {
    // Implement sharing functionality
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyTabBarDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(
      height: 48.0,
      child: child,
    );
  }

  @override
  double get maxExtent => 48.0;

  @override
  double get minExtent => 48.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}

