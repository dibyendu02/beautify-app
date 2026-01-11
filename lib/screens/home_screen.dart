import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../core/providers/home_provider.dart';
import '../core/navigation/navigation_helpers.dart';
import '../core/auth/providers/user_provider.dart';
import '../core/widgets/skeleton_components.dart';
import '../core/widgets/empty_state_widget.dart';
import '../widgets/optimized_category_widget.dart';
import '../widgets/optimized_salon_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  late TextEditingController _locationController;
  late AnimationController _headerAnimationController;
  late Animation<double> _headerAnimation;
  
  // Debounce timer for scroll events
  Timer? _scrollDebounceTimer;
  
  bool _showTransformedHeader = false;
  bool _showLocationArea = false;
  String _selectedLocation = 'Current Location';
  final String _selectedDate = '05/29/2025';
  final String _selectedTime = 'Any time';
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController = ScrollController();
    _locationController = TextEditingController(text: _selectedLocation);
    
    // Animation controller for smooth header transformation
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _headerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _scrollController.addListener(_onScroll);
    
    // Add tab controller listener for smooth tab switching
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _scrollDebounceTimer?.cancel();
    _tabController.dispose();
    _scrollController.dispose();
    _locationController.dispose();
    _headerAnimationController.dispose();
    super.dispose();
  }

  // Optimized scroll handler with better debouncing
  void _onScroll() {
    // Only process if controller has clients and widget is mounted
    if (!_scrollController.hasClients || !mounted) return;
    
    _scrollDebounceTimer?.cancel();
    _scrollDebounceTimer = Timer(const Duration(milliseconds: 16), () { // 60fps timing
      if (!mounted || !_scrollController.hasClients) return;
      
      final currentOffset = _scrollController.offset;
      final shouldShow = currentOffset > 80;
      
      // Only update if state actually changed to prevent unnecessary rebuilds
      if (shouldShow != _showTransformedHeader) {
        setState(() {
          _showTransformedHeader = shouldShow;
          // Auto-collapse location area when scrolling up for better UX
          if (shouldShow && _showLocationArea) {
            _showLocationArea = false;
          }
        });
        
        // Use animation controller for smooth transitions
        if (shouldShow) {
          _headerAnimationController.forward();
        } else {
          _headerAnimationController.reverse();
        }
      }
    });
  }

  void _toggleLocationArea() {
    setState(() {
      _showLocationArea = !_showLocationArea;
    });
  }

  void _searchLocation() {
    final location = _locationController.text.trim();
    if (location.isNotEmpty && location != _selectedLocation) {
      setState(() {
        _selectedLocation = location;
        _showLocationArea = false; // Auto-close location area
      });
      // Navigate to search with location for services
      context.goToSearch(
        location: location,
        type: 'services',
      );
    } else if (location.isEmpty) {
      // Show validation feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a location'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _openMap() {
    // Navigate to map page
    context.go('/map');
  }

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Row(
                children: [
                  const Text(
                    'Select Location',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            ListView(
              shrinkWrap: true,
              children: [
                'Current Location',
                'Tallinn, Estonia',
                'Tartu, Estonia',
                'Parnu, Estonia',
              ].map((location) => ListTile(
                leading: Icon(
                  location == 'Current Location' 
                    ? Icons.my_location 
                    : Icons.location_on_outlined,
                  color: const Color(0xFF6437B2),
                ),
                title: Text(location),
                trailing: _selectedLocation == location 
                  ? const Icon(Icons.check, color: Color(0xFF6437B2))
                  : null,
                onTap: () {
                  setState(() {
                    _selectedLocation = location;
                    _locationController.text = location;
                  });
                  Navigator.pop(context);
                },
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return Stack(
      children: [
        // Background gradient - Extended to cover more area with RepaintBoundary
        RepaintBoundary(
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF051850),
                  Color(0xFF630164),
                  Color(0xFF6437B2),
                ],
                stops: [0.0, 0.7, 1.0],
              ),
            ),
          ),
        ),
        
        // Main content
        SafeArea(
          child: Column(
            children: [
              // Transforming Header - Optimized with RepaintBoundary
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _headerAnimation,
                  builder: (context, child) {
                    // Pre-calculate colors to avoid repeated Color.lerp calls
                    final topColor = _showTransformedHeader 
                        ? Color.lerp(Colors.transparent, const Color(0xFF051850), _headerAnimation.value)!
                        : Colors.transparent;
                    final bottomColor = _showTransformedHeader
                        ? Color.lerp(Colors.transparent, const Color(0xFF630164), _headerAnimation.value)!
                        : Colors.transparent;
                    
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [topColor, bottomColor],
                        ),
                        boxShadow: _showTransformedHeader ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08 * _headerAnimation.value),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ] : null,
                      ),
                    child: Column(
                      children: [
                        // Main header row
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              // Logo and brand section
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      'assets/images/beautify_logo.png',
                                      width: 32,
                                      height: 32,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.spa, color: Colors.white, size: 20),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      AnimatedDefaultTextStyle(
                                        duration: const Duration(milliseconds: 300),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: _showTransformedHeader ? 18 : 24,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.5,
                                        ),
                                        child: Consumer(
                                          builder: (context, ref, child) {
                                            final userState = ref.watch(userProvider);
                                            final user = userState.user;
                                            
                                            if (user != null && !_showTransformedHeader) {
                                              return Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('beautify'),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Hi, ${user.firstName}! 👋',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w400,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }
                                            return const Text('beautify');
                                          },
                                        ),
                                      ),
                                      // Location indicator pill - only show when not transformed
                                      if (!_showTransformedHeader)
                                        const SizedBox(height: 4),
                                      if (!_showTransformedHeader)
                                        GestureDetector(
                                          onTap: _toggleLocationArea,
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _showLocationArea 
                                                ? Colors.white.withValues(alpha: 0.25) 
                                                : Colors.white.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: _showLocationArea 
                                                  ? Colors.white.withValues(alpha: 0.4) 
                                                  : Colors.white.withValues(alpha: 0.25),
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  color: Colors.white.withValues(alpha: 0.9),
                                                  size: 12,
                                                ),
                                                const SizedBox(width: 4),
                                                ConstrainedBox(
                                                  constraints: BoxConstraints(
                                                    maxWidth: MediaQuery.of(context).size.width * 0.3,
                                                  ),
                                                  child: Text(
                                                    _selectedLocation.length > 15 
                                                      ? '${_selectedLocation.substring(0, 15)}...'
                                                      : _selectedLocation,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(width: 2),
                                                AnimatedRotation(
                                                  duration: const Duration(milliseconds: 200),
                                                  turns: _showLocationArea ? 0.5 : 0,
                                                  child: Icon(
                                                    Icons.keyboard_arrow_down,
                                                    color: Colors.white.withValues(alpha: 0.7),
                                                    size: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              
                              const Spacer(),
                              
                              // Action buttons with better spacing
                              Row(
                                children: [
                                  IconButton(
                                    icon: RepaintBoundary(
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/cartIcon.svg',
                                            width: 22,
                                            height: 22,
                                            colorFilter: ColorFilter.mode(
                                              Colors.white.withValues(alpha: 0.9),
                                              BlendMode.srcIn,
                                            ),
                                            placeholderBuilder: (context) => const Icon(
                                              Icons.shopping_cart_outlined,
                                              color: Colors.white,
                                              size: 22,
                                            ),
                                          ),
                                        // Circular cart badge positioned in top-right corner
                                        Consumer(
                                          builder: (context, ref, child) {
                                            try {
                                              final cartCount = ref.watch(cartItemsCountProvider);
                                              if (cartCount == 0) return const SizedBox();
                                              
                                              return Positioned(
                                                right: -4,
                                                top: -4,
                                                child: CircleAvatar(
                                                  radius: 8,
                                                  backgroundColor: const Color(0xFFE91E63),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: Colors.white,
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        cartCount.toString(),
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            } catch (e) {
                                              // Fallback if cart provider fails
                                              debugPrint('Cart count error: $e');
                                              return const SizedBox();
                                            }
                                          },
                                        ),
                                        ],
                                      ),
                                    ),
                                    onPressed: () {
                                      // Navigate to cart page
                                      context.go('/cart');
                                    },
                                    padding: const EdgeInsets.all(8),
                                  ),
                                  IconButton(
                                    icon: SvgPicture.asset(
                                      'assets/icons/profileIcon.svg',
                                      width: 22,
                                      height: 22,
                                      colorFilter: ColorFilter.mode(
                                        Colors.white.withValues(alpha: 0.9),
                                        BlendMode.srcIn,
                                      ),
                                      placeholderBuilder: (context) => const Icon(
                                        Icons.person_outline,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                    onPressed: () {
                                      // Navigate to customer profile (handled by unified router)
                                      context.go('/customer-profile');
                                    },
                                    padding: const EdgeInsets.all(8),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        // Location section - positioned below when transformed
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: _showTransformedHeader ? 40 : 0,
                          curve: Curves.easeInOut,
                          child: _showTransformedHeader 
                            ? Padding(
                                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: GestureDetector(
                                    onTap: _showLocationPicker,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.25),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: Colors.white.withValues(alpha: 0.95),
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          ConstrainedBox(
                                            constraints: BoxConstraints(
                                              maxWidth: MediaQuery.of(context).size.width * 0.5,
                                            ),
                                            child: Text(
                                              _selectedLocation.length > 18 
                                                ? '${_selectedLocation.substring(0, 18)}...'
                                                : _selectedLocation,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.keyboard_arrow_down,
                                            color: Colors.white.withValues(alpha: 0.7),
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    );
                  },
                ),
              ),
              
              // Search Bar - Always visible and prominent
              if (!_showTransformedHeader)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: GestureDetector(
                    onTap: () {
                      // Navigate to search input screen
                      context.go('/search-input');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: Colors.grey[400]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'All treatments and venues...',
                              style: TextStyle(color: Colors.grey[500], fontSize: 15),
                            ),
                          ),
                          Icon(Icons.tune, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  ),
                ),
              
              // Expandable Location Area with smooth animation
              if (!_showTransformedHeader)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: _showLocationArea ? 200 : 0,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _showLocationArea ? 1.0 : 0.0,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      maxHeight: 200,
                      child: Container(
                        height: 200,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: _showLocationArea ? BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ) : null,
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 10),
                              // Location Input Field
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  controller: _locationController,
                                  decoration: InputDecoration(
                                    prefixIcon: Icon(Icons.location_on_outlined, color: Colors.grey[600]),
                                    suffixIcon: PopupMenuButton<String>(
                                      icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                                      onSelected: (value) {
                                        setState(() {
                                          _selectedLocation = value;
                                          _locationController.text = value;
                                        });
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'Current Location', child: Text('Current Location')),
                                        const PopupMenuItem(value: 'Tallinn, Estonia', child: Text('Tallinn, Estonia')),
                                        const PopupMenuItem(value: 'Tartu, Estonia', child: Text('Tartu, Estonia')),
                                        const PopupMenuItem(value: 'Parnu, Estonia', child: Text('Parnu, Estonia')),
                                      ],
                                    ),
                                    hintText: 'Enter location',
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  onSubmitted: (_) => _searchLocation(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              
                              // Date and Time
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.08),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.calendar_today_outlined, color: Colors.grey[600], size: 18),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              _selectedDate,
                                              style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.08),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.access_time, color: Colors.grey[600], size: 18),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              _selectedTime,
                                              style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              
                              // Search and Map Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFF051850),
                                            Color(0xFF6437B2),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF6437B2).withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 6),
                                            spreadRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: _searchLocation,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: Colors.white,
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(alpha: 0.2),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: const Icon(
                                                Icons.search,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            const Text(
                                              'Search',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        color: Colors.white,
                                        border: Border.all(
                                          color: const Color(0xFF6437B2).withValues(alpha: 0.2),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF6437B2).withValues(alpha: 0.15),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                            spreadRadius: 0,
                                          ),
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.05),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                            spreadRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: _openMap,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: const Color(0xFF6437B2),
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF6437B2).withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: const Icon(
                                                Icons.map_outlined,
                                                size: 18,
                                                color: Color(0xFF6437B2),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            const Text(
                                              'Map',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF6437B2),
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      
                      // White content section with curves and margin for smooth transition
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.of(context).size.height * 0.3,
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(28),
                            topRight: Radius.circular(28),
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Tab Bar
                                Container(
                                  margin: const EdgeInsets.all(16),
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: TabBar(
                                    controller: _tabController,
                                    labelColor: Colors.white,
                                    unselectedLabelColor: Colors.grey[600],
                                    indicator: BoxDecoration(
                                      color: const Color(0xFF6437B2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    indicatorSize: TabBarIndicatorSize.tab,
                                    labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                    dividerColor: Colors.transparent,
                                    tabs: const [
                                      Tab(text: 'Salons'),
                                      Tab(text: 'Freelancers'),
                                    ],
                                  ),
                                ),
                                
                                // Categories
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Browse by Category',
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 16),
                                      Consumer(
                                        builder: (context, ref, child) {
                                          final categories = ref.watch(categoriesProvider);
                                          final selectedCategory = ref.watch(selectedCategoryProvider);
                                          
                                          return SizedBox(
                                            height: 85,
                                            child: ListView.builder(
                                              scrollDirection: Axis.horizontal,
                                              physics: const BouncingScrollPhysics(),
                                              itemCount: categories.length,
                                              itemBuilder: (context, index) {
                                                final category = categories[index];
                                                final isSelected = selectedCategory == category['id'];
                                                
                                                return OptimizedCategoryWidget(
                                                  label: category['name'],
                                                  iconOrAsset: category['icon'],
                                                  isSelected: isSelected,
                                                  color: Color(category['color']),
                                                  onTap: () {
                                                    // Update selected category
                                                    ref.read(selectedCategoryProvider.notifier).state = category['id'];
                                                    // Navigate to search with category filter for services
                                                    NavigationHelpers.goToCategorySearch(
                                                      context,
                                                      category: category['id'],
                                                      location: _selectedLocation,
                                                      contextType: 'services', // Home page categories should search services
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                
                                // Tab Content - Dynamic height based on content
                                AnimatedBuilder(
                                  animation: _tabController,
                                  builder: (context, child) {
                                    return _tabController.index == 0 
                                        ? _buildSalonsContent()
                                        : _buildFreelancersContent();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildHomeContent(),
    );
  }


  Widget _buildSalonsContent() {
    return Consumer(
      builder: (context, ref, child) {
        final featuredSalons = ref.watch(featuredSalonsProvider);
        final nearbySalons = ref.watch(nearbySalonsProvider);
        
        return Column(
          children: [
            // Featured Salons Section
            featuredSalons.when(
              data: (salons) {
                if (salons.isEmpty) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Featured Salons',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Top rated beauty salons for you',
                              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: EmptyStates.noMerchants(
                          onRefresh: () {
                            ref.refresh(featuredSalonsProvider);
                          },
                        ),
                      ),
                    ],
                  );
                }
                return _buildHorizontalList('Featured Salons', 'Top rated beauty salons for you', salons);
              },
              loading: () => const SkeletonHorizontalList(
                title: 'Featured Salons',
                itemCount: 3,
              ),
              error: (error, stack) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Featured Salons',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Top rated beauty salons for you',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: EmptyStates.networkError(
                      onRetry: () {
                        ref.refresh(featuredSalonsProvider);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Nearby Salons Section
            nearbySalons.when(
              data: (salons) {
                if (salons.isEmpty) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nearby Salons',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Beauty salons close to you',
                              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: EmptyStates.noMerchants(
                          onRefresh: () {
                            ref.refresh(nearbySalonsProvider);
                          },
                        ),
                      ),
                    ],
                  );
                }
                return _buildHorizontalList('Nearby Salons', 'Beauty salons close to you', salons);
              },
              loading: () => const SkeletonHorizontalList(
                title: 'Nearby Salons',
                itemCount: 2,
              ),
              error: (error, stack) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nearby Salons',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Beauty salons close to you',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: EmptyStates.networkError(
                      onRetry: () {
                        ref.refresh(nearbySalonsProvider);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _buildFreelancersContent() {
    return Column(
      children: [
        // Show skeleton for freelancers too (simulate loading)
        const SkeletonHorizontalList(
          title: 'Featured Freelancers',
          itemCount: 3,
        ),
        const SizedBox(height: 32),
        
        // Empty state for freelancers
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Professional Freelancers',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Experienced professionals ready to serve you',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: EmptyStates.comingSoon(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHorizontalList(String title, String subtitle, List<Map<String, dynamic>> items) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: 240,
            minHeight: 240,
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return OptimizedSalonCard(
                item: items[index],
                index: index,
                onTap: () {
                  // Navigate to salon details page
                  final salonId = items[index]['id'] ?? 'salon_${index + 1}';
                  context.go('/salon/$salonId');
                },
              );
            },
          ),
        ),
      ],
    );
  }

}