import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/location_api_service.dart';
import '../models/salon.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../screens/salon_detail_screen.dart';
import '../screens/enhanced_map_screen.dart';

class LocationServiceDiscovery extends StatefulWidget {
  const LocationServiceDiscovery({super.key});

  @override
  State<LocationServiceDiscovery> createState() => _LocationServiceDiscoveryState();
}

class _LocationServiceDiscoveryState extends State<LocationServiceDiscovery>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  
  @override
  bool get wantKeepAlive => true;

  late LocationService _locationService;
  late TabController _tabController;
  late AnimationController _loadingAnimationController;
  
  Position? _currentPosition;
  List<SalonDetail> _nearbySalons = [];
  List<PopularArea> _popularAreas = [];
  List<ServiceHotspot> _serviceHotspots = [];
  List<LocationSearchResult> _searchResults = [];
  
  bool _isLoading = false;
  bool _isSearching = false;
  String _selectedCategory = 'All';
  double _searchRadius = 10.0;
  int _currentTabIndex = 0;
  
  final TextEditingController _searchController = TextEditingController();
  
  final List<String> _categories = [
    'All',
    'Hair Salon',
    'Nail Salon',
    'Spa',
    'Beauty Clinic',
    'Barbershop',
  ];
  
  final List<String> _quickServices = [
    'Hair Cut',
    'Hair Color',
    'Manicure',
    'Pedicure',
    'Facial',
    'Massage',
    'Makeup',
    'Eyebrows',
  ];

  @override
  void initState() {
    super.initState();
    LocationApiService.initialize();
    _locationService = LocationService();
    _tabController = TabController(length: 4, vsync: this);
    _loadingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _currentTabIndex = _tabController.index;
        });
        _loadTabData(_tabController.index);
      }
    });
    
    _initializeLocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loadingAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    try {
      Position? position = await _locationService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() {
          _currentPosition = position;
        });
        _loadInitialData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadNearbySalons(),
      _loadPopularAreas(),
    ]);
  }

  Future<void> _loadTabData(int tabIndex) async {
    switch (tabIndex) {
      case 0:
        await _loadNearbySalons();
        break;
      case 1:
        await _loadServiceHotspots();
        break;
      case 2:
        await _loadPopularAreas();
        break;
      case 3:
        if (_searchController.text.isNotEmpty) {
          await _performSearch(_searchController.text);
        }
        break;
    }
  }

  Future<void> _loadNearbySalons() async {
    if (_currentPosition == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final response = await LocationApiService.getNearbyMerchants(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radius: _searchRadius,
        category: _selectedCategory != 'All' ? _selectedCategory : null,
        limit: 20,
      );
      
      if (response != null && mounted) {
        setState(() {
          _nearbySalons = response.merchants;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load nearby salons: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadServiceHotspots() async {
    if (_currentPosition == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final mapData = await LocationApiService.getMapData(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radius: _searchRadius * 2, // Wider radius for hotspots
      );
      
      if (mapData != null && mounted) {
        setState(() {
          _serviceHotspots = mapData.hotspots;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load service hotspots: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadPopularAreas() async {
    if (_currentPosition == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      // For now, we'll use a default city. In production, this would be determined from the user's location
      final areas = await LocationApiService.getPopularAreas('tallinn');
      
      if (areas != null && mounted) {
        setState(() {
          _popularAreas = areas;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load popular areas: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performSearch(String query) async {
    if (_currentPosition == null || query.trim().isEmpty) return;
    
    setState(() => _isSearching = true);
    
    try {
      final results = await LocationApiService.searchLocations(
        query: query,
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radius: _searchRadius * 3, // Wider radius for search
        limit: 15,
      );
      
      if (results != null && mounted) {
        setState(() {
          _searchResults = results;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Search failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _onQuickServiceTap(String service) {
    _searchController.text = service;
    _tabController.animateTo(3);
    _performSearch(service);
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
    if (_currentTabIndex == 0) {
      _loadNearbySalons();
    }
  }

  void _onRadiusChanged(double radius) {
    setState(() {
      _searchRadius = radius;
    });
    _loadTabData(_currentTabIndex);
  }

  void _navigateToSalon(String salonId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SalonDetailScreen(salonId: salonId),
      ),
    );
  }

  void _navigateToMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EnhancedMapScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Column(
      children: [
        // Header with location and map button
        _buildHeader(),
        
        // Category filter
        _buildCategoryFilter(),
        
        // Quick service buttons
        _buildQuickServiceButtons(),
        
        // Radius selector
        _buildRadiusSelector(),
        
        // Tab bar
        _buildTabBar(),
        
        // Tab content
        Expanded(
          child: _buildTabContent(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _currentPosition != null
                  ? 'Services near you'
                  : 'Getting your location...',
              style: AppTextStyles.h6.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: _navigateToMap,
            icon: const Icon(
              Icons.map_outlined,
              color: AppColors.primary,
            ),
            tooltip: 'View on Map',
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) => _onCategoryChanged(category),
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
              backgroundColor: Colors.grey[100],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickServiceButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Service Search',
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickServices.map((service) {
              return GestureDetector(
                onTap: () => _onQuickServiceTap(service),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        service,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRadiusSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Search Radius',
                style: AppTextStyles.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${_searchRadius.toInt()}km',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Slider(
            value: _searchRadius,
            min: 1.0,
            max: 50.0,
            divisions: 49,
            onChanged: _onRadiusChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: Colors.grey,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        tabs: const [
          Tab(
            icon: Icon(Icons.store),
            text: 'Nearby',
          ),
          Tab(
            icon: Icon(Icons.whatshot),
            text: 'Hotspots',
          ),
          Tab(
            icon: Icon(Icons.area_chart),
            text: 'Areas',
          ),
          Tab(
            icon: Icon(Icons.search),
            text: 'Search',
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildNearbyTab(),
        _buildHotspotsTab(),
        _buildAreasTab(),
        _buildSearchTab(),
      ],
    );
  }

  Widget _buildNearbyTab() {
    if (_isLoading) {
      return _buildLoadingWidget();
    }
    
    if (_nearbySalons.isEmpty) {
      return _buildEmptyWidget(
        'No salons found nearby',
        'Try increasing the search radius or changing the category.',
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _nearbySalons.length,
      itemBuilder: (context, index) {
        final salon = _nearbySalons[index];
        return _buildSalonCard(salon);
      },
    );
  }

  Widget _buildHotspotsTab() {
    if (_isLoading) {
      return _buildLoadingWidget();
    }
    
    if (_serviceHotspots.isEmpty) {
      return _buildEmptyWidget(
        'No service hotspots found',
        'Service hotspots show areas with high concentrations of specific services.',
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _serviceHotspots.length,
      itemBuilder: (context, index) {
        final hotspot = _serviceHotspots[index];
        return _buildHotspotCard(hotspot);
      },
    );
  }

  Widget _buildAreasTab() {
    if (_isLoading) {
      return _buildLoadingWidget();
    }
    
    if (_popularAreas.isEmpty) {
      return _buildEmptyWidget(
        'No popular areas found',
        'Popular areas show neighborhoods with many beauty services.',
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _popularAreas.length,
      itemBuilder: (context, index) {
        final area = _popularAreas[index];
        return _buildAreaCard(area);
      },
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        // Search input
        Container(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search for services, salons, or areas...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _isSearching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            onSubmitted: _performSearch,
          ),
        ),
        
        // Search results
        Expanded(
          child: _buildSearchResults(),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return _buildLoadingWidget();
    }
    
    if (_searchController.text.isEmpty) {
      return _buildEmptyWidget(
        'Start searching',
        'Enter a service, salon name, or area to search for nearby options.',
      );
    }
    
    if (_searchResults.isEmpty) {
      return _buildEmptyWidget(
        'No results found',
        'Try adjusting your search terms or increasing the search radius.',
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        return _buildSearchResultCard(result);
      },
    );
  }

  Widget _buildSalonCard(SalonDetail salon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _navigateToSalon(salon.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.store,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          salon.name,
                          style: AppTextStyles.h6.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${salon.rating} (${salon.reviewCount} reviews)',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _locationService.formatDistance(salon.distance),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                salon.description,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: salon.services.take(3).map((service) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHotspotCard(ServiceHotspot hotspot) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.whatshot,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${hotspot.service} Hotspot',
                        style: AppTextStyles.h6.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${hotspot.merchantCount} providers • ${hotspot.averageRating.toStringAsFixed(1)} ⭐ avg',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'This area has a high concentration of ${hotspot.service.toLowerCase()} services with excellent ratings.',
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAreaCard(PopularArea area) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.area_chart,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area.name,
                        style: AppTextStyles.h6.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${area.merchantCount} salons • ${area.averageRating.toStringAsFixed(1)} ⭐ avg',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              area.description,
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(LocationSearchResult result) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getSearchResultIcon(result.type),
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(result.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.description),
            if (result.distance != null)
              Text(
                _locationService.formatDistance(result.distance! * 1000),
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          // Navigate to location or show on map
          // For now, we'll navigate to the map
          _navigateToMap();
        },
      ),
    );
  }

  IconData _getSearchResultIcon(String type) {
    switch (type.toLowerCase()) {
      case 'salon':
      case 'beauty_salon':
        return Icons.store;
      case 'service':
        return Icons.room_service;
      case 'area':
      case 'neighborhood':
        return Icons.location_city;
      default:
        return Icons.place;
    }
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotationTransition(
            turns: _loadingAnimationController,
            child: Icon(
              Icons.location_searching,
              size: 48,
              color: AppColors.primary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Finding nearby services...',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTextStyles.h6.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}