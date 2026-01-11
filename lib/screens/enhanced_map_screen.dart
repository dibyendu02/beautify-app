import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/location_service.dart';
import '../services/location_api_service.dart';
import '../models/salon.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'salon_detail_screen.dart';

class EnhancedMapScreen extends StatefulWidget {
  const EnhancedMapScreen({super.key});

  @override
  State<EnhancedMapScreen> createState() => _EnhancedMapScreenState();
}

class _EnhancedMapScreenState extends State<EnhancedMapScreen> 
    with TickerProviderStateMixin {
  late GoogleMapController _mapController;
  late LocationService _locationService;
  late AnimationController _fabAnimationController;
  late AnimationController _filterAnimationController;
  late AnimationController _clusterAnimationController;
  
  final TextEditingController _searchController = TextEditingController();
  
  Position? _currentPosition;
  StreamSubscription<Position>? _positionSubscription;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  Set<Polygon> _polygons = {};
  List<SalonDetail> _allSalons = [];
  List<SalonDetail> _filteredSalons = [];
  List<ServiceHotspot> _serviceHotspots = [];
  List<PopularArea> _popularAreas = [];
  SalonDetail? _selectedSalon;
  
  // Enhanced Filter states
  bool _showFilterPanel = false;
  bool _showHeatMap = false;
  bool _showClusters = true;
  bool _showPopularAreas = false;
  bool _showServiceHotspots = false;
  final List<String> _selectedServices = [];
  double _selectedRating = 0.0;
  double _selectedDistance = 20.0;
  final List<String> _selectedPriceRanges = [];
  bool _openNowOnly = false;
  
  // Map settings
  MapType _currentMapType = MapType.normal;
  bool _isLoading = true;
  bool _isLoadingData = false;
  String? _selectedCategory;
  
  // Interactive features
  final Map<String, int> _serviceClusterCounts = {};
  double _currentZoom = 13.0;
  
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

  final List<String> _categories = [
    'All',
    'Hair Salon',
    'Nail Salon',
    'Spa',
    'Beauty Clinic',
    'Barbershop',
  ];

  @override
  void initState() {
    super.initState();
    LocationApiService.initialize();
    _locationService = LocationService();
    
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _filterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _clusterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _initializeLocation();
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _positionSubscription?.cancel();
    _locationService.stopLocationUpdates();
    _fabAnimationController.dispose();
    _filterAnimationController.dispose();
    _clusterAnimationController.dispose();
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
        _loadMapData();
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
        _currentZoom,
      ),
    );
    }

  Future<void> _loadMapData() async {
    if (_currentPosition == null) return;
    
    setState(() => _isLoadingData = true);
    
    try {
      final mapData = await LocationApiService.getMapData(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radius: _selectedDistance,
        category: _selectedCategory != 'All' ? _selectedCategory : null,
      );
      
      if (mapData != null && mounted) {
        setState(() {
          _allSalons = mapData.merchants;
          _serviceHotspots = mapData.hotspots;
          _popularAreas = mapData.popularAreas;
        });
        
        _applyFilters();
        _updateServiceClusters();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load map data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoadingData = false);
    }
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
      if (_currentPosition != null && salon.distance > _selectedDistance * 1000) {
        return false;
      }
      
      // Open now filter
      if (_openNowOnly && !salon.isOpen) {
        return false;
      }
      
      return true;
    }).toList();
    
    _updateMarkers();
    _updateVisualizationLayers();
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
    
    // Add salon markers or clusters
    if (_showClusters && _currentZoom < 14.0) {
      markers.addAll(_createClusterMarkers());
    } else {
      for (var salon in _filteredSalons) {
        markers.add(
          Marker(
            markerId: MarkerId(salon.id),
            position: LatLng(salon.latitude, salon.longitude),
            icon: _getMarkerIcon(salon),
            infoWindow: InfoWindow(
              title: salon.name,
              snippet: '${salon.rating} ⭐ • ${_locationService.formatDistance(salon.distance)}',
            ),
            onTap: () => _onMarkerTapped(salon),
          ),
        );
      }
    }
    
    setState(() => _markers = markers);
  }

  BitmapDescriptor _getMarkerIcon(SalonDetail salon) {
    if (salon.rating >= 4.5) {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
    } else if (salon.rating >= 4.0) {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    } else {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  Set<Marker> _createClusterMarkers() {
    Set<Marker> clusterMarkers = {};
    Map<String, List<SalonDetail>> clusters = {};
    
    // Simple grid-based clustering
    double gridSize = 0.01; // Approximately 1km
    
    for (var salon in _filteredSalons) {
      String gridKey = '${(salon.latitude / gridSize).floor()}_${(salon.longitude / gridSize).floor()}';
      clusters.putIfAbsent(gridKey, () => []).add(salon);
    }
    
    for (var entry in clusters.entries) {
      List<SalonDetail> salonsInCluster = entry.value;
      if (salonsInCluster.length == 1) {
        // Single salon, show normal marker
        SalonDetail salon = salonsInCluster.first;
        clusterMarkers.add(
          Marker(
            markerId: MarkerId(salon.id),
            position: LatLng(salon.latitude, salon.longitude),
            icon: _getMarkerIcon(salon),
            onTap: () => _onMarkerTapped(salon),
          ),
        );
      } else {
        // Multiple salons, show cluster marker
        double avgLat = salonsInCluster.map((s) => s.latitude).reduce((a, b) => a + b) / salonsInCluster.length;
        double avgLng = salonsInCluster.map((s) => s.longitude).reduce((a, b) => a + b) / salonsInCluster.length;
        
        clusterMarkers.add(
          Marker(
            markerId: MarkerId('cluster_${entry.key}'),
            position: LatLng(avgLat, avgLng),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
            infoWindow: InfoWindow(
              title: '${salonsInCluster.length} Salons',
              snippet: 'Tap to see details',
            ),
            onTap: () => _onClusterTapped(salonsInCluster),
          ),
        );
      }
    }
    
    return clusterMarkers;
  }

  void _updateVisualizationLayers() {
    Set<Circle> circles = {};
    Set<Polygon> polygons = {};
    
    // Service hotspots
    if (_showServiceHotspots) {
      for (var hotspot in _serviceHotspots) {
        circles.add(
          Circle(
            circleId: CircleId('hotspot_${hotspot.service}'),
            center: LatLng(hotspot.center.latitude, hotspot.center.longitude),
            radius: hotspot.radius,
            fillColor: _getHotspotColor(hotspot.service).withValues(alpha: 0.3),
            strokeColor: _getHotspotColor(hotspot.service),
            strokeWidth: 2,
          ),
        );
      }
    }
    
    // Popular areas
    if (_showPopularAreas) {
      for (var area in _popularAreas) {
        polygons.add(
          Polygon(
            polygonId: PolygonId('area_${area.name}'),
            points: _getAreaPolygonPoints(area),
            fillColor: AppColors.primary.withValues(alpha: 0.2),
            strokeColor: AppColors.primary,
            strokeWidth: 2,
          ),
        );
      }
    }
    
    // Heat map circles for salon density
    if (_showHeatMap) {
      circles.addAll(_createHeatMapCircles());
    }
    
    setState(() {
      _circles = circles;
      _polygons = polygons;
    });
  }

  Color _getHotspotColor(String service) {
    switch (service.toLowerCase()) {
      case 'hair styling': return Colors.purple;
      case 'nail care': return Colors.pink;
      case 'facial treatment': return Colors.green;
      case 'massage': return Colors.blue;
      default: return AppColors.primary;
    }
  }

  List<LatLng> _getAreaPolygonPoints(PopularArea area) {
    // Create a rectangle around the area bounds
    return [
      LatLng(area.bounds.southwest.latitude, area.bounds.southwest.longitude),
      LatLng(area.bounds.northeast.latitude, area.bounds.southwest.longitude),
      LatLng(area.bounds.northeast.latitude, area.bounds.northeast.longitude),
      LatLng(area.bounds.southwest.latitude, area.bounds.northeast.longitude),
    ];
  }

  Set<Circle> _createHeatMapCircles() {
    Set<Circle> heatCircles = {};
    
    // Create density-based heat map
    Map<String, int> densityGrid = {};
    double gridSize = 0.005; // Smaller grid for heat map
    
    for (var salon in _filteredSalons) {
      String gridKey = '${(salon.latitude / gridSize).floor()}_${(salon.longitude / gridSize).floor()}';
      densityGrid[gridKey] = (densityGrid[gridKey] ?? 0) + 1;
    }
    
    for (var entry in densityGrid.entries) {
      if (entry.value > 1) {
        List<String> coords = entry.key.split('_');
        double lat = double.parse(coords[0]) * gridSize + gridSize / 2;
        double lng = double.parse(coords[1]) * gridSize + gridSize / 2;
        
        double intensity = math.min(entry.value / 10.0, 1.0);
        Color heatColor = Color.lerp(Colors.blue, Colors.red, intensity)!;
        
        heatCircles.add(
          Circle(
            circleId: CircleId('heat_${entry.key}'),
            center: LatLng(lat, lng),
            radius: 200 + (intensity * 300),
            fillColor: heatColor.withValues(alpha: 0.4),
            strokeColor: heatColor,
            strokeWidth: 1,
          ),
        );
      }
    }
    
    return heatCircles;
  }

  void _updateServiceClusters() {
    _serviceClusterCounts.clear();
    for (var salon in _filteredSalons) {
      for (var service in salon.services) {
        _serviceClusterCounts[service.name] = 
            (_serviceClusterCounts[service.name] ?? 0) + 1;
      }
    }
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

  void _onClusterTapped(List<SalonDetail> salons) {
    _showClusterBottomSheet(salons);
  }

  void _showSalonBottomSheet(SalonDetail salon) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSalonBottomSheet(salon),
    );
  }

  void _showClusterBottomSheet(List<SalonDetail> salons) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildClusterBottomSheet(salons),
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
                              salon.rating.toString(),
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

  Widget _buildClusterBottomSheet(List<SalonDetail> salons) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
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
          
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '${salons.length} Salons in this area',
              style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: salons.length,
              itemBuilder: (context, index) {
                final salon = salons[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(
                        Icons.store,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(salon.name),
                    subtitle: Text(
                      '${salon.rating} ⭐ • ${_locationService.formatDistance(salon.distance)}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.pop(context);
                      _onMarkerTapped(salon);
                    },
                  ),
                );
              },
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

  void _searchSalons(String query) async {
    if (query.isEmpty) {
      _applyFilters();
      return;
    }
    
    if (_currentPosition != null) {
      final results = await LocationApiService.searchLocations(
        query: query,
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radius: _selectedDistance,
      );
      
      if (results != null && mounted) {
        // Update map to show search results
        // This would require converting LocationSearchResult to SalonDetail
        // For now, we'll use local filtering
        setState(() {
          _filteredSalons = _allSalons.where((salon) =>
            salon.name.toLowerCase().contains(query.toLowerCase()) ||
            salon.services.any((service) =>
              service.name.toLowerCase().contains(query.toLowerCase()))).toList();
        });
        _updateMarkers();
      }
    }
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
                    zoom: _currentZoom,
                  ),
                  markers: _markers,
                  circles: _circles,
                  polygons: _polygons,
                  mapType: _currentMapType,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onCameraMove: (CameraPosition position) {
                    _currentZoom = position.zoom;
                  },
                  onCameraIdle: () {
                    if (_showClusters) {
                      _updateMarkers();
                    }
                  },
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
          
          // Category filter chips
          Positioned(
            top: MediaQuery.of(context).padding.top + 80,
            left: 16,
            right: 16,
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategory == category || 
                      (_selectedCategory == null && category == 'All');
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = category == 'All' ? null : category;
                        });
                        _loadMapData();
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      checkmarkColor: AppColors.primary,
                      backgroundColor: Colors.white,
                    ),
                  );
                },
              ),
            ),
          ),
          
          // Filter panel
          if (_showFilterPanel)
            Positioned(
              top: MediaQuery.of(context).padding.top + 140,
              left: 16,
              right: 16,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -1),
                  end: Offset.zero,
                ).animate(_filterAnimationController),
                child: _buildEnhancedFilterPanel(),
              ),
            ),
          
          // Loading indicator
          if (_isLoadingData)
            Positioned(
              top: MediaQuery.of(context).padding.top + 140,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          
          // Enhanced floating action buttons
          Positioned(
            bottom: 100,
            right: 16,
            child: ScaleTransition(
              scale: AnimationController(
                duration: const Duration(milliseconds: 300),
                vsync: this,
              )..forward(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Visualization controls
                  FloatingActionButton(
                    heroTag: 'toggle_heat_map',
                    mini: true,
                    backgroundColor: _showHeatMap ? AppColors.primary : Colors.white,
                    onPressed: () {
                      setState(() {
                        _showHeatMap = !_showHeatMap;
                      });
                      _updateVisualizationLayers();
                    },
                    child: Icon(
                      Icons.whatshot,
                      color: _showHeatMap ? Colors.white : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton(
                    heroTag: 'toggle_clusters',
                    mini: true,
                    backgroundColor: _showClusters ? AppColors.primary : Colors.white,
                    onPressed: () {
                      setState(() {
                        _showClusters = !_showClusters;
                      });
                      _updateMarkers();
                    },
                    child: Icon(
                      Icons.group_work,
                      color: _showClusters ? Colors.white : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton(
                    heroTag: 'toggle_areas',
                    mini: true,
                    backgroundColor: _showPopularAreas ? AppColors.primary : Colors.white,
                    onPressed: () {
                      setState(() {
                        _showPopularAreas = !_showPopularAreas;
                      });
                      _updateVisualizationLayers();
                    },
                    child: Icon(
                      Icons.area_chart,
                      color: _showPopularAreas ? Colors.white : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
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

  Widget _buildEnhancedFilterPanel() {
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
                'Filters & Visualization',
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
                    _showHeatMap = false;
                    _showClusters = true;
                    _showPopularAreas = false;
                    _showServiceHotspots = false;
                  });
                  _applyFilters();
                },
                child: const Text('Reset'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Visualization toggles
          Text(
            'Map Visualization',
            style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Heat Map'),
                selected: _showHeatMap,
                onSelected: (selected) {
                  setState(() => _showHeatMap = selected);
                  _updateVisualizationLayers();
                },
              ),
              FilterChip(
                label: const Text('Clusters'),
                selected: _showClusters,
                onSelected: (selected) {
                  setState(() => _showClusters = selected);
                  _updateMarkers();
                },
              ),
              FilterChip(
                label: const Text('Popular Areas'),
                selected: _showPopularAreas,
                onSelected: (selected) {
                  setState(() => _showPopularAreas = selected);
                  _updateVisualizationLayers();
                },
              ),
              FilterChip(
                label: const Text('Service Hotspots'),
                selected: _showServiceHotspots,
                onSelected: (selected) {
                  setState(() => _showServiceHotspots = selected);
                  _updateVisualizationLayers();
                },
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
            'Search Radius',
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
            onChangeEnd: (value) {
              _loadMapData(); // Reload data with new radius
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