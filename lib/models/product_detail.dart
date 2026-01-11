import 'product.dart';

class ProductDetail extends Product {
  final List<String> images;
  final String fullDescription;
  final List<String> features;
  final List<String> ingredients;
  final String usage;
  final List<ProductReview> reviews;
  final int stockQuantity;
  final List<ProductVariant> variants;
  final List<Product> relatedProducts;
  final String sku;
  final String size;
  final String volume;

  const ProductDetail({
    required super.id,
    required super.name,
    required super.brand,
    required super.price,
    super.originalPrice,
    required super.imageUrl,
    required super.rating,
    required super.reviewCount,
    required super.category,
    required super.inStock,
    required super.isFavorite,
    required super.description,
    required super.tags,
    super.discount,
    required this.images,
    required this.fullDescription,
    required this.features,
    required this.ingredients,
    required this.usage,
    required this.reviews,
    required this.stockQuantity,
    required this.variants,
    required this.relatedProducts,
    required this.sku,
    required this.size,
    required this.volume,
  });

  factory ProductDetail.fromProduct(Product product, {
    List<String>? images,
    String? fullDescription,
    List<String>? features,
    List<String>? ingredients,
    String? usage,
    List<ProductReview>? reviews,
    int? stockQuantity,
    List<ProductVariant>? variants,
    List<Product>? relatedProducts,
    String? sku,
    String? size,
    String? volume,
  }) {
    return ProductDetail(
      id: product.id,
      name: product.name,
      brand: product.brand,
      price: product.price,
      originalPrice: product.originalPrice,
      imageUrl: product.imageUrl,
      rating: product.rating,
      reviewCount: product.reviewCount,
      category: product.category,
      inStock: product.inStock,
      isFavorite: product.isFavorite,
      description: product.description,
      tags: product.tags,
      discount: product.discount,
      images: images ?? [product.imageUrl],
      fullDescription: fullDescription ?? product.description,
      features: features ?? [],
      ingredients: ingredients ?? [],
      usage: usage ?? '',
      reviews: reviews ?? [],
      stockQuantity: stockQuantity ?? 0,
      variants: variants ?? [],
      relatedProducts: relatedProducts ?? [],
      sku: sku ?? '',
      size: size ?? '',
      volume: volume ?? '',
    );
  }

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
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
      images: List<String>.from(json['images'] ?? []),
      fullDescription: json['fullDescription'] ?? '',
      features: List<String>.from(json['features'] ?? []),
      ingredients: List<String>.from(json['ingredients'] ?? []),
      usage: json['usage'] ?? '',
      reviews: (json['reviews'] as List?)?.map((r) => ProductReview.fromJson(r)).toList() ?? [],
      stockQuantity: json['stockQuantity'] ?? 0,
      variants: (json['variants'] as List?)?.map((v) => ProductVariant.fromJson(v)).toList() ?? [],
      relatedProducts: (json['relatedProducts'] as List?)?.map((p) => Product.fromJson(p)).toList() ?? [],
      sku: json['sku'] ?? '',
      size: json['size'] ?? '',
      volume: json['volume'] ?? '',
    );
  }

  List<String> get allImages => images.isNotEmpty ? images : [imageUrl];
  
  Map<double, int> get ratingDistribution {
    if (reviews.isEmpty) return {};
    
    Map<double, int> distribution = {5.0: 0, 4.0: 0, 3.0: 0, 2.0: 0, 1.0: 0};
    
    for (var review in reviews) {
      distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
    }
    
    return distribution;
  }
}

class ProductReview {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final List<String> images;
  final DateTime createdAt;
  final bool isVerifiedPurchase;
  final int helpfulCount;

  const ProductReview({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.images,
    required this.createdAt,
    required this.isVerifiedPurchase,
    required this.helpfulCount,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userAvatar: json['userAvatar'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isVerifiedPurchase: json['isVerifiedPurchase'] ?? false,
      helpfulCount: json['helpfulCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'rating': rating,
      'comment': comment,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
      'isVerifiedPurchase': isVerifiedPurchase,
      'helpfulCount': helpfulCount,
    };
  }
}

class ProductVariant {
  final String id;
  final String name;
  final String type; // 'color', 'size', etc.
  final String value;
  final double price;
  final double? originalPrice;
  final String imageUrl;
  final bool inStock;
  final int stockQuantity;

  const ProductVariant({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.price,
    this.originalPrice,
    required this.imageUrl,
    required this.inStock,
    required this.stockQuantity,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      value: json['value'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      originalPrice: json['originalPrice']?.toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      inStock: json['inStock'] ?? true,
      stockQuantity: json['stockQuantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'value': value,
      'price': price,
      'originalPrice': originalPrice,
      'imageUrl': imageUrl,
      'inStock': inStock,
      'stockQuantity': stockQuantity,
    };
  }

  bool get hasDiscount => originalPrice != null && originalPrice! > price;
}