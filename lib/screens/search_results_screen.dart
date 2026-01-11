import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../core/navigation/navigation_helpers.dart';

class SearchResult {
  final String id;
  final String name;
  final String type; // 'salon' or 'freelancer'
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<String> services;
  final String distance;
  final String priceRange;
  final String availability;
  final String address;
  final bool isOpen;
  final bool isFavorite;

  SearchResult({
    required this.id,
    required this.name,
    required this.type,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.services,
    required this.distance,
    required this.priceRange,
    required this.availability,
    required this.address,
    this.isOpen = true,
    this.isFavorite = false,
  });
}

class SearchResultsScreen extends StatefulWidget {
  final String query;
  final String location;
  final Map<String, dynamic>? filters;
  final String? resultType; // 'services', 'products', or null (auto-detect)

  const SearchResultsScreen({
    super.key,
    required this.query,
    required this.location,
    this.filters,
    this.resultType,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late ScrollController _scrollController;

  bool _isLoading = false;
  bool _showMapView = false;
  String _selectedSort = 'Recommended';
  final Set<String> _activeFilters = {};
  List<SearchResult> _searchResults = [];
  int _totalResults = 0;
  int _currentPage = 1;
  bool _hasMoreResults = true;
  late String _currentResultType;

  final List<String> _sortOptions = [
    'Recommended',
    'Rating (High to Low)',
    'Distance (Nearest First)',
    'Price (Low to High)',
    'Availability (Earliest First)',
  ];

  final List<Map<String, dynamic>> _quickFilters = [
    {'key': 'price_1', 'label': '\$', 'type': 'price'},
    {'key': 'price_2', 'label': '\$\$', 'type': 'price'},
    {'key': 'price_3', 'label': '\$\$\$', 'type': 'price'},
    {'key': 'rating_4', 'label': '4+ ⭐', 'type': 'rating'},
    {'key': 'rating_45', 'label': '4.5+ ⭐', 'type': 'rating'},
    {'key': 'distance_1', 'label': '< 1km', 'type': 'distance'},
    {'key': 'distance_5', 'label': '< 5km', 'type': 'distance'},
    {'key': 'today', 'label': 'Today', 'type': 'availability'},
    {'key': 'week', 'label': 'This Week', 'type': 'availability'},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Determine result type based on widget parameters or context
    _currentResultType = widget.resultType ?? _determineResultType();
    
    _loadSearchResults();
  }

  String _determineResultType() {
    // Check if it's a category search and determine type
    final category = widget.filters?['category'];
    if (category != null) {
      // Product categories
      const productCategories = ['skincare', 'makeup', 'haircare', 'tools', 'fragrance'];
      if (productCategories.contains(category)) {
        return 'products';
      }
      // Service categories
      const serviceCategories = ['hair', 'nails', 'facial', 'massage', 'eyebrows', 'waxing'];
      if (serviceCategories.contains(category)) {
        return 'services';
      }
    }
    
    // Default to services if no clear indication
    return 'services';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreResults();
    }
  }

  Future<void> _loadSearchResults() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
      _currentPage = 1;
    });

    try {
      // Simulate API call with real filtering logic
      await Future.delayed(const Duration(milliseconds: 800));

      // Apply real filtering based on search query and filters
      final filteredResults = _applyFiltering(_generateAllMockResults());
      
      setState(() {
        _searchResults = filteredResults.take(10).toList(); // Paginate
        _totalResults = filteredResults.length;
        _isLoading = false;
        _hasMoreResults = filteredResults.length > 10;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _searchResults = [];
        _totalResults = 0;
      });
    }
  }

  Future<void> _loadMoreResults() async {
    if (_isLoading || !_hasMoreResults) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 800));

      // Get all filtered results and paginate
      final allFilteredResults = _applyFiltering(_generateAllMockResults());
      final startIndex = _currentPage * 10;
      final endIndex = (startIndex + 10).clamp(0, allFilteredResults.length);
      
      if (startIndex < allFilteredResults.length) {
        final moreResults = allFilteredResults.sublist(startIndex, endIndex);
        setState(() {
          _searchResults.addAll(moreResults);
          _currentPage++;
          _isLoading = false;
          _hasMoreResults = endIndex < allFilteredResults.length;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasMoreResults = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<SearchResult> _generateMockResults({int page = 1}) {
    final List<SearchResult> results = [];
    final baseIndex = (page - 1) * 10;

    for (int i = 0; i < 10 && (baseIndex + i) < _totalResults; i++) {
      final isFreelancer = (baseIndex + i) % 3 == 0;
      results.add(SearchResult(
        id: 'result_${baseIndex + i}',
        name: isFreelancer 
          ? _freelancerNames[i % _freelancerNames.length]
          : _salonNames[i % _salonNames.length],
        type: isFreelancer ? 'freelancer' : 'salon',
        rating: 4.0 + (i % 10) * 0.1,
        reviewCount: 50 + (i * 15),
        imageUrl: '',
        services: isFreelancer 
          ? _freelancerServices[i % _freelancerServices.length]
          : _salonServicesList[i % _salonServicesList.length],
        distance: '${0.5 + (i * 0.3)} km',
        priceRange: _priceRanges[i % _priceRanges.length],
        availability: _availabilities[i % _availabilities.length],
        address: _addresses[i % _addresses.length],
        isOpen: i % 4 != 3,
        isFavorite: i % 7 == 0,
      ));
    }
    return results;
  }

  // Generate comprehensive mock data for filtering
  List<SearchResult> _generateAllMockResults() {
    final List<SearchResult> allResults = [];
    
    // Generate a larger set of mock data for realistic filtering
    for (int i = 0; i < 50; i++) {
      final isFreelancer = i % 3 == 0;
      allResults.add(SearchResult(
        id: 'result_$i',
        name: isFreelancer 
          ? _freelancerNames[i % _freelancerNames.length]
          : _salonNames[i % _salonNames.length],
        type: isFreelancer ? 'freelancer' : 'salon',
        rating: 3.5 + (i % 15) * 0.1, // More varied ratings
        reviewCount: 20 + (i * 8),
        imageUrl: '',
        services: isFreelancer 
          ? _freelancerServices[i % _freelancerServices.length]
          : _salonServicesList[i % _salonServicesList.length],
        distance: '${0.2 + (i * 0.4)} km',
        priceRange: _priceRanges[i % _priceRanges.length],
        availability: _availabilities[i % _availabilities.length],
        address: _addresses[i % _addresses.length],
        isOpen: i % 5 != 4, // More realistic open/closed ratio
        isFavorite: i % 8 == 0,
      ));
    }
    return allResults;
  }

  // Real filtering logic based on search query and active filters
  List<SearchResult> _applyFiltering(List<SearchResult> allResults) {
    List<SearchResult> filtered = List.from(allResults);
    
    // Filter by search query if provided
    if (widget.query.isNotEmpty) {
      final query = widget.query.toLowerCase();
      filtered = filtered.where((result) {
        return result.name.toLowerCase().contains(query) ||
               result.services.any((service) => service.toLowerCase().contains(query)) ||
               result.address.toLowerCase().contains(query);
      }).toList();
    }
    
    // Filter by category if provided
    final category = widget.filters?['category'];
    if (category != null && category != 'all') {
      filtered = filtered.where((result) {
        return result.services.any((service) => 
          service.toLowerCase().contains(category.toLowerCase()));
      }).toList();
    }
    
    // Apply active filters
    for (final filterKey in _activeFilters) {
      if (filterKey.startsWith('price_')) {
        final priceLevel = filterKey.split('_')[1];
        filtered = filtered.where((result) {
          return result.priceRange.length == int.parse(priceLevel);
        }).toList();
      } else if (filterKey.startsWith('rating_')) {
        final minRating = double.tryParse(filterKey.split('_')[1]) ?? 0.0;
        filtered = filtered.where((result) {
          return result.rating >= minRating;
        }).toList();
      } else if (filterKey.startsWith('distance_')) {
        final maxDistance = filterKey.split('_')[1];
        filtered = filtered.where((result) {
          final distance = double.tryParse(result.distance.split(' ')[0]) ?? 999.0;
          if (maxDistance == '1') return distance <= 1.0;
          if (maxDistance == '5') return distance <= 5.0;
          return true;
        }).toList();
      } else if (filterKey == 'today') {
        filtered = filtered.where((result) {
          return result.availability.toLowerCase().contains('today');
        }).toList();
      } else if (filterKey == 'week') {
        filtered = filtered.where((result) {
          return result.availability.toLowerCase().contains('week') ||
                 result.availability.toLowerCase().contains('today') ||
                 result.availability.toLowerCase().contains('tomorrow');
        }).toList();
      }
    }
    
    // Apply sorting
    switch (_selectedSort) {
      case 'Rating (High to Low)':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Distance (Nearest First)':
        filtered.sort((a, b) {
          final distanceA = double.tryParse(a.distance.split(' ')[0]) ?? 999.0;
          final distanceB = double.tryParse(b.distance.split(' ')[0]) ?? 999.0;
          return distanceA.compareTo(distanceB);
        });
        break;
      case 'Price (Low to High)':
        filtered.sort((a, b) => a.priceRange.length.compareTo(b.priceRange.length));
        break;
      case 'Availability (Earliest First)':
        // Simple availability sorting - today comes first
        filtered.sort((a, b) {
          final aToday = a.availability.toLowerCase().contains('today');
          final bToday = b.availability.toLowerCase().contains('today');
          if (aToday && !bToday) return -1;
          if (!aToday && bToday) return 1;
          return 0;
        });
        break;
      default: // Recommended
        // Sort by a combination of rating and reviews for "recommended"
        filtered.sort((a, b) {
          final scoreA = a.rating * (1 + a.reviewCount / 1000);
          final scoreB = b.rating * (1 + b.reviewCount / 1000);
          return scoreB.compareTo(scoreA);
        });
        break;
    }
    
    return filtered;
  }

  void _toggleFilter(String filterKey) {
    setState(() {
      if (_activeFilters.contains(filterKey)) {
        _activeFilters.remove(filterKey);
      } else {
        _activeFilters.add(filterKey);
      }
    });
    _loadSearchResults(); // Refresh results with new filters
  }

  void _clearAllFilters() {
    setState(() {
      _activeFilters.clear();
    });
    _loadSearchResults();
  }

  void _showSortOptions() {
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
                    'Sort by',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => context.safeGoBack(),
                  ),
                ],
              ),
            ),
            ..._sortOptions.map((option) => ListTile(
              title: Text(option),
              trailing: _selectedSort == option 
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
              onTap: () {
                setState(() {
                  _selectedSort = option;
                });
                Navigator.pop(context);
                _loadSearchResults();
              },
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
              ),
              child: Row(
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _clearAllFilters,
                    child: const Text('Clear All'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => context.safeGoBack(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFilterSection('Service Type', [
                      'Hair Services',
                      'Nail Services',
                      'Facial Services',
                      'Massage',
                      'Makeup',
                      'Eyebrow & Lashes',
                    ]),
                    const SizedBox(height: 24),
                    _buildFilterSection('Price Range', [
                      'Under \$50',
                      '\$50 - \$100',
                      '\$100 - \$200',
                      'Over \$200',
                    ]),
                    const SizedBox(height: 24),
                    _buildRatingFilter(),
                    const SizedBox(height: 24),
                    _buildDistanceFilter(),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadSearchResults();
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(String title, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = _activeFilters.contains(option.toLowerCase());
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (selected) {
                _toggleFilter(option.toLowerCase());
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRatingFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Minimum Rating',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [3.0, 3.5, 4.0, 4.5, 5.0].map((rating) {
            final isSelected = _activeFilters.contains('rating_$rating');
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$rating'),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    _toggleFilter('rating_$rating');
                  },
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  checkmarkColor: AppColors.primary,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDistanceFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Distance',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['1 km', '5 km', '10 km', '20 km', 'Any distance'].map((distance) {
            final isSelected = _activeFilters.contains('distance_$distance');
            return FilterChip(
              label: Text(distance),
              selected: isSelected,
              onSelected: (selected) {
                _toggleFilter('distance_$distance');
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // App bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => context.safeGoBack(fallbackRoute: '/customer-home'),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentResultType == 'products' 
                                  ? 'Products for "${widget.query}"'
                                  : 'Services for "${widget.query}"',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.white70,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'in ${widget.location}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _showMapView ? Icons.list : Icons.map,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              _showMapView = !_showMapView;
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.tune, color: Colors.white),
                          onPressed: _showAdvancedFilters,
                        ),
                      ],
                    ),
                  ),
                  // Results count and sort
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isLoading && _searchResults.isEmpty
                              ? 'Searching...'
                              : '$_totalResults results found',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: _showSortOptions,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.sort,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _selectedSort,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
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
              ),
            ),
          ),

          // Filter chips
          if (_quickFilters.isNotEmpty)
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _quickFilters.length + 1, // +1 for clear all button
                      itemBuilder: (context, index) {
                        if (index == 0 && _activeFilters.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text('Clear All (${_activeFilters.length})'),
                              onSelected: (_) => _clearAllFilters(),
                              backgroundColor: AppColors.error.withValues(alpha: 0.1),
                              selectedColor: AppColors.error.withValues(alpha: 0.2),
                              side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
                              labelStyle: const TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        
                        final filterIndex = _activeFilters.isNotEmpty ? index - 1 : index;
                        if (filterIndex >= _quickFilters.length) return const SizedBox();
                        
                        final filter = _quickFilters[filterIndex];
                        final isActive = _activeFilters.contains(filter['key']);
                        
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter['label']),
                            selected: isActive,
                            onSelected: (_) => _toggleFilter(filter['key']),
                            selectedColor: AppColors.primary.withValues(alpha: 0.2),
                            checkmarkColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isActive ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    height: 1,
                    color: Colors.grey[200],
                  ),
                ],
              ),
            ),

          // Results content
          Expanded(
            child: _showMapView ? _buildMapView() : _buildListView(),
          ),
        ],
      ),
    );
  }

  Widget _buildListView() {
    if (_isLoading && _searchResults.isEmpty) {
      return _buildLoadingState();
    }

    if (_searchResults.isEmpty && !_isLoading) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadSearchResults,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _searchResults.length + (_hasMoreResults ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _searchResults.length) {
            return _buildLoadingCard();
          }

          final result = _searchResults[index];
          return SearchResultCard(
            result: result,
            resultType: _currentResultType,
            onTap: () => _navigateToDetail(result),
            onFavoriteToggle: () => _toggleFavorite(result),
            onBookNow: () => _bookNow(result),
          );
        },
      ),
    );
  }

  Widget _buildMapView() {
    return Container(
      color: Colors.grey[100],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Map View',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Google Maps integration will appear here',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) => _buildSkeletonCard(),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 14,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No results found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We couldn\'t find any services matching "${widget.query}" in ${widget.location}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _clearAllFilters,
              icon: const Icon(Icons.refresh),
              label: const Text('Clear Filters & Try Again'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetail(SearchResult result) {
    context.go('/salon/${result.id}');
  }

  void _toggleFavorite(SearchResult result) {
    setState(() {
      // Toggle favorite status
      final index = _searchResults.indexWhere((r) => r.id == result.id);
      if (index != -1) {
        _searchResults[index] = SearchResult(
          id: result.id,
          name: result.name,
          type: result.type,
          rating: result.rating,
          reviewCount: result.reviewCount,
          imageUrl: result.imageUrl,
          services: result.services,
          distance: result.distance,
          priceRange: result.priceRange,
          availability: result.availability,
          address: result.address,
          isOpen: result.isOpen,
          isFavorite: !result.isFavorite,
        );
      }
    });
  }

  void _bookNow(SearchResult result) {
    if (_currentResultType == 'products') {
      // For products, navigate to product detail page
      context.go('/product/${result.id}');
    } else {
      // For services, navigate to salon details which has booking functionality
      context.go('/salon/${result.id}');
    }
  }

  // Mock data
  final List<String> _salonNames = [
    'Gorczany, Donnelly and Homenick',
    'Jacobson Inc Salon', 
    'Elite Beauty Lounge',
    'Beauty Haven Spa',
    'Glamour Studio',
    'Style Sanctuary',
    'The Beauty Box',
    'Radiance Salon',
    'Luxe Beauty Bar',
    'Serenity Spa & Salon',
  ];

  final List<String> _freelancerNames = [
    'Ellie Hyatt',
    'Danila Smith',
    'Emma Johnson',
    'Sophia Williams',
    'Isabella Brown',
    'Olivia Davis',
    'Ava Miller',
    'Mia Wilson',
    'Charlotte Moore',
    'Amelia Taylor',
  ];

  final List<List<String>> _salonServicesList = [
    ['Hair Cut', 'Hair Color', 'Styling'],
    ['Manicure', 'Pedicure', 'Gel Nails'],
    ['Facial', 'Massage', 'Skincare'],
    ['Eyebrows', 'Eyelashes', 'Tinting'],
    ['Makeup', 'Hair Styling', 'Special Events'],
  ];

  final List<List<String>> _freelancerServices = [
    ['Mobile Hair Styling', 'Special Events'],
    ['Home Manicure', 'Nail Art'],
    ['Makeup Artist', 'Bridal Makeup'],
    ['Eyebrow Specialist', 'Microblading'],
    ['Mobile Massage', 'Relaxation'],
  ];

  final List<String> _priceRanges = [
    '\$\$',
    '\$\$\$',
    '\$',
    '\$\$',
    '\$\$\$',
  ];

  final List<String> _availabilities = [
    'Today 2:00 PM',
    'Tomorrow 10:00 AM',
    'Today 4:30 PM',
    'Next Week',
    'This Weekend',
  ];

  final List<String> _addresses = [
    '973 Hodkiewicz Bridge Suite 302',
    '123 Main Street, Downtown',
    '456 Oak Avenue, City Center',
    '789 Pine Street, Uptown',
    '321 Elm Boulevard, Westside',
  ];
}

class SearchResultCard extends StatelessWidget {
  final SearchResult result;
  final String resultType;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onBookNow;

  const SearchResultCard({
    super.key,
    required this.result,
    required this.resultType,
    required this.onTap,
    required this.onFavoriteToggle,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.1),
                      AppColors.secondary.withValues(alpha: 0.1),
                    ],
                  ),
                ),
                child: result.imageUrl.isEmpty
                    ? Icon(
                        result.type == 'salon' ? Icons.store : Icons.person,
                        size: 40,
                        color: AppColors.primary.withValues(alpha: 0.6),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          result.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            result.type == 'salon' ? Icons.store : Icons.person,
                            size: 40,
                            color: AppColors.primary.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name and status
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            result.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (result.isOpen)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'OPEN',
                              style: TextStyle(
                                color: AppColors.success,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Services
                    Text(
                      result.services.join(' • '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Rating and distance
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          result.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${result.reviewCount})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          result.distance,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Price and availability
                    Row(
                      children: [
                        Text(
                          result.priceRange,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.access_time,
                          size: 12,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            result.availability,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              Column(
                children: [
                  IconButton(
                    icon: Icon(
                      result.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: result.isFavorite ? AppColors.secondary : AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: onFavoriteToggle,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: onBookNow,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(80, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    child: Text(resultType == 'products' ? 'Add to Cart' : 'Book'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}