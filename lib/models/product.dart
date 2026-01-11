class Product {
  final String id;
  final String name;
  final String brand;
  final double price;
  final double? originalPrice;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String category;
  final bool inStock;
  final bool isFavorite;
  final String description;
  final List<String> tags;
  final String? discount;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.originalPrice,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.category,
    required this.inStock,
    required this.isFavorite,
    required this.description,
    required this.tags,
    this.discount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      originalPrice: json['originalPrice']?.toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      category: json['category'] ?? '',
      inStock: json['inStock'] ?? true,
      isFavorite: json['isFavorite'] ?? false,
      description: json['description'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      discount: json['discount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'price': price,
      'originalPrice': originalPrice,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'category': category,
      'inStock': inStock,
      'isFavorite': isFavorite,
      'description': description,
      'tags': tags,
      'discount': discount,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    double? price,
    double? originalPrice,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    String? category,
    bool? inStock,
    bool? isFavorite,
    String? description,
    List<String>? tags,
    String? discount,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      category: category ?? this.category,
      inStock: inStock ?? this.inStock,
      isFavorite: isFavorite ?? this.isFavorite,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      discount: discount ?? this.discount,
    );
  }

  bool get hasDiscount => originalPrice != null && originalPrice! > price;
  
  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((originalPrice! - price) / originalPrice! * 100).round().toDouble();
  }
}

class ProductCategory {
  final String id;
  final String name;
  final String iconName;
  final String color;
  final List<String> subcategories;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.iconName,
    required this.color,
    required this.subcategories,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      iconName: json['iconName'] ?? '',
      color: json['color'] ?? '',
      subcategories: List<String>.from(json['subcategories'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconName': iconName,
      'color': color,
      'subcategories': subcategories,
    };
  }
}

class ProductFilter {
  final String? category;
  final double? minPrice;
  final double? maxPrice;
  final List<String> brands;
  final double? minRating;
  final bool? inStockOnly;
  final bool? onSaleOnly;
  final String sortBy;

  const ProductFilter({
    this.category,
    this.minPrice,
    this.maxPrice,
    this.brands = const [],
    this.minRating,
    this.inStockOnly,
    this.onSaleOnly,
    this.sortBy = 'featured',
  });

  ProductFilter copyWith({
    String? category,
    double? minPrice,
    double? maxPrice,
    List<String>? brands,
    double? minRating,
    bool? inStockOnly,
    bool? onSaleOnly,
    String? sortBy,
  }) {
    return ProductFilter(
      category: category ?? this.category,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      brands: brands ?? this.brands,
      minRating: minRating ?? this.minRating,
      inStockOnly: inStockOnly ?? this.inStockOnly,
      onSaleOnly: onSaleOnly ?? this.onSaleOnly,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool get hasActiveFilters {
    return category != null ||
        minPrice != null ||
        maxPrice != null ||
        brands.isNotEmpty ||
        minRating != null ||
        inStockOnly == true ||
        onSaleOnly == true ||
        sortBy != 'featured';
  }

  int get activeFilterCount {
    int count = 0;
    if (category != null) count++;
    if (minPrice != null || maxPrice != null) count++;
    if (brands.isNotEmpty) count++;
    if (minRating != null) count++;
    if (inStockOnly == true) count++;
    if (onSaleOnly == true) count++;
    return count;
  }
}

class CartItem {
  final String productId;
  final Product product;
  final int quantity;
  final DateTime addedAt;

  const CartItem({
    required this.productId,
    required this.product,
    required this.quantity,
    required this.addedAt,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] ?? '',
      product: Product.fromJson(json['product'] ?? {}),
      quantity: json['quantity'] ?? 1,
      addedAt: DateTime.tryParse(json['addedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'product': product.toJson(),
      'quantity': quantity,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  CartItem copyWith({
    String? productId,
    Product? product,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  double get totalPrice => product.price * quantity;
}