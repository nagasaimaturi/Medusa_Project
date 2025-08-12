import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/wishlist_item.dart';
import '../models/product.dart';

class WishlistProvider with ChangeNotifier {
  final Map<String, WishlistItem> _items = {};
  bool _isLoading = false;
  String? _currentUserId;

  Map<String, WishlistItem> get items => {..._items};

  List<WishlistItem> get itemsList => _items.values.toList();

  List<WishlistItem> get wishlistItems => _items.values.toList();

  int get itemCount => _items.length;

  int get wishlistCount => _items.length;

  bool get isEmpty => _items.isEmpty;

  bool get isLoading => _isLoading;

  bool isInWishlist(String productId) {
    return _items.containsKey(productId);
  }

  // Set current user (call this when user logs in/out)
  void setCurrentUser(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _items.clear(); // Clear current wishlist when user changes
      if (userId != null) {
        _loadWishlistFromLocal(); // Load wishlist for new user
      }
      notifyListeners();
    }
  }

  // Load wishlist from local storage for current user
  Future<void> _loadWishlistFromLocal() async {
    if (_currentUserId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userWishlistKey = 'user_wishlist_$_currentUserId';
      final wishlistJson = prefs.getString(userWishlistKey) ?? '{}';
      final Map<String, dynamic> wishlistData = json.decode(wishlistJson);

      _items.clear();
      for (final entry in wishlistData.entries) {
        try {
          final wishlistItem = WishlistItem.fromJson(entry.value);
          _items[entry.key] = wishlistItem;
        } catch (e) {
          print('❌ Error loading wishlist item ${entry.key}: $e');
        }
      }

      print(
          '❤️ Loaded ${_items.length} wishlist items for user $_currentUserId from local storage');
      notifyListeners();
    } catch (e) {
      print('❌ Error loading wishlist from local storage: $e');
    }
  }

  // Save wishlist to local storage for current user
  Future<void> _saveWishlistToLocal() async {
    if (_currentUserId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userWishlistKey = 'user_wishlist_$_currentUserId';

      final wishlistData =
          _items.map((key, value) => MapEntry(key, value.toJson()));

      await prefs.setString(userWishlistKey, json.encode(wishlistData));
      print(
          '💾 Saved ${_items.length} wishlist items for user $_currentUserId to local storage');
    } catch (e) {
      print('❌ Error saving wishlist to local storage: $e');
    }
  }

  void addToWishlist(Product product) {
    if (!_items.containsKey(product.id)) {
      _items.putIfAbsent(
        product.id,
        () => WishlistItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          product: product,
          addedAt: DateTime.now(),
        ),
      );
      _saveWishlistToLocal(); // Save to local storage
      notifyListeners();
    }
  }

  void removeFromWishlist(String productId) {
    _items.remove(productId);
    _saveWishlistToLocal(); // Save to local storage
    notifyListeners();
  }

  void clearWishlist() {
    _items.clear();
    _saveWishlistToLocal(); // Save to local storage
    notifyListeners();
  }

  void toggleWishlist(Product product) {
    if (isInWishlist(product.id)) {
      removeFromWishlist(product.id);
    } else {
      addToWishlist(product);
    }
  }

  // Load wishlist (now loads from local storage)
  Future<void> loadWishlist() async {
    _isLoading = true;
    notifyListeners();

    await _loadWishlistFromLocal();

    _isLoading = false;
    notifyListeners();
  }
}
