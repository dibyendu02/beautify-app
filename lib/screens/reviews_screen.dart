import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class Booking {
  final String id;
  final String serviceType;
  final String salonName;
  final DateTime date;
  final String status; // 'completed', 'pending', 'cancelled'
  final bool hasReview; // Has user already reviewed this booking?

  Booking({
    required this.id,
    required this.serviceType,
    required this.salonName,
    required this.date,
    required this.status,
    this.hasReview = false,
  });
}

class Review {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final DateTime date;
  final String serviceType;
  final String salonName;
  final List<String> images;
  final bool isVerified;
  final String bookingId; // Linked to completed booking
  final bool canEdit; // Only editable if user owns it and booking is completed

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.date,
    required this.serviceType,
    required this.salonName,
    required this.bookingId,
    this.images = const [],
    this.isVerified = false,
    this.canEdit = false,
  });
}

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  
  final List<Review> _myReviews = [
    Review(
      id: '1',
      userId: 'user1',
      userName: 'You',
      userAvatar: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
      rating: 5.0,
      comment: 'Amazing service! The hair styling was exactly what I wanted. The stylist was professional and listened to all my requests.',
      date: DateTime.now().subtract(const Duration(days: 5)),
      serviceType: 'Hair Styling',
      salonName: 'Elite Beauty Lounge',
      bookingId: 'booking_123',
      images: [
        'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=300',
        'https://images.unsplash.com/photo-1522337660859-02fbefca4702?w=300',
      ],
      isVerified: true,
      canEdit: true, // User can edit their own reviews
    ),
    Review(
      id: '2',
      userId: 'user1',
      userName: 'You',
      userAvatar: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
      rating: 4.0,
      comment: 'Good facial treatment, very relaxing. The ambiance was perfect.',
      date: DateTime.now().subtract(const Duration(days: 12)),
      serviceType: 'Facial Treatment',
      salonName: 'Beauty Haven Spa',
      bookingId: 'booking_456',
      isVerified: true,
      canEdit: true, // User can edit their own reviews
    ),
  ];

  // Sample completed bookings that can be reviewed
  final List<Booking> _completedBookings = [
    Booking(
      id: 'booking_789',
      serviceType: 'Massage Therapy',
      salonName: 'Relaxation Spa',
      date: DateTime.now().subtract(const Duration(days: 3)),
      status: 'completed',
      hasReview: false, // No review yet
    ),
    Booking(
      id: 'booking_101',
      serviceType: 'Nail Art',
      salonName: 'Creative Nails Studio',
      date: DateTime.now().subtract(const Duration(days: 7)),
      status: 'completed',
      hasReview: false, // No review yet
    ),
    Booking(
      id: 'booking_102',
      serviceType: 'Eyebrow Threading',
      salonName: 'Perfect Brows',
      date: DateTime.now().subtract(const Duration(days: 14)),
      status: 'completed',
      hasReview: false, // No review yet
    ),
  ];

  final List<Review> _allReviews = [
    Review(
      id: '3',
      userId: 'user2',
      userName: 'Sarah M.',
      userAvatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
      rating: 5.0,
      comment: 'Best manicure I\'ve ever had! The attention to detail was incredible.',
      date: DateTime.now().subtract(const Duration(hours: 6)),
      serviceType: 'Manicure',
      salonName: 'Glamour Studio',
      bookingId: 'booking_789',
      isVerified: true,
      canEdit: false, // Other users can't edit
    ),
    Review(
      id: '4',
      userId: 'user3',
      userName: 'Emily R.',
      userAvatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100',
      rating: 4.5,
      comment: 'The massage was so relaxing! Will definitely come back.',
      date: DateTime.now().subtract(const Duration(days: 1)),
      serviceType: 'Massage',
      salonName: 'Beauty Haven Spa',
      bookingId: 'booking_101',
      canEdit: false, // Other users can't edit
    ),
    Review(
      id: '5',
      userId: 'user4',
      userName: 'Jessica L.',
      userAvatar: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=100',
      rating: 5.0,
      comment: 'Perfect eyebrow threading! The technician was very skilled.',
      date: DateTime.now().subtract(const Duration(days: 2)),
      serviceType: 'Eyebrow Threading',
      salonName: 'Elite Beauty Lounge',
      bookingId: 'booking_202',
      images: [
        'https://images.unsplash.com/photo-1559599289-692fafb8104e?w=300',
      ],
      isVerified: true,
      canEdit: false, // Other users can't edit
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _writeReview() {
    // Get bookings that can be reviewed (completed but no review yet)
    final availableBookings = _completedBookings.where((booking) => !booking.hasReview).toList();
    
    if (availableBookings.isEmpty) {
      // No completed bookings available to review
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No completed bookings available for review'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    if (availableBookings.length == 1) {
      // Only one booking, directly open review sheet
      _openReviewSheetForBooking(availableBookings.first);
    } else {
      // Multiple bookings, show selection dialog
      _showBookingSelectionDialog(availableBookings);
    }
  }

  void _showBookingSelectionDialog(List<Booking> bookings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Booking to Review'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: bookings.map((booking) => ListTile(
            title: Text(booking.serviceType),
            subtitle: Text('${booking.salonName} • ${_formatDate(booking.date)}'),
            onTap: () {
              Navigator.pop(context);
              _openReviewSheetForBooking(booking);
            },
          )).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
  
  void _openReviewSheetForBooking(Booking booking) async {
    final newReview = await showModalBottomSheet<Review>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WriteReviewSheet(booking: booking),
    );
    
    if (newReview != null) {
      setState(() {
        // Add the new review to my reviews list
        _myReviews.add(newReview);
        
        // Mark the booking as reviewed
        final bookingIndex = _completedBookings.indexWhere((b) => b.id == booking.id);
        if (bookingIndex != -1) {
          _completedBookings[bookingIndex] = Booking(
            id: booking.id,
            serviceType: booking.serviceType,
            salonName: booking.salonName,
            date: booking.date,
            status: booking.status,
            hasReview: true, // Mark as reviewed
          );
        }
      });
    }
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else {
      return '$difference days ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          context.go('/customer-profile');
                        }
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      'Reviews',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _writeReview,
                      icon: const Icon(Icons.edit, color: Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Tab Bar (outside the white container)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white.withValues(alpha: 0.7),
                  indicator: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'My Reviews'),
                    Tab(text: 'All Reviews'),
                  ],
                ),
              ),
              
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildMyReviewsTab(),
                        _buildAllReviewsTab(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyReviewsTab() {
    if (_myReviews.isEmpty) {
      return _buildEmptyMyReviews();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      itemCount: _myReviews.length,
      itemBuilder: (context, index) {
        return _buildReviewCard(_myReviews[index], showActions: true);
      },
    );
  }

  Widget _buildAllReviewsTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      itemCount: _allReviews.length,
      itemBuilder: (context, index) {
        return _buildReviewCard(_allReviews[index]);
      },
    );
  }

  Widget _buildEmptyMyReviews() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'No Reviews Yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Share your experience by writing your first review',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _writeReview,
            icon: const Icon(Icons.edit),
            label: const Text('Write a Review'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6437B2),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Review review, {bool showActions = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(review.userAvatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          review.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        if (review.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            size: 16,
                            color: Colors.blue,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      _formatDate(review.date),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (showActions)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _editReview(review);
                        break;
                      case 'delete':
                        _deleteReview(review.id);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  child: const Icon(Icons.more_vert, size: 20),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Rating and Service Info
          Row(
            children: [
              _buildRatingStars(review.rating),
              const SizedBox(width: 8),
              Text(
                review.rating.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3142),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  '${review.serviceType} • ${review.salonName}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Comment
          Text(
            review.comment,
            style: const TextStyle(
              color: Color(0xFF2D3142),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          
          // Images
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: review.images.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(review.images[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.floor()
              ? Icons.star
              : index < rating
                  ? Icons.star_half
                  : Icons.star_border,
          color: Colors.amber,
          size: 16,
        );
      }),
    );
  }


  void _editReview(Review review) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EditReviewSheet(review: review, onSave: _updateReview),
    );
  }

  void _updateReview(Review updatedReview) {
    setState(() {
      final index = _myReviews.indexWhere((r) => r.id == updatedReview.id);
      if (index != -1) {
        _myReviews[index] = updatedReview;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Review updated successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _deleteReview(String reviewId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Review'),
        content: const Text('Are you sure you want to delete this review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _myReviews.removeWhere((review) => review.id == reviewId);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Review deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _WriteReviewSheet extends StatefulWidget {
  final Booking booking;
  
  const _WriteReviewSheet({required this.booking});
  
  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final double _rating = 5.0;
  late String _selectedService;
  late String _selectedSalon;
  bool _isSubmitting = false;
  
  @override
  void initState() {
    super.initState();
    // Initialize fields from the booking
    _selectedService = widget.booking.serviceType;
    _selectedSalon = widget.booking.salonName;
  }

  final List<String> _services = [
    'Hair Styling',
    'Facial Treatment',
    'Manicure',
    'Massage',
    'Eyebrow Threading',
  ];

  final List<String> _salons = [
    'Elite Beauty Lounge',
    'Beauty Haven Spa',
    'Glamour Studio',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      // Create new review for the completed booking
      final newReview = Review(
        id: 'review_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'user1', // Current user
        userName: 'You',
        userAvatar: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
        rating: _rating,
        comment: _commentController.text,
        date: DateTime.now(),
        serviceType: widget.booking.serviceType,
        salonName: widget.booking.salonName,
        bookingId: widget.booking.id,
        images: [],
        isVerified: true,
        canEdit: true, // User can edit their own reviews
      );
      
      Navigator.pop(context, newReview); // Return the new review
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const Text(
                  'Edit Review',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rating (Read-only)
                    const Text(
                      'Rating',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < _rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        );
                      }),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Service (Read-only)
                    const Text(
                      'Service',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _selectedService,
                      enabled: false,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Salon (Read-only)
                    const Text(
                      'Salon',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _selectedSalon,
                      enabled: false,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Comment
                    const Text(
                      'Your Review',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _commentController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Share your experience...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please write your review';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitReview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6437B2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Updating...',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                            : const Text(
                                'Update Review',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditReviewSheet extends StatefulWidget {
  final Review review;
  final Function(Review) onSave;

  const _EditReviewSheet({required this.review, required this.onSave});

  @override
  State<_EditReviewSheet> createState() => _EditReviewSheetState();
}

class _EditReviewSheetState extends State<_EditReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _commentController;
  late double _rating;
  late String _selectedService;
  late String _selectedSalon;
  bool _isSubmitting = false;

  final List<String> _services = [
    'Hair Styling',
    'Facial Treatment',
    'Manicure',
    'Massage',
    'Eyebrow Threading',
  ];

  final List<String> _salons = [
    'Elite Beauty Lounge',
    'Beauty Haven Spa',
    'Glamour Studio',
  ];

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(text: widget.review.comment);
    _rating = widget.review.rating;
    _selectedService = widget.review.serviceType;
    _selectedSalon = widget.review.salonName;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _saveReview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      final updatedReview = Review(
        id: widget.review.id,
        userId: widget.review.userId,
        userName: widget.review.userName,
        userAvatar: widget.review.userAvatar,
        rating: widget.review.rating, // Keep original rating (read-only)
        comment: _commentController.text, // Only this can be edited
        date: widget.review.date,
        serviceType: widget.review.serviceType, // Keep original service (read-only)
        salonName: widget.review.salonName, // Keep original salon (read-only)
        images: widget.review.images, // TODO: Allow editing images
        isVerified: widget.review.isVerified,
        bookingId: widget.review.bookingId,
        canEdit: widget.review.canEdit,
      );
      
      widget.onSave(updatedReview);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  'Edit Review',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rating
                    Text(
                      'Rating',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _rating = index + 1.0;
                            });
                          },
                          child: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 32,
                          ),
                        );
                      }),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Service
                    Text(
                      'Service',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _selectedService,
                      enabled: false,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Salon
                    Text(
                      'Salon',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _selectedSalon,
                      enabled: false,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Comment
                    Text(
                      'Your Review',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _commentController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Share your experience...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please write your review';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _saveReview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                'Save Changes',
                                style: AppTextStyles.buttonMedium,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}