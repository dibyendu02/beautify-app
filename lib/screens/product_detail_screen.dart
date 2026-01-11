import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import '../models/product_detail.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/product_card.dart';
import '../services/stock_images_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final Product? product;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;
  
  int _currentImageIndex = 0;
  int _quantity = 1;
  bool _isFavorite = false;
  bool _isAddingToCart = false;
  
  // Mock data - in real app this would come from API
  late ProductDetail _productDetail;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initializeProductDetail();
  }

  void _initializeProductDetail() {
    // Mock data - replace with actual API call
    _productDetail = ProductDetail.fromProduct(
      widget.product ?? const Product(
        id: '1',
        name: 'Advanced Hydrating Serum',
        brand: 'Glow Beauty',
        price: 89.99,
        originalPrice: 119.99,
        imageUrl: 'https://images.unsplash.com/photo-1556228578-8c89e6adf883?w=400',
        rating: 4.7,
        reviewCount: 324,
        category: 'skincare',
        inStock: true,
        isFavorite: false,
        description: 'A powerful hydrating serum that delivers intense moisture to your skin.',
        tags: ['hydrating', 'anti-aging', 'vitamin-c'],
      ),
      images: [
        'https://images.unsplash.com/photo-1556228578-8c89e6adf883?w=400',
        'https://images.unsplash.com/photo-1570194065650-d99fb4bedf0b?w=400',
        'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=400',
        'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400',
      ],
      fullDescription: 'Transform your skincare routine with our Advanced Hydrating Serum. Formulated with premium ingredients including hyaluronic acid, vitamin C, and botanical extracts, this serum provides deep hydration while promoting a radiant, youthful complexion.',
      features: [
        'Deep hydration for up to 24 hours',
        'Reduces fine lines and wrinkles',
        'Brightens and evens skin tone',
        'Lightweight, fast-absorbing formula',
        'Suitable for all skin types',
      ],
      ingredients: [
        'Hyaluronic Acid',
        'Vitamin C',
        'Niacinamide',
        'Botanical Extracts',
        'Peptides',
      ],
      usage: 'Apply 2-3 drops to clean skin morning and evening. Gently pat into skin until fully absorbed. Follow with moisturizer.',
      reviews: _getMockReviews(),
      stockQuantity: 15,
      variants: [],
      relatedProducts: _getMockRelatedProducts(),
      sku: 'GB-AHS-001',
      size: '30ml',
      volume: '1 fl oz',
    );
    
    _isFavorite = _productDetail.isFavorite;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildSliverAppBar(),
          _buildImageGallery(),
          _buildProductInfo(),
          _buildTabContent(),
          _buildRelatedProducts(),
        ],
      ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppColors.secondary : AppColors.textPrimary,
              size: 20,
            ),
          ),
          onPressed: _toggleFavorite,
        ),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.share,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
          onPressed: _shareProduct,
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildImageGallery() {
    return SliverToBoxAdapter(
      child: Container(
        height: 350,
        color: Colors.grey[50],
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentImageIndex = index;
                });
              },
              itemCount: _productDetail.allImages.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _showImageZoom(index),
                  child: InteractiveViewer(
                    maxScale: 3.0,
                    child: Image.network(
                      StockImagesService.getProductImage(index),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[100],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[100],
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 60,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
            
            // Image indicators
            if (_productDetail.allImages.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _productDetail.allImages.asMap().entries.map((entry) {
                    return Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentImageIndex == entry.key
                            ? AppColors.primary
                            : Colors.white.withValues(alpha: 0.5),
                      ),
                    );
                  }).toList(),
                ),
              ),
            
            // Discount badge
            if (_productDetail.hasDiscount)
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _productDetail.discount ?? '${_productDetail.discountPercentage.toInt()}% OFF',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfo() {
    return SliverToBoxAdapter(
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand name
            Text(
              _productDetail.brand,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            
            // Product name
            Text(
              _productDetail.name,
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            // Rating and reviews
            Row(
              children: [
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < _productDetail.rating.floor()
                          ? Icons.star
                          : index == _productDetail.rating.floor() && 
                            _productDetail.rating % 1 != 0
                              ? Icons.star_half
                              : Icons.star_border,
                      size: 18,
                      color: Colors.amber,
                    );
                  }),
                ),
                const SizedBox(width: 8),
                Text(
                  _productDetail.rating.toString(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${_productDetail.reviewCount} reviews)',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Price
            Row(
              children: [
                if (_productDetail.hasDiscount) ...[
                  Text(
                    '\$${_productDetail.originalPrice!.toStringAsFixed(2)}',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  '\$${_productDetail.price.toStringAsFixed(2)}',
                  style: AppTextStyles.h4.copyWith(
                    color: _productDetail.hasDiscount 
                        ? AppColors.secondary 
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Stock status
            Row(
              children: [
                Icon(
                  _productDetail.inStock ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color: _productDetail.inStock ? AppColors.success : AppColors.error,
                ),
                const SizedBox(width: 4),
                Text(
                  _productDetail.inStock 
                      ? 'In Stock (${_productDetail.stockQuantity} available)'
                      : 'Out of Stock',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: _productDetail.inStock ? AppColors.success : AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Product details
            if (_productDetail.size.isNotEmpty || _productDetail.sku.isNotEmpty) ...[
              Row(
                children: [
                  if (_productDetail.size.isNotEmpty) ...[
                    Text(
                      'Size: ${_productDetail.size}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_productDetail.volume.isNotEmpty) ...[
                      Text(
                        ' (${_productDetail.volume})',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                  if (_productDetail.sku.isNotEmpty) ...[
                    const SizedBox(width: 16),
                    Text(
                      'SKU: ${_productDetail.sku}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
            ],
            
            // Short description
            Text(
              _productDetail.description,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return SliverToBoxAdapter(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Tab bar
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.border),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                labelStyle: AppTextStyles.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'Details'),
                  Tab(text: 'Reviews'),
                  Tab(text: 'Ingredients'),
                ],
              ),
            ),
            
            // Tab content
            SizedBox(
              height: 400,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDetailsTab(),
                  _buildReviewsTab(),
                  _buildIngredientsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Description',
            style: AppTextStyles.h6.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _productDetail.fullDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          
          if (_productDetail.features.isNotEmpty) ...[
            Text(
              'Key Features',
              style: AppTextStyles.h6.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...(_productDetail.features.map((feature) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ))),
            const SizedBox(height: 20),
          ],
          
          if (_productDetail.usage.isNotEmpty) ...[
            Text(
              'How to Use',
              style: AppTextStyles.h6.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _productDetail.usage,
              style: AppTextStyles.bodyMedium.copyWith(
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall rating
          _buildRatingOverview(),
          const SizedBox(height: 20),
          
          // Reviews list
          Text(
            'Customer Reviews',
            style: AppTextStyles.h6.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          ...(_productDetail.reviews.take(3).map((review) => _buildReviewCard(review))),
          
          if (_productDetail.reviews.length > 3) ...[
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () {
                  // Navigate to all reviews screen
                },
                child: Text(
                  'View All ${_productDetail.reviews.length} Reviews',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ingredients',
            style: AppTextStyles.h6.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          if (_productDetail.ingredients.isNotEmpty) ...[
            ...(_productDetail.ingredients.map((ingredient) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ingredient,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ))),
          ] else ...[
            Text(
              'No ingredient information available.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingOverview() {
    final distribution = _productDetail.ratingDistribution;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Overall rating
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Text(
                  _productDetail.rating.toString(),
                  style: AppTextStyles.h2.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      index < _productDetail.rating.floor()
                          ? Icons.star
                          : Icons.star_border,
                      size: 16,
                      color: Colors.amber,
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_productDetail.reviewCount} reviews',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Rating distribution
          Expanded(
            flex: 3,
            child: Column(
              children: [5, 4, 3, 2, 1].map((rating) {
                final count = distribution[rating.toDouble()] ?? 0;
                final percentage = _productDetail.reviewCount > 0 
                    ? count / _productDetail.reviewCount 
                    : 0.0;
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '$rating',
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.star,
                        size: 12,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: percentage,
                          backgroundColor: Colors.grey[300],
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 20,
                        child: Text(
                          '$count',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ProductReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                    StockImagesService.getProfileImage(review.id.hashCode),
                ),
                child: review.userAvatar.isEmpty
                    ? Text(
                        review.userName.isNotEmpty 
                            ? review.userName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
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
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (review.isVerifiedPurchase) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Verified',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < review.rating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              size: 14,
                              color: Colors.amber,
                            );
                          }),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(review.createdAt),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            style: AppTextStyles.bodyMedium.copyWith(
              height: 1.5,
            ),
          ),
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: review.images.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 60,
                    height: 60,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(StockImagesService.getProductImage(index)),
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

  Widget _buildRelatedProducts() {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.background,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You might also like',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _productDetail.relatedProducts.length,
                itemBuilder: (context, index) {
                  final product = _productDetail.relatedProducts[index];
                  return Container(
                    width: 160,
                    margin: const EdgeInsets.only(right: 16),
                    child: ProductCard(
                      product: product,
                      isFavorite: product.isFavorite,
                      onFavoriteToggle: () {
                        // Handle favorite toggle
                      },
                      onAddToCart: () {
                        // Handle add to cart
                      },
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              productId: product.id,
                              product: product,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: SafeArea(
        child: Row(
          children: [
            // Quantity selector
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _quantity > 1 ? () => _updateQuantity(_quantity - 1) : null,
                    icon: const Icon(Icons.remove),
                    iconSize: 20,
                  ),
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Text(
                      _quantity.toString(),
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _quantity < _productDetail.stockQuantity 
                        ? () => _updateQuantity(_quantity + 1) 
                        : null,
                    icon: const Icon(Icons.add),
                    iconSize: 20,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            
            // Add to cart button
            Expanded(
              child: ElevatedButton(
                onPressed: _productDetail.inStock && !_isAddingToCart
                    ? _addToCart
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isAddingToCart
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shopping_cart),
                          const SizedBox(width: 8),
                          Text(
                            'Add to Cart • \$${(_productDetail.price * _quantity).toStringAsFixed(2)}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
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

  void _updateQuantity(int newQuantity) {
    setState(() {
      _quantity = newQuantity;
    });
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    
    // Add haptic feedback
    HapticFeedback.lightImpact();
    
    // Show snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavorite 
              ? 'Added to favorites' 
              : 'Removed from favorites',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareProduct() {
    // Implement share functionality
    HapticFeedback.lightImpact();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share functionality would be implemented here'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showImageZoom(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _ImageZoomView(
          images: _productDetail.allImages,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Future<void> _addToCart() async {
    setState(() {
      _isAddingToCart = true;
    });
    
    // Add haptic feedback
    HapticFeedback.mediumImpact();
    
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));
    
    if (!mounted) return;
    
    setState(() {
      _isAddingToCart = false;
    });
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Added $_quantity item(s) to cart'),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Cart',
          textColor: Colors.white,
          onPressed: () {
            // Navigate to cart
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 30) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else {
      return 'Just now';
    }
  }

  List<ProductReview> _getMockReviews() {
    return [
      ProductReview(
        id: '1',
        userId: 'user1',
        userName: 'Sarah Johnson',
        userAvatar: 'https://images.unsplash.com/photo-1494790108755-2616b612b886?w=100',
        rating: 5.0,
        comment: 'Absolutely love this serum! My skin feels so much more hydrated and looks brighter after just a week of use.',
        images: [],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        isVerifiedPurchase: true,
        helpfulCount: 12,
      ),
      ProductReview(
        id: '2',
        userId: 'user2',
        userName: 'Emma Davis',
        userAvatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
        rating: 4.0,
        comment: 'Great product! The texture is lightweight and absorbs quickly. I\'ve noticed improvements in my skin texture.',
        images: [],
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
        isVerifiedPurchase: true,
        helpfulCount: 8,
      ),
      ProductReview(
        id: '3',
        userId: 'user3',
        userName: 'Michael Chen',
        userAvatar: '',
        rating: 5.0,
        comment: 'Bought this for my wife and she absolutely loves it. Will definitely be purchasing again.',
        images: [],
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        isVerifiedPurchase: true,
        helpfulCount: 5,
      ),
    ];
  }

  List<Product> _getMockRelatedProducts() {
    return [
      const Product(
        id: '2',
        name: 'Vitamin C Brightening Cream',
        brand: 'Glow Beauty',
        price: 69.99,
        originalPrice: 89.99,
        imageUrl: 'https://images.unsplash.com/photo-1570194065650-d99fb4bedf0b?w=400',
        rating: 4.6,
        reviewCount: 189,
        category: 'skincare',
        inStock: true,
        isFavorite: false,
        description: 'A brightening cream with vitamin C',
        tags: ['brightening', 'vitamin-c'],
      ),
      const Product(
        id: '3',
        name: 'Hydrating Face Mask',
        brand: 'Pure Skin',
        price: 24.99,
        imageUrl: 'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=400',
        rating: 4.8,
        reviewCount: 267,
        category: 'skincare',
        inStock: true,
        isFavorite: true,
        description: 'Deep hydrating face mask',
        tags: ['mask', 'hydrating'],
      ),
      const Product(
        id: '4',
        name: 'Anti-Aging Night Serum',
        brand: 'Luxe Care',
        price: 129.99,
        imageUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400',
        rating: 4.9,
        reviewCount: 143,
        category: 'skincare',
        inStock: true,
        isFavorite: false,
        description: 'Premium anti-aging night serum',
        tags: ['anti-aging', 'night-care'],
      ),
    ];
  }
}

class _ImageZoomView extends StatelessWidget {
  final List<String> images;
  final int initialIndex;

  const _ImageZoomView({
    required this.images,
    required this.initialIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: PageView.builder(
        itemCount: images.length,
        controller: PageController(initialPage: initialIndex),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            maxScale: 5.0,
            child: Center(
              child: Image.network(
                StockImagesService.getProductImage(index),
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}