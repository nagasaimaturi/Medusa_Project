import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String? _cartId;
  bool _isLoading = false;
  String? _error;
  String? _currentUserId;

  Map<String, CartItem> get items => {..._items};
  int get itemCount => _items.length;
  String? get cartId => _cartId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalQuantity {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalAmount {
    return _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get total {
    return totalAmount;
  }

  double get totalOriginalAmount {
    return _items.values
        .fold(0.0, (sum, item) => sum + item.totalOriginalPrice);
  }

  double get totalDiscount {
    return totalOriginalAmount - totalAmount;
  }

  bool get isEmpty => _items.isEmpty;

  // Set current user (call this when user logs in/out)
  void setCurrentUser(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _items.clear(); // Clear current cart when user changes
      _cartId = null;
      if (userId != null) {
        _loadCartFromLocal(); // Load cart for new user
      }
      notifyListeners();
    }
  }

  // Load cart from local storage for current user
  Future<void> _loadCartFromLocal() async {
    if (_currentUserId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userCartKey = 'user_cart_$_currentUserId';
      final cartJson = prefs.getString(userCartKey) ?? '{}';
      final Map<String, dynamic> cartData = json.decode(cartJson);

      _items.clear();
      if (cartData['items'] != null) {
        final Map<String, dynamic> itemsData =
            Map<String, dynamic>.from(cartData['items']);

        for (final entry in itemsData.entries) {
          try {
            final cartItem = CartItem.fromJson(entry.value);
            _items[entry.key] = cartItem;
          } catch (e) {
            print('❌ Error loading cart item ${entry.key}: $e');
          }
        }
      }

      _cartId = cartData['cartId'];
      print(
          '🛒 Loaded ${_items.length} items for user $_currentUserId from local storage');
      notifyListeners();
    } catch (e) {
      print('❌ Error loading cart from local storage: $e');
    }
  }

  // Save cart to local storage for current user
  Future<void> _saveCartToLocal() async {
    if (_currentUserId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userCartKey = 'user_cart_$_currentUserId';

      final cartData = {
        'cartId': _cartId,
        'items': _items.map((key, value) => MapEntry(key, value.toJson())),
      };

      await prefs.setString(userCartKey, json.encode(cartData));
      print(
          '💾 Saved ${_items.length} cart items for user $_currentUserId to local storage');
    } catch (e) {
      print('❌ Error saving cart to local storage: $e');
    }
  }

  // Initialize cart from Medusa backend
  Future<void> initializeCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Create a new cart if we don't have one
      if (_cartId == null) {
        final cartData = await ApiService.createCart();
        _cartId = cartData['id'];
        print('🛒 Created new cart: $_cartId');
      }

      // Load existing cart items if cart exists
      if (_cartId != null) {
        await _loadCartItems();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      print('❌ Error initializing cart: $e');
    }
  }

  // Load cart items from backend
  Future<void> _loadCartItems() async {
    if (_cartId == null) return;

    try {
      final cartData = await ApiService.getCart(_cartId!);
      if (cartData != null && cartData['items'] != null) {
        _items.clear();

        for (final item in cartData['items']) {
          // Convert backend cart item to local CartItem
          final product = Product.fromMedusaJson(item['variant']['product']);
          final cartItem = CartItem(
            product: product,
            quantity: item['quantity'] ?? 1,
            selectedOptions: item['variant'] ?? {},
          );

          final key = _generateKey(product, item['variant']);
          _items[key] = cartItem;
        }

        print('🛒 Loaded ${_items.length} items from cart');
      }
    } catch (e) {
      print('❌ Error loading cart items: $e');
    }
  }

  // Add item to cart (both local and backend)
  Future<void> addItem(Product product,
      {int quantity = 1, Map<String, dynamic>? options}) async {
    print('🛒 Starting to add item to cart: ${product.title}');

    if (_cartId == null) {
      print('🔄 No cart ID, initializing cart...');
      await initializeCart();
    }

    final key = _generateKey(product, options);

    try {
      // Get the first variant ID from the product if available
      String variantId = product.id; // Default to product ID

      if (product.variants != null && product.variants!.isNotEmpty) {
        final variant = product.variants!.first;
        if (variant is Map<String, dynamic> && variant['id'] != null) {
          variantId = variant['id'];
          print('🔍 Using variant ID: $variantId');
        }
      }

      // Override with options if provided
      if (options?['id'] != null) {
        variantId = options!['id'];
      }

      // Add to backend first
      final itemData = {
        'variant_id': variantId,
        'quantity': quantity,
      };

      print('📤 Adding to backend cart: $_cartId with data: $itemData');
      final updatedCart = await ApiService.addItemToCart(_cartId!, itemData);

      // Update local state
      if (_items.containsKey(key)) {
        _items.update(
          key,
          (existingItem) => existingItem.copyWith(
            quantity: existingItem.quantity + quantity,
          ),
        );
        print('🔄 Updated existing item quantity');
      } else {
        _items.putIfAbsent(
          key,
          () => CartItem(
            product: product,
            quantity: quantity,
            selectedOptions: options,
          ),
        );
        print('➕ Added new item to cart');
      }

      await _saveCartToLocal(); // Save to local storage
      notifyListeners();
      print('✅ Successfully added item to cart: ${product.title}');
    } catch (e) {
      print('❌ Error adding item to cart: $e');
      print('📄 Stack trace: ${e.toString()}');
      _error = e.toString();

      // Still add to local cart as fallback
      if (_items.containsKey(key)) {
        _items.update(
          key,
          (existingItem) => existingItem.copyWith(
            quantity: existingItem.quantity + quantity,
          ),
        );
      } else {
        _items.putIfAbsent(
          key,
          () => CartItem(
            product: product,
            quantity: quantity,
            selectedOptions: options,
          ),
        );
      }

      await _saveCartToLocal(); // Save to local storage even in fallback
      notifyListeners();
      print('⚠️ Added to local cart as fallback');
    }
  }

  void addToCart(Product product,
      {int quantity = 1, Map<String, dynamic>? options}) {
    addItem(product, quantity: quantity, options: options);
  }

  // Remove item from cart (both local and backend)
  Future<void> removeItem(String productId,
      {Map<String, dynamic>? options}) async {
    final key = _generateKeyFromId(productId, options);

    // Always remove from local state first
    if (_items.containsKey(key)) {
      _items.remove(key);
      _saveCartToLocal(); // Save to local storage
      notifyListeners();
      print('✅ Removed item from local cart: $productId');
    }

    // Try to remove from backend if we have a cart ID
    if (_cartId != null) {
      try {
        // Find the line item ID from the cart
        final cartData = await ApiService.getCart(_cartId!);
        if (cartData != null && cartData['items'] != null) {
          for (final item in cartData['items']) {
            if (item['variant']['product']['id'] == productId) {
              await ApiService.removeCartItem(_cartId!, item['id']);
              print('✅ Removed item from backend cart: $productId');
              break;
            }
          }
        }
      } catch (e) {
        print('❌ Error removing item from backend cart: $e');
        _error = e.toString();
        notifyListeners();
      }
    } else {
      print('⚠️ No backend cart ID, only removed from local cart');
    }
  }

  // Update item quantity (both local and backend)
  Future<void> updateQuantity(String productId, int quantity,
      {Map<String, dynamic>? options}) async {
    final key = _generateKeyFromId(productId, options);

    // Always update local state first
    if (_items.containsKey(key)) {
      if (quantity <= 0) {
        _items.remove(key);
        print('✅ Removed item from local cart (quantity 0): $productId');
      } else {
        _items.update(
          key,
          (existingItem) => existingItem.copyWith(quantity: quantity),
        );
        print('✅ Updated item quantity in local cart: $productId = $quantity');
      }
      _saveCartToLocal(); // Save to local storage
      notifyListeners();
    }

    // Try to update backend if we have a cart ID
    if (_cartId != null) {
      try {
        // Find the line item ID from the cart
        final cartData = await ApiService.getCart(_cartId!);
        if (cartData != null && cartData['items'] != null) {
          for (final item in cartData['items']) {
            if (item['variant']['product']['id'] == productId) {
              final updateData = {'quantity': quantity};
              await ApiService.updateCartItem(_cartId!, item['id'], updateData);
              print(
                  '✅ Updated item quantity in backend cart: $productId = $quantity');
              break;
            }
          }
        }
      } catch (e) {
        print('❌ Error updating item quantity in backend cart: $e');
        _error = e.toString();
        notifyListeners();
      }
    } else {
      print('⚠️ No backend cart ID, only updated local cart');
    }
  }

  void incrementQuantity(String productId, {Map<String, dynamic>? options}) {
    final key = _generateKeyFromId(productId, options);

    if (_items.containsKey(key)) {
      final currentQuantity = _items[key]!.quantity;
      updateQuantity(productId, currentQuantity + 1, options: options);
    }
  }

  void decrementQuantity(String productId, {Map<String, dynamic>? options}) {
    final key = _generateKeyFromId(productId, options);

    if (_items.containsKey(key)) {
      final currentQuantity = _items[key]!.quantity;
      if (currentQuantity <= 1) {
        removeItem(productId, options: options);
      } else {
        updateQuantity(productId, currentQuantity - 1, options: options);
      }
    }
  }

  void clearCart() {
    _items.clear();
    _cartId = null;
    _error = null;
    _saveCartToLocal(); // Save empty cart to local storage
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Convenience method for removing items from cart
  void removeFromCart(String productId, {Map<String, dynamic>? options}) {
    removeItem(productId, options: options);
  }

  // Check if cart contains a specific product
  bool contains(String productId, {Map<String, dynamic>? options}) {
    final key = _generateKeyFromId(productId, options);
    return _items.containsKey(key);
  }

  // Get a specific cart item
  CartItem? getItem(String productId, {Map<String, dynamic>? options}) {
    final key = _generateKeyFromId(productId, options);
    return _items[key];
  }

  String _generateKey(Product product, Map<String, dynamic>? options) {
    final optionsString = options != null ? options.toString() : '';
    return '${product.id}_$optionsString';
  }

  String _generateKeyFromId(String productId, Map<String, dynamic>? options) {
    final optionsString = options != null ? options.toString() : '';
    return '${productId}_$optionsString';
  }
}
