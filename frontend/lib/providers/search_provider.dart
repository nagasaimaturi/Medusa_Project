import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class SearchProvider with ChangeNotifier {
  List<Product> _searchResults = [];
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get searchResults => _searchResults;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Search products
  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (query.isEmpty) {
        _searchResults = [];
      } else {
        _searchResults = await ApiService.searchProducts(query);
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filter by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _selectedCategory = '';
    _searchResults = [];
    _error = null;
    notifyListeners();
  }

  // Get filtered results
  List<Product> get filteredResults {
    if (_selectedCategory.isEmpty) {
      return _searchResults;
    }
    
    return _searchResults.where((product) =>
      product.category.toLowerCase() == _selectedCategory.toLowerCase()
    ).toList();
  }
} 