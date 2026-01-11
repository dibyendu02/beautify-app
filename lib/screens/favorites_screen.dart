import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../models/product.dart';
import '../models/salon.dart';
import '../core/navigation/navigation_helpers.dart';

class FavoriteItem {
  final String id;
  final String name;
  final String type; // 'product', 'salon', 'service'
  final String imageUrl;
  final double? rating;
  final int? reviewCount;
  final double? price;
  final String? brand;
  final String? location;
  final DateTime addedAt;

  const FavoriteItem({
    required this.id,
    required this.name,
    required this.type,
    required this.imageUrl,
    this.rating,
    this.reviewCount,
    this.price,
    this.brand,
    this.location,
    required this.addedAt,
  });
}

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  List<FavoriteItem> _allFavorites = [];
  List<FavoriteItem> _filteredFavorites = [];
  String _currentFilter = 'all';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadFavorites();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    switch (_tabController.index) {
      case 0:
        _currentFilter = 'all';
        break;
      case 1:
        _currentFilter = 'product';
        break;
      case 2:
        _currentFilter = 'salon';
        break;
      case 3:
        _currentFilter = 'service';
        break;
    }
    _filterFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);

    // Simulate API call with sample data
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _allFavorites = _generateSampleFavorites();
      _filteredFavorites = _allFavorites;
      _isLoading = false;
    });
  }

  void _filterFavorites() {
    setState(() {
      if (_currentFilter == 'all') {
        _filteredFavorites = _allFavorites;
      } else {
        _filteredFavorites = _allFavorites
            .where((item) => item.type == _currentFilter)
            .toList();
      }
    });
  }

  List<FavoriteItem> _generateSampleFavorites() {
    return [
      FavoriteItem(
        id: '1',
        name: 'Vitamin C Brightening Serum',
        type: 'product',
        imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=400',
        rating: 4.8,
        reviewCount: 342,
        price: 45.99,
        brand: 'GlowSkin',
        addedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      FavoriteItem(
        id: '2',
        name: 'Luxe Beauty Spa',
        type: 'salon',
        imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400',
        rating: 4.9,
        reviewCount: 156,
        location: '123 Beauty Boulevard',
        addedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      FavoriteItem(
        id: '3',
        name: 'Hydrating Facial Treatment',
        type: 'service',
        imageUrl: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=400',
        rating: 4.7,
        reviewCount: 89,
        price: 85.0,
        location: 'Elite Beauty Studio',
        addedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      FavoriteItem(
        id: '4',
        name: 'Retinol Night Cream',
        type: 'product',
        imageUrl: 'https://images.unsplash.com/photo-1556228578-dd362cca0ef0?w=400',
        rating: 4.6,
        reviewCount: 287,
        price: 39.99,
        brand: 'Paula\'s Choice',
        addedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      FavoriteItem(
        id: '5',
        name: 'Hair Color & Styling',
        type: 'service',
        imageUrl: 'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=400',
        rating: 4.8,
        reviewCount: 124,
        price: 120.0,
        location: 'Glamour Studio',
        addedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      FavoriteItem(
        id: '6',
        name: 'Elite Hair Studio',
        type: 'salon',
        imageUrl: 'https://images.unsplash.com/photo-1633681926022-84c23e8cb2d6?w=400',
        rating: 4.7,
        reviewCount: 93,
        location: '456 Style Street',
        addedAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
    ];
  }

  void _removeFavorite(String itemId) {
    setState(() {
      _allFavorites.removeWhere((item) => item.id == itemId);
      _filterFavorites();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Removed from favorites'),
        backgroundColor: AppColors.error,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            // In a real app, restore the item
            _loadFavorites();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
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
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildTabBar(),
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
                    child: _buildFavoritesList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.safeGoBack(fallbackRoute: '/profile'),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.favorite,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Favorites',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${_allFavorites.length} saved items',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              // TODO: Implement search functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Search favorites coming soon!'),
                  backgroundColor: AppColors.info,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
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
          Tab(text: 'All'),
          Tab(text: 'Products'),
          Tab(text: 'Salons'),
          Tab(text: 'Services'),
        ],
      ),
    );
  }

  Widget _buildFavoritesList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_filteredFavorites.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadFavorites,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _filteredFavorites.length,
        itemBuilder: (context, index) {
          final item = _filteredFavorites[index];
          return FavoriteItemCard(
            item: item,
            onTap: () => _navigateToItem(item),
            onRemove: () => _removeFavorite(item.id),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    String title, message, buttonText;
    IconData icon;

    switch (_currentFilter) {
      case 'product':
        title = 'No Favorite Products';
        message = 'Products you love will appear here for easy access.';
        buttonText = 'Browse Products';
        icon = Icons.shopping_bag_outlined;
        break;
      case 'salon':
        title = 'No Favorite Salons';
        message = 'Salons you love will appear here for quick booking.';
        buttonText = 'Find Salons';
        icon = Icons.store_outlined;
        break;
      case 'service':
        title = 'No Favorite Services';
        message = 'Services you love will appear here for easy rebooking.';
        buttonText = 'Browse Services';
        icon = Icons.spa_outlined;
        break;
      default:
        title = 'No Favorites Yet';
        message = 'Start adding your favorite products, salons, and services to see them here.';
        buttonText = 'Start Exploring';
        icon = Icons.favorite_border;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                context.go('/customer-home');
              },
              icon: Icon(icon),
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToItem(FavoriteItem item) {
    switch (item.type) {
      case 'product':
        context.go('/product/${item.id}');
        break;
      case 'salon':
        context.go('/salon/${item.id}');
        break;
      case 'service':
        // Navigate to salon offering this service
        context.go('/salon/${item.id}');
        break;
    }
  }
}

class FavoriteItemCard extends StatelessWidget {
  final FavoriteItem item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const FavoriteItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  String _getTypeLabel(String type) {
    switch (type) {
      case 'product':
        return 'Product';
      case 'salon':
        return 'Salon';
      case 'service':
        return 'Service';
      default:
        return type;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'product':
        return AppColors.success;
      case 'salon':
        return AppColors.primary;
      case 'service':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatAddedDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Added today';
    } else if (difference == 1) {
      return 'Added yesterday';
    } else if (difference < 7) {
      return 'Added $difference days ago';
    } else {
      return 'Added ${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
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
                  color: AppColors.lightGrey,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: item.imageUrl.isNotEmpty
                      ? Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    _getTypeColor(item.type).withValues(alpha: 0.3),
                                    _getTypeColor(item.type).withValues(alpha: 0.1),
                                  ],
                                ),
                              ),
                              child: Icon(
                                _getTypeIcon(item.type),
                                size: 40,
                                color: _getTypeColor(item.type),
                              ),
                            );
                          },
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _getTypeColor(item.type).withValues(alpha: 0.3),
                                _getTypeColor(item.type).withValues(alpha: 0.1),
                              ],
                            ),
                          ),
                          child: Icon(
                            _getTypeIcon(item.type),
                            size: 40,
                            color: _getTypeColor(item.type),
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
                    // Type badge and name
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getTypeColor(item.type).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getTypeLabel(item.type),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: _getTypeColor(item.type),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(
                            Icons.favorite,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                          onPressed: onRemove,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      item.name,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 4),
                    
                    if (item.brand != null)
                      Text(
                        item.brand!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                    else if (item.location != null)
                      Text(
                        item.location!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    
                    const SizedBox(height: 8),
                    
                    // Rating and price
                    Row(
                      children: [
                        if (item.rating != null) ...[
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            item.rating!.toStringAsFixed(1),
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (item.reviewCount != null) ...[
                            const SizedBox(width: 4),
                            Text(
                              '(${item.reviewCount})',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                        const Spacer(),
                        if (item.price != null)
                          Text(
                            '\$${item.price!.toStringAsFixed(2)}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      _formatAddedDate(item.addedAt),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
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

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'product':
        return Icons.shopping_bag;
      case 'salon':
        return Icons.store;
      case 'service':
        return Icons.spa;
      default:
        return Icons.favorite;
    }
  }
}