import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _featuredProducts = [];
  List<Product> _newProducts = [];
  List<Product> _saleProducts = [];
  List<String> _categories = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _isConnected = false;
  String _connectionStatus = 'Checking connection...';
  String? _defaultRegionId;

  // Getters
  List<Product> get products => _products;
  List<Product> get featuredProducts => _featuredProducts;
  List<Product> get newProducts => _newProducts;
  List<Product> get saleProducts => _saleProducts;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;

  // Setters
  set error(String? value) {
    _error = value;
    notifyListeners();
  }

  set isConnected(bool value) {
    _isConnected = value;
    notifyListeners();
  }

  set connectionStatus(String value) {
    _connectionStatus = value;
    notifyListeners();
  }

  // Filtered products based on search and category
  List<Product> get filteredProducts {
    List<Product> filtered = _products;
    print('🔍 Filtered products: ${filtered.length} total products');
    print('🔍 Search query: "$_searchQuery"');
    print('🔍 Selected category: "$_selectedCategory"');
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((product) =>
        product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        product.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        product.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()))
      ).toList();
      print('🔍 After search filter: ${filtered.length} products');
    }
    
    if (_selectedCategory.isNotEmpty && _selectedCategory != 'All') {
      filtered = filtered.where((product) =>
        product.category.toLowerCase() == _selectedCategory.toLowerCase() ||
        product.category.toLowerCase().contains(_selectedCategory.toLowerCase())
      ).toList();
      print('🔍 After category filter: ${filtered.length} products');
    }
    
    // Sort products
    filtered.sort((a, b) {
      // Featured products first
      if (a.isFeatured && !b.isFeatured) return -1;
      if (!a.isFeatured && b.isFeatured) return 1;
      
      // Then by creation date (newest first)
      return b.createdAt.compareTo(a.createdAt);
    });
    
    print('🔍 Final filtered products: ${filtered.length}');
    return filtered;
  }

  // Check backend connection
  Future<bool> checkConnection() async {
    _connectionStatus = 'Checking connection...';
    notifyListeners();

    try {
      final isHealthy = await ApiService.checkBackendHealth();
      _isConnected = isHealthy;
      _connectionStatus = isHealthy ? 'Connected to backend' : 'Backend not available';

      if (_isConnected) {
        final backendInfo = await ApiService.getBackendInfo();
        if (backendInfo != null) {
          _connectionStatus = 'Connected to ${backendInfo['message']}';
        }
      }

      notifyListeners();
      return _isConnected;
    } catch (e) {
      _isConnected = false;
      _connectionStatus = 'Connection failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Initialize with real API data
  Future<void> initializeWithApiData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check backend health first
      final isHealthy = await checkConnection();
      if (!isHealthy) {
        throw Exception('Backend is not available. Please start your Medusa server.');
      }

      // Fetch all products
      _products = await ApiService.getProducts(limit: 50, regionId: _defaultRegionId);
      
      // Fetch featured products
      _featuredProducts = await ApiService.getFeaturedProducts();
      
      // Get new products (products created in last 30 days)
      _newProducts = _products.where((p) => p.isNew).toList();
      
      // Get sale products
      _saleProducts = _products.where((p) => p.isOnSale).toList();
      
      // Fetch categories (collections)
      final categoriesData = await ApiService.getCollections();
      _categories = categoriesData.map((cat) => cat['title'] ?? '').where((name) => name.isNotEmpty).cast<String>().toList();
      
      _isLoading = false;
      _error = null;
      notifyListeners();
      
      print('✅ Successfully loaded ${_products.length} products, ${_categories.length} categories');
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      _isConnected = false;
      _connectionStatus = 'Failed to connect: ${e.toString()}';
      notifyListeners();
      print('❌ Failed to initialize with API data: $e');
    }
  }

  // Fetch products from API
  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await ApiService.getProducts(limit: 50, regionId: _defaultRegionId);

      _featuredProducts = await ApiService.getFeaturedProducts();
      _newProducts = _products.where((p) => p.isNew).toList();
      _saleProducts = _products.where((p) => p.isOnSale).toList();
      
      final categoriesData = await ApiService.getCollections();
      _categories = categoriesData.map((cat) => cat['title'] ?? '').where((name) => name.isNotEmpty).cast<String>().toList();
      
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search products
  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (query.isEmpty) {
        _products = await ApiService.getProducts(limit: 50, regionId: _defaultRegionId);
      } else {
        _products = await ApiService.searchProducts(query);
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

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    notifyListeners();
  }

  // Get product by ID
  Future<Product?> getProductById(String id) async {
    try {
      // Use the enhanced method that fetches price data with region context
      return await ApiService.getProductWithPrices(id, regionId: _defaultRegionId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Initialize with API data only
  Future<void> initializeWithApiDataOnly() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check backend health first
      final isHealthy = await checkConnection();
      if (!isHealthy) {
        throw Exception('Backend is not available. Please check your API key and Medusa server.');
      }

      // Fetch regions first to understand available currencies and cache default region
      try {
        final regions = await ApiService.getRegions();
        print('💱 Available regions/currencies: ${regions.map((r) => '${r['name']} (${r['currency_code']})')}');
        
        // Cache the default region for pricing context
        if (regions.isNotEmpty) {
          _defaultRegionId = regions.first['id']?.toString();
          print('🌍 Using default region: $_defaultRegionId');
        }
      } catch (e) {
        print('⚠️ Could not fetch regions: $e');
      }

      // Fetch all products (now includes pricing data via fields parameter and region context)
      _products = await ApiService.getProducts(limit: 50, regionId: _defaultRegionId);
      
      // Fetch featured products
      _featuredProducts = await ApiService.getFeaturedProducts();
      
      // Get new products (products created in last 30 days)
      _newProducts = _products.where((p) => p.isNew).toList();
      
      // Get sale products
      _saleProducts = _products.where((p) => p.isOnSale).toList();
      
      // Fetch categories (collections)
      final categoriesData = await ApiService.getCollections();
      _categories = categoriesData.map((cat) => cat['title'] ?? '').where((name) => name.isNotEmpty).cast<String>().toList();
      
      _isLoading = false;
      _error = null;
      notifyListeners();
      
      print('✅ Successfully loaded ${_products.length} products, ${_categories.length} categories');
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      _isConnected = false;
      _connectionStatus = 'Failed to connect: ${e.toString()}';
      notifyListeners();
      print('❌ Failed to initialize with API data: $e');
      
      // Show helpful error message for API key issues
      if (e.toString().contains('publishable key') || e.toString().contains('not_allowed')) {
        print('🔑 Please check your publishable API key in api_service.dart');
        print('📖 See API_SETUP.md for instructions on getting the correct API key');
      }
    }
  }

  // Refresh data
  Future<void> refresh() async {
    if (_isConnected) {
      await initializeWithApiData();
    } else {
      await checkConnection();
      if (_isConnected) {
        await initializeWithApiData();
      }
    }
  }

  // Load products from API
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Ensure connection before fetching
      if (!_isConnected) {
        await checkConnection();
      }

      final products = await ApiService.getProducts();
      _products = products;
      await _enrichPricesForProducts();
      
      // Extract unique categories from products
      _categories = ['All']; // Always include 'All' option
      final uniqueCategories = products.map((p) => p.category).toSet().toList();
      _categories.addAll(uniqueCategories);
      
      // Update other product lists
      _featuredProducts = _products.where((p) => p.isFeatured).toList();
      _newProducts = products.where((p) => p.isNew).toList();
      _saleProducts = products.where((p) => p.isOnSale).toList();
      
      print('📦 Loaded ${products.length} products');
      print('📦 Categories: $_categories');
      print('📦 Featured products: ${_featuredProducts.length}');
      print('📦 New products: ${_newProducts.length}');
      print('📦 Sale products: ${_saleProducts.length}');
      
      // Log price information for debugging
      for (int i = 0; i < products.length && i < 3; i++) {
        final product = products[i];
        print('💰 Product ${i + 1}: ${product.title} - Price: \$${product.price} | EUR: ${product.priceEur} | USD: ${product.priceUsd}');
        if (product.originalPrice != null) {
          print('💰 Original price: \$${product.originalPrice}');
        }
      }
      
    } catch (e) {
      _error = e.toString();
      print('❌ Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set selected category
  void setSelectedCategory(String category) {
    _selectedCategory = category;
    print('🔍 Selected category: $_selectedCategory');
    notifyListeners();
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    print('🔍 Search query: $_searchQuery');
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // Clear category filter
  void clearCategoryFilter() {
    _selectedCategory = '';
    notifyListeners();
  }

  // =====================
  // Helpers: Enrichment
  // =====================
  Future<void> _enrichPricesForProducts() async {
    print('🔄 Enriching prices for ${_products.length} products');
    final updated = await Future.wait(_products.map((p) async {
      if (p.priceEur != null || p.priceUsd != null) {
        return p;
      }
      try {
        final detail = await ApiService.getProductById(p.id);
        if (detail == null) return p;
        
        final displayPrice = (p.price == 29.99)
            ? (detail.priceEur ?? detail.priceUsd ?? p.price)
            : p.price;
        return p.copyWith(
          price: displayPrice,
          priceEur: detail.priceEur,
          priceUsd: detail.priceUsd,
          variants: detail.variants ?? p.variants,
        );
      } catch (_) {
        return p;
      }
    }).toList());

    _products = updated;
    notifyListeners();
  }

  Future<List<Product>> _enrichPricesForList(List<Product> list) async {
    final updated = await Future.wait(list.map((p) async {
      if (p.priceEur != null || p.priceUsd != null) {
        return p;
      }
      try {
        final detail = await ApiService.getProductById(p.id);
        if (detail == null) return p;
        
        final displayPrice = (p.price == 29.99)
            ? (detail.priceEur ?? detail.priceUsd ?? p.price)
            : p.price;
        return p.copyWith(
          price: displayPrice,
          priceEur: detail.priceEur,
          priceUsd: detail.priceUsd,
          variants: detail.variants ?? p.variants,
        );
      } catch (_) {
        return p;
      }
    }).toList());

    return updated;
  }
} 