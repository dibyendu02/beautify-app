import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/location_service.dart';
import '../models/salon.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'salon_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late GoogleMapController _mapController;
  late LocationService _locationService;
  late AnimationController _fabAnimationController;
  late AnimationController _filterAnimationController;
  late Animation<double> _fabAnimation;
  late Animation<double> _filterAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  
  Position? _currentPosition;
  StreamSubscription<Position>? _positionSubscription;
  Set<Marker> _markers = {};
  List<SalonDetail> _allSalons = [];
  List<SalonDetail> _filteredSalons = [];
  SalonDetail? _selectedSalon;
  
  // Filter states
  bool _showFilterPanel = false;
  final List<String> _selectedServices = [];
  double _selectedRating = 0.0;
  double _selectedDistance = 20.0;
  final List<String> _selectedPriceRanges = [];
  bool _openNowOnly = false;
  
  // Map settings
  MapType _currentMapType = MapType.normal;
  bool _isLoading = true;

  final Set<String> _serviceTypes = {
    'Hair Styling',
    'Hair Coloring',
    'Nail Care',
    'Manicure',
    'Pedicure',
    'Facial Treatment',
    'Massage',
    'Makeup',
    'Eyebrow Shaping',
    'Eyelash Extensions',
  };


  @override
  void initState() {
    super.initState();
    _locationService = LocationService();
    
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _filterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _fabAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.elasticOut),
    );
    
    _filterAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _filterAnimationController, curve: Curves.easeInOut),
    );
    
    _initializeLocation();
    _loadSampleSalons();
    
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _positionSubscription?.cancel();
    _locationService.stopLocationUpdates();
    _fabAnimationController.dispose();
    _filterAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    try {
      Position? position = await _locationService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() {
          _currentPosition = position;
          _isLoading = false;
        });
        
        _updateCameraPosition(position);
        _startLocationUpdates();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _startLocationUpdates() {
    _positionSubscription = _locationService.positionStream.listen((position) {
      if (mounted) {
        setState(() => _currentPosition = position);
        _updateUserMarker();
      }
    });
    _locationService.startLocationUpdates();
  }

  void _updateCameraPosition(Position position) {
    _mapController.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        15.0,
      ),
    );
  }

  void _loadSampleSalons() {
    _allSalons = [
      _createSampleSalon(
        id: '1',
        name: 'Luxe Beauty Spa',
        latitude: 59.4370,
        longitude: 24.7536,
        rating: 4.8,
        services: ['Facial Treatment', 'Massage', 'Hair Styling'],
      ),
      _createSampleSalon(
        id: '2',
        name: 'Elite Hair Studio',
        latitude: 59.4390,
        longitude: 24.7580,
        rating: 4.6,
        services: ['Hair Styling', 'Hair Coloring', 'Makeup'],
      ),
      _createSampleSalon(
        id: '3',
        name: 'Glamour Nails',
        latitude: 59.4350,
        longitude: 24.7520,
        rating: 4.9,
        services: ['Nail Care', 'Manicure', 'Pedicure'],
      ),
      _createSampleSalon(
        id: '4',
        name: 'Zen Facial Spa',
        latitude: 59.4410,
        longitude: 24.7600,
        rating: 4.7,
        services: ['Facial Treatment', 'Eyebrow Shaping', 'Eyelash Extensions'],
      ),
      _createSampleSalon(
        id: '5',
        name: 'Beauty Corner',
        latitude: 59.4330,
        longitude: 24.7510,
        rating: 4.5,
        services: ['Hair Styling', 'Makeup', 'Nail Care'],
      ),
    ];
    
    _applyFilters();
  }

  SalonDetail _createSampleSalon({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required double rating,
    required List<String> services,
  }) {
    double distance = 0.0;
    if (_currentPosition != null) {
      distance = _locationService.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        latitude,
        longitude,
      );
    }

    return SalonDetail(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      rating: rating,
      reviewCount: (rating * 20).round(),
      description: 'Premium beauty services in the heart of Tallinn',
      address: '123 Beauty Street, Tallinn',
      phone: '+372 1234 5678',
      images: ['https://example.com/salon$id.jpg'],
      services: services.map((serviceName) => Service(
        id: '$id-${serviceName.toLowerCase().replaceAll(' ', '-')}',
        name: serviceName,
        description: 'Professional $serviceName service',
        price: 50.0 + (rating * 10),
        duration: 60,
        category: serviceName,
        isAvailable: true,
        images: [],
      )).toList(),
      staff: [],
      reviews: [],
      hours: const BusinessHours(hours: {}),
      priceRange: const PriceRange(min: 30, max: 120, currency: '€'),
      specialties: services,
      isOpen: true,
      distance: distance,
      category: 'Beauty Salon',
      awards: [],
      yearsInBusiness: 5,
    );
  }

  void _applyFilters() {
    _filteredSalons = _allSalons.where((salon) {
      // Service filter
      if (_selectedServices.isNotEmpty) {
        bool hasMatchingService = _selectedServices.any((service) =>
          salon.services.any((s) => s.name == service));
        if (!hasMatchingService) return false;
      }
      
      // Rating filter
      if (_selectedRating > 0 && salon.rating < _selectedRating) {
        return false;
      }
      
      // Distance filter
      if (_currentPosition != null) {
        double distance = _locationService.calculateDistance(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          salon.latitude,
          salon.longitude,
        );
        if (distance > _selectedDistance * 1000) return false;
      }
      
      // Open now filter
      if (_openNowOnly && !salon.isOpen) {
        return false;
      }
      
      return true;
    }).toList();
    
    _updateMarkers();
  }

  void _updateMarkers() {
    Set<Marker> markers = {};
    
    // Add user location marker
    if (_currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );
    }
    
    // Add salon markers
    for (var salon in _filteredSalons) {
      markers.add(
        Marker(
          markerId: MarkerId(salon.id),
          position: LatLng(salon.latitude, salon.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
          infoWindow: InfoWindow(
            title: salon.name,
            snippet: '${salon.rating} ⭐ • ${_locationService.formatDistance(salon.distance)}',
          ),
          onTap: () => _onMarkerTapped(salon),
        ),
      );
    }
    
    setState(() => _markers = markers);
  }

  void _updateUserMarker() {
    if (_currentPosition != null) {
      final userMarker = Marker(
        markerId: const MarkerId('user_location'),
        position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: 'Your Location'),
      );
      
      setState(() {
        _markers.removeWhere((marker) => marker.markerId.value == 'user_location');
        _markers.add(userMarker);
      });
    }
  }

  void _onMarkerTapped(SalonDetail salon) {
    setState(() => _selectedSalon = salon);
    _showSalonBottomSheet(salon);
  }

  void _showSalonBottomSheet(SalonDetail salon) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSalonBottomSheet(salon),
    );
  }

  Widget _buildSalonBottomSheet(SalonDetail salon) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Salon image placeholder
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(16),
                      gradient: AppColors.primaryGradient,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.store,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Salon name and rating
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          salon.name,
                          style: AppTextStyles.h5.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              salon.rating.toStringAsFixed(1),
                              style: AppTextStyles.labelMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Distance and status
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _locationService.formatDistance(salon.distance),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: salon.isOpen ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          salon.isOpen ? 'Open' : 'Closed',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: salon.isOpen ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Description
                  Text(
                    salon.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Services
                  Text(
                    'Services',
                    style: AppTextStyles.h6.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: salon.services.take(6).map((service) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          service.name,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openDirections(salon),
                          icon: const Icon(Icons.directions),
                          label: const Text('Directions'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _callSalon(salon),
                          icon: const Icon(Icons.phone),
                          label: const Text('Call'),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SalonDetailScreen(salonId: salon.id),
                          ),
                        );
                      },
                      child: const Text('View Details & Book'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openDirections(SalonDetail salon) async {
    final url = 'https://www.google.com/maps/dir/?api=1&destination=${salon.latitude},${salon.longitude}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _callSalon(SalonDetail salon) async {
    final url = 'tel:${salon.phone}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _centerOnUserLocation() {
    if (_currentPosition != null) {
      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          15.0,
        ),
      );
    }
  }

  void _toggleFilterPanel() {
    setState(() => _showFilterPanel = !_showFilterPanel);
    if (_showFilterPanel) {
      _filterAnimationController.forward();
    } else {
      _filterAnimationController.reverse();
    }
  }

  void _searchSalons(String query) {
    if (query.isEmpty) {
      _applyFilters();
      return;
    }
    
    setState(() {
      _filteredSalons = _allSalons.where((salon) =>
        salon.name.toLowerCase().contains(query.toLowerCase()) ||
        salon.services.any((service) =>
          service.name.toLowerCase().contains(query.toLowerCase()))).toList();
    });
    _updateMarkers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                  onMapCreated: (GoogleMapController controller) {
                    _mapController = controller;
                    if (_currentPosition != null) {
                      _updateCameraPosition(_currentPosition!);
                    }
                  },
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      _currentPosition?.latitude ?? LocationService.defaultLatitude,
                      _currentPosition?.longitude ?? LocationService.defaultLongitude,
                    ),
                    zoom: 13.0,
                  ),
                  markers: _markers,
                  mapType: _currentMapType,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onTap: (_) {
                    if (_selectedSalon != null) {
                      setState(() => _selectedSalon = null);
                    }
                  },
                ),
          
          // Search bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: Container(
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
              child: TextField(
                controller: _searchController,
                onChanged: _searchSalons,
                decoration: InputDecoration(
                  hintText: 'Search salons, services...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: _toggleFilterPanel,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          
          // Filter panel
          if (_showFilterPanel)
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              left: 16,
              right: 16,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -1),
                  end: Offset.zero,
                ).animate(_filterAnimation),
                child: _buildFilterPanel(),
              ),
            ),
          
          // Floating action buttons
          Positioned(
            bottom: 100,
            right: 16,
            child: ScaleTransition(
              scale: _fabAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton(
                    heroTag: 'map_type',
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: () {
                      setState(() {
                        _currentMapType = _currentMapType == MapType.normal
                            ? MapType.satellite
                            : MapType.normal;
                      });
                    },
                    child: Icon(
                      _currentMapType == MapType.normal
                          ? Icons.satellite
                          : Icons.map,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton(
                    heroTag: 'center_location',
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: _centerOnUserLocation,
                    child: const Icon(
                      Icons.my_location,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedServices.clear();
                    _selectedRating = 0.0;
                    _selectedDistance = 20.0;
                    _selectedPriceRanges.clear();
                    _openNowOnly = false;
                  });
                  _applyFilters();
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Services filter
          Text(
            'Services',
            style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _serviceTypes.map((service) {
              final isSelected = _selectedServices.contains(service);
              return FilterChip(
                label: Text(service),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedServices.add(service);
                    } else {
                      _selectedServices.remove(service);
                    }
                  });
                  _applyFilters();
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                checkmarkColor: AppColors.primary,
              );
            }).toList(),
          ),
          
          const SizedBox(height: 16),
          
          // Rating filter
          Text(
            'Minimum Rating',
            style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          Slider(
            value: _selectedRating,
            max: 5.0,
            divisions: 10,
            label: _selectedRating > 0 ? '${_selectedRating.toStringAsFixed(1)}+' : 'Any',
            onChanged: (value) {
              setState(() => _selectedRating = value);
              _applyFilters();
            },
          ),
          
          const SizedBox(height: 8),
          
          // Distance filter
          Text(
            'Distance',
            style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          Slider(
            value: _selectedDistance,
            min: 1.0,
            max: 50.0,
            divisions: 49,
            label: '${_selectedDistance.toInt()}km',
            onChanged: (value) {
              setState(() => _selectedDistance = value);
              _applyFilters();
            },
          ),
          
          const SizedBox(height: 8),
          
          // Open now filter
          CheckboxListTile(
            title: const Text('Open Now'),
            value: _openNowOnly,
            onChanged: (value) {
              setState(() => _openNowOnly = value ?? false);
              _applyFilters();
            },
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }
}