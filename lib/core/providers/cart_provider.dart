import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../../models/product.dart';

class CartState {
  final List<CartItem> items;
  final bool isLoading;
  final String? error;

  const CartState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  CartState copyWith({
    List<CartItem>? items,
    bool? isLoading,
    String? error,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  // Calculated properties
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
}

class CartNotifier extends StateNotifier<CartState> {
  static const _storage = FlutterSecureStorage();
  static const String _cartKey = 'cart_items';

  CartNotifier() : super(const CartState()) {
    _loadCartFromStorage();
  }

  Future<void> _loadCartFromStorage() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final cartData = await _storage.read(key: _cartKey);
      if (cartData != null && cartData.isNotEmpty) {
        final List<dynamic> cartJson = jsonDecode(cartData);
        final items = cartJson
            .map((item) {
              try {
                return CartItem.fromJson(item as Map<String, dynamic>);
              } catch (e) {
                // Skip invalid items
                debugPrint('Error parsing cart item: $e');
                return null;
              }
            })
            .where((item) => item != null)
            .cast<CartItem>()
            .toList();
        state = state.copyWith(items: items, isLoading: false);
      } else {
        state = state.copyWith(items: [], isLoading: false);
      }
    } catch (e) {
      debugPrint('Error loading cart from storage: $e');
      // Clear corrupted data and start fresh
      await _clearCorruptedData();
      state = state.copyWith(items: [], isLoading: false, error: null);
    }
  }

  Future<void> _saveCartToStorage() async {
    try {
      final cartJson = state.items.map((item) => item.toJson()).toList();
      await _storage.write(key: _cartKey, value: jsonEncode(cartJson));
    } catch (e) {
      debugPrint('Error saving cart to storage: $e');
      // Ignore storage errors to prevent app crashes
    }
  }

  Future<void> _clearCorruptedData() async {
    try {
      await _storage.delete(key: _cartKey);
    } catch (e) {
      debugPrint('Error clearing corrupted cart data: $e');
    }
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    try {
      state = state.copyWith(error: null);
      
      final existingIndex = state.items.indexWhere((item) => item.productId == product.id);
      
      List<CartItem> updatedItems;
      if (existingIndex != -1) {
        // Update existing item quantity
        final existingItem = state.items[existingIndex];
        final updatedItem = existingItem.copyWith(
          quantity: existingItem.quantity + quantity,
        );
        updatedItems = [...state.items];
        updatedItems[existingIndex] = updatedItem;
      } else {
        // Add new item
        final newItem = CartItem(
          productId: product.id,
          product: product,
          quantity: quantity,
          addedAt: DateTime.now(),
        );
        updatedItems = [...state.items, newItem];
      }
      
      state = state.copyWith(items: updatedItems);
      await _saveCartToStorage();
    } catch (e) {
      debugPrint('Error adding item to cart: $e');
      state = state.copyWith(error: 'Failed to add item to cart');
    }
  }

  Future<void> updateQuantity(String productId, int newQuantity) async {
    try {
      state = state.copyWith(error: null);
      
      if (newQuantity <= 0) {
        await removeFromCart(productId);
        return;
      }

      final updatedItems = state.items.map((item) {
        if (item.productId == productId) {
          return item.copyWith(quantity: newQuantity);
        }
        return item;
      }).toList();

      state = state.copyWith(items: updatedItems);
      await _saveCartToStorage();
    } catch (e) {
      debugPrint('Error updating cart quantity: $e');
      state = state.copyWith(error: 'Failed to update item quantity');
    }
  }

  Future<void> removeFromCart(String productId) async {
    try {
      state = state.copyWith(error: null);
      
      final updatedItems = state.items.where((item) => item.productId != productId).toList();
      state = state.copyWith(items: updatedItems);
      await _saveCartToStorage();
    } catch (e) {
      debugPrint('Error removing item from cart: $e');
      state = state.copyWith(error: 'Failed to remove item from cart');
    }
  }

  Future<void> clearCart() async {
    try {
      state = state.copyWith(error: null);
      
      state = state.copyWith(items: []);
      await _saveCartToStorage();
    } catch (e) {
      debugPrint('Error clearing cart: $e');
      state = state.copyWith(error: 'Failed to clear cart');
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  bool isInCart(String productId) {
    return state.items.any((item) => item.productId == productId);
  }

  int getProductQuantity(String productId) {
    final item = state.items.firstWhere(
      (item) => item.productId == productId,
      orElse: () => CartItem(
        productId: '',
        product: const Product(
          id: '',
          name: '',
          brand: '',
          price: 0,
          imageUrl: '',
          rating: 0,
          reviewCount: 0,
          category: '',
          inStock: true,
          isFavorite: false,
          description: '',
          tags: [],
        ),
        quantity: 0,
        addedAt: DateTime.now(),
      ),
    );
    return item.quantity;
  }
}

// Providers
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

// Convenience providers for specific cart data
final cartItemsCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).totalItems;
});

final cartSubtotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).subtotal;
});

final cartIsEmptyProvider = Provider<bool>((ref) {
  return ref.watch(cartProvider).isEmpty;
});