import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:9000';
  static const String apiKey =
      'd0d76c9c3b2a454eafc0452a5ef51b0a30e06729661d999c566a5f9fe3549c7d';
  static const String publishableKey =
      'pk_c00aab953503108fa4e439d9904269c4e3b5e1af1706351241c38dcf59cedc7c';
  
  // Cache for default region to avoid repeated API calls
  static String? _defaultRegionId;
  static DateTime? _regionCacheTime;

  static Map<String, String> get _storeHeaders => {
        'Content-Type': 'application/json',
        'x-publishable-api-key': publishableKey,
        'Accept': 'application/json',
      };

  static Map<String, String> get _adminHeaders => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
        'Accept': 'application/json',
      };

  // ============================================================================
  // HEALTH CHECK
  // ============================================================================
  
  static Future<bool> checkBackendHealth({int maxRetries = 3}) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        // Try multiple endpoints to ensure backend is fully ready
        final endpoints = [
          '$baseUrl/store/products?limit=1',
          '$baseUrl/store/regions',
          '$baseUrl/store/collections?limit=1'
        ];
        
        for (final endpoint in endpoints) {
          final pingUri = Uri.parse(endpoint);
          print('🏥 Health check attempt $attempt/$maxRetries: $pingUri');
          
          final response = await http.get(pingUri, headers: _storeHeaders).timeout(
            Duration(seconds: 3 + attempt), // Increasing timeout with retries
            onTimeout: () {
              throw Exception('Backend timeout on attempt $attempt');
            },
          );

          if (response.statusCode == 200) {
            print('✅ Backend is healthy (endpoint: $endpoint)');
            return true;
          } else {
            print('❌ Backend returned status: ${response.statusCode} for $endpoint');
          }
        }
        
        // If we get here, none of the endpoints worked
        if (attempt < maxRetries) {
          print('⏳ Health check failed, retrying in ${attempt * 2} seconds...');
          await Future.delayed(Duration(seconds: attempt * 2));
        }
      } catch (e) {
        print('🚨 Backend health check error (attempt $attempt/$maxRetries): $e');
        if (attempt < maxRetries) {
          print('⏳ Retrying in ${attempt * 2} seconds...');
          await Future.delayed(Duration(seconds: attempt * 2));
        }
      }
    }
    
    print('💥 Backend health check failed after $maxRetries attempts');
    return false;
  }

  // ============================================================================
  // STORE API ENDPOINTS (Public)
  // ============================================================================

  // Get default region with caching
  static Future<String?> getDefaultRegionId() async {
    // Check if we have a cached region that's still fresh (valid for 10 minutes)
    if (_defaultRegionId != null && _regionCacheTime != null) {
      final age = DateTime.now().difference(_regionCacheTime!);
      if (age.inMinutes < 10) {
        return _defaultRegionId;
      }
    }
    
    try {
      final regions = await getRegions();
      if (regions.isNotEmpty) {
        _defaultRegionId = regions.first['id']?.toString();
        _regionCacheTime = DateTime.now();
        print('🌍 Cached default region: $_defaultRegionId');
        return _defaultRegionId;
      }
    } catch (e) {
      print('⚠️ Could not get default region: $e');
    }
    
    return null;
  }

  // REGIONS & CURRENCIES
  static Future<List<Map<String, dynamic>>> getRegions() async {
    try {
      final uri = Uri.parse('$baseUrl/store/regions');
      print('🌐 Fetching regions: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final regions = (data['regions'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
        print('📦 Found ${regions.length} regions');
        for (final region in regions) {
          print('🌍 Region: ${region['name']} (${region['currency_code']})');
        }
        return regions;
      } else {
        print('❌ Failed to fetch regions: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('🚨 Error fetching regions: $e');
      return [];
    }
  }

  // PRODUCTS
  static Future<List<Product>> getProducts({
    int? limit,
    int? offset,
    String? categoryId,
    String? searchQuery,
    String? collectionId,
    String? regionId,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (collectionId != null) queryParams['collection_id'] = collectionId;
      if (searchQuery != null) queryParams['q'] = searchQuery;
      
      // Add region_id for price calculation context
      if (regionId != null) {
        queryParams['region_id'] = regionId;
      } else {
        // Try to get a default region if none provided
        final defaultRegion = await getDefaultRegionId();
        if (defaultRegion != null) {
          queryParams['region_id'] = defaultRegion;
          print('🌍 Using default region for pricing: $defaultRegion');
        }
      }
      
      // Try to include variant prices and images with fields parameter
      queryParams['fields'] = '*variants.prices,*variants.price_set,*variants.calculated_price_set,*images,*thumbnail';

      final uri = Uri.parse('$baseUrl/store/products')
          .replace(queryParameters: queryParams);

      print('🌐 Fetching products from: $uri');
      print('🔑 Using headers: $_storeHeaders');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is List) {
          print('📦 Received ${decoded.length} products (array)');
          final products = <Product>[];
          for (int i = 0; i < decoded.length; i++) {
            try {
              final item = decoded[i];
              if (item is Map<String, dynamic>) {
                products.add(Product.fromMedusaJson(item));
              }
            } catch (e) {
              print('⚠️ Error processing product at index $i: $e');
            }
          }
          return products;
        } else if (decoded is Map && decoded['products'] is List) {
          final productsList = decoded['products'] as List;
          print('📦 Received ${productsList.length} products (products field)');
          final products = <Product>[];
          for (int i = 0; i < productsList.length; i++) {
            try {
              final item = productsList[i];
              if (item is Map<String, dynamic>) {
                products.add(Product.fromMedusaJson(item));
              }
            } catch (e) {
              print('⚠️ Error processing product at index $i: $e');
            }
          }
          return products;
        } else if (decoded is Map && decoded['data'] is List) {
          final productsList = decoded['data'] as List;
          print('📦 Received ${productsList.length} products (data field)');
          final products = <Product>[];
          for (int i = 0; i < productsList.length; i++) {
            try {
              final item = productsList[i];
              if (item is Map<String, dynamic>) {
                products.add(Product.fromMedusaJson(item));
              }
            } catch (e) {
              print('⚠️ Error processing product at index $i: $e');
            }
          }
          return products;
        } else if (decoded is Map && decoded['items'] is List) {
          final productsList = decoded['items'] as List;
          print('📦 Received ${productsList.length} products (items field)');
          final products = <Product>[];
          for (int i = 0; i < productsList.length; i++) {
            try {
              final item = productsList[i];
              if (item is Map<String, dynamic>) {
                products.add(Product.fromMedusaJson(item));
              }
            } catch (e) {
              print('⚠️ Error processing product at index $i: $e');
            }
          }
          return products;
        } else {
          print('❓ Unexpected response body: ${response.body}');
          throw Exception('Unexpected API response format: ${decoded.runtimeType}');
        }
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching products: $e');
      throw Exception('Failed to fetch products: $e');
    }
  }

  static Future<Product?> getProductById(String productId, {String? regionId}) async {
    try {
      final queryParams = <String, String>{
        'fields': '*variants.prices,*variants.price_set,*variants.calculated_price_set,*images,*thumbnail'
      };
      
      // Add region_id for price calculation context
      if (regionId != null) {
        queryParams['region_id'] = regionId;
      } else {
        // Try to get a default region if none provided
        final defaultRegion = await getDefaultRegionId();
        if (defaultRegion != null) {
          queryParams['region_id'] = defaultRegion;
          print('🌍 Using default region for product pricing: $defaultRegion');
        }
      }
      final uri = Uri.parse('$baseUrl/store/products/$productId')
          .replace(queryParameters: queryParams);
      print('🌐 Fetching product by ID with pricing: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Product detail response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received product: ${data['product']?['title'] ?? 'Unknown'}');
        return Product.fromMedusaJson(data['product']);
      } else if (response.statusCode == 404) {
        print('❌ Product not found: $productId');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching product by ID: $e');
      throw Exception('Failed to fetch product: $e');
    }
  }

  // COLLECTIONS
  static Future<List<Map<String, dynamic>>> getCollections() async {
    try {
      final uri = Uri.parse('$baseUrl/store/collections');
      print('🌐 Fetching collections from: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Collections response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received ${data['collections']?.length ?? 0} collections');
        return List<Map<String, dynamic>>.from(data['collections']);
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load collections: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching collections: $e');
      throw Exception('Failed to fetch collections: $e');
    }
  }

  static Future<Map<String, dynamic>?> getCollectionById(String collectionId) async {
    try {
      final uri = Uri.parse('$baseUrl/store/collections/$collectionId');
      print('🌐 Fetching collection by ID: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Collection detail response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received collection: ${data['collection']?['title'] ?? 'Unknown'}');
        return data['collection'];
      } else if (response.statusCode == 404) {
        print('❌ Collection not found: $collectionId');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load collection: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching collection by ID: $e');
      throw Exception('Failed to fetch collection: $e');
    }
  }

  // CARTS
  static Future<Map<String, dynamic>> createCart() async {
    try {
      final uri = Uri.parse('$baseUrl/store/carts');
      print('🌐 Creating cart: $uri');

      final response = await http.post(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Create cart response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Created cart: ${data['cart']?['id'] ?? 'Unknown'}');
        return data['cart'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to create cart: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error creating cart: $e');
      throw Exception('Failed to create cart: $e');
    }
  }

  static Future<Map<String, dynamic>?> getCart(String cartId) async {
    try {
      final uri = Uri.parse('$baseUrl/store/carts/$cartId');
      print('🌐 Fetching cart: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Get cart response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Retrieved cart: ${data['cart']?['id'] ?? 'Unknown'}');
        return data['cart'];
      } else if (response.statusCode == 404) {
        print('❌ Cart not found: $cartId');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to get cart: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching cart: $e');
      throw Exception('Failed to fetch cart: $e');
    }
  }

  static Future<Map<String, dynamic>> addItemToCart(String cartId, Map<String, dynamic> item) async {
    try {
      final uri = Uri.parse('$baseUrl/store/carts/$cartId/line-items');
      print('🌐 Adding item to cart: $uri');

      final response = await http.post(
        uri,
        headers: _storeHeaders,
        body: json.encode(item),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Add item response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Added item to cart: ${data['cart']?['id'] ?? 'Unknown'}');
        return data['cart'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to add item to cart: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error adding item to cart: $e');
      throw Exception('Failed to add item to cart: $e');
    }
  }

  static Future<Map<String, dynamic>> updateCartItem(String cartId, String itemId, Map<String, dynamic> updates) async {
    try {
      final uri = Uri.parse('$baseUrl/store/carts/$cartId/line-items/$itemId');
      print('🌐 Updating cart item: $uri');

      final response = await http.put(
        uri,
        headers: _storeHeaders,
        body: json.encode(updates),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Update item response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Updated cart item: ${data['cart']?['id'] ?? 'Unknown'}');
        return data['cart'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to update cart item: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error updating cart item: $e');
      throw Exception('Failed to update cart item: $e');
    }
  }

  static Future<Map<String, dynamic>> removeCartItem(String cartId, String itemId) async {
    try {
      final uri = Uri.parse('$baseUrl/store/carts/$cartId/line-items/$itemId');
      print('🌐 Removing cart item: $uri');

      final response = await http.delete(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Remove item response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Removed cart item: ${data['cart']?['id'] ?? 'Unknown'}');
        return data['cart'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to remove cart item: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error removing cart item: $e');
      throw Exception('Failed to remove cart item: $e');
    }
  }

  // ORDERS
  static Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    try {
      final uri = Uri.parse('$baseUrl/store/orders');
      print('🌐 Creating order: $uri');

      final response = await http.post(
        uri,
        headers: _storeHeaders,
        body: json.encode(orderData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Create order response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Created order: ${data['order']?['id'] ?? 'Unknown'}');
        return data['order'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to create order: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error creating order: $e');
      throw Exception('Failed to create order: $e');
    }
  }

  static Future<Map<String, dynamic>?> getOrder(String orderId) async {
    try {
      final uri = Uri.parse('$baseUrl/store/orders/$orderId');
      print('🌐 Fetching order: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Get order response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Retrieved order: ${data['order']?['id'] ?? 'Unknown'}');
        return data['order'];
      } else if (response.statusCode == 404) {
        print('❌ Order not found: $orderId');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to get order: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching order: $e');
      throw Exception('Failed to fetch order: $e');
    }
  }

  // CUSTOMERS
  static Future<Map<String, dynamic>> createCustomer(Map<String, dynamic> customerData) async {
    try {
      final uri = Uri.parse('$baseUrl/store/customers');
      print('🌐 Creating customer: $uri');

      final response = await http.post(
        uri,
        headers: _storeHeaders,
        body: json.encode(customerData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Create customer response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Created customer: ${data['customer']?['id'] ?? 'Unknown'}');
        return data['customer'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to create customer: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error creating customer: $e');
      throw Exception('Failed to create customer: $e');
    }
  }

  static Future<Map<String, dynamic>?> getCurrentCustomer() async {
    try {
      final uri = Uri.parse('$baseUrl/store/customers/me');
      print('🌐 Fetching current customer: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Get customer response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Retrieved customer: ${data['customer']?['id'] ?? 'Unknown'}');
        return data['customer'];
      } else if (response.statusCode == 401) {
        print('❌ Customer not authenticated');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to get customer: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching customer: $e');
      throw Exception('Failed to fetch customer: $e');
    }
  }

  static Future<Map<String, dynamic>> updateCustomer(Map<String, dynamic> customerData) async {
    try {
      final uri = Uri.parse('$baseUrl/store/customers/me');
      print('🌐 Updating customer: $uri');

      final response = await http.put(
        uri,
        headers: _storeHeaders,
        body: json.encode(customerData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Update customer response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Updated customer: ${data['customer']?['id'] ?? 'Unknown'}');
        return data['customer'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to update customer: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error updating customer: $e');
      throw Exception('Failed to update customer: $e');
    }
  }

  // ============================================================================
  // ADMIN API ENDPOINTS (Protected)
  // ============================================================================

  // PRODUCTS (Admin)
  static Future<List<Map<String, dynamic>>> getAdminProducts({
    int? limit,
    int? offset,
    String? categoryId,
    String? searchQuery,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (searchQuery != null) queryParams['q'] = searchQuery;

      final uri = Uri.parse('$baseUrl/admin/products')
          .replace(queryParameters: queryParams);

      print('🌐 Fetching admin products from: $uri');

      final response = await http.get(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Admin products response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received ${data['products']?.length ?? 0} admin products');
        return List<Map<String, dynamic>>.from(data['products']);
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load admin products: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching admin products: $e');
      throw Exception('Failed to fetch admin products: $e');
    }
  }

  static Future<Map<String, dynamic>> createProduct(Map<String, dynamic> productData) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/products');
      print('🌐 Creating product: $uri');

      final response = await http.post(
        uri,
        headers: _adminHeaders,
        body: json.encode(productData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Create product response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Created product: ${data['product']?['id'] ?? 'Unknown'}');
        return data['product'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to create product: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error creating product: $e');
      throw Exception('Failed to create product: $e');
    }
  }

  static Future<Map<String, dynamic>?> getAdminProductById(String productId) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/products/$productId');
      print('🌐 Fetching admin product by ID: $uri');

      final response = await http.get(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Admin product detail response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received admin product: ${data['product']?['title'] ?? 'Unknown'}');
        return data['product'];
      } else if (response.statusCode == 404) {
        print('❌ Admin product not found: $productId');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load admin product: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching admin product by ID: $e');
      throw Exception('Failed to fetch admin product: $e');
    }
  }

  static Future<Map<String, dynamic>> updateProduct(String productId, Map<String, dynamic> productData) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/products/$productId');
      print('🌐 Updating product: $uri');

      final response = await http.put(
        uri,
        headers: _adminHeaders,
        body: json.encode(productData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Update product response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Updated product: ${data['product']?['id'] ?? 'Unknown'}');
        return data['product'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to update product: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error updating product: $e');
      throw Exception('Failed to update product: $e');
    }
  }

  static Future<bool> deleteProduct(String productId) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/products/$productId');
      print('🌐 Deleting product: $uri');

      final response = await http.delete(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Delete product response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Deleted product: $productId');
        return true;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to delete product: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error deleting product: $e');
      throw Exception('Failed to delete product: $e');
    }
  }

  // ORDERS (Admin)
  static Future<List<Map<String, dynamic>>> getAdminOrders({
    int? limit,
    int? offset,
    String? status,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();
      if (status != null) queryParams['status'] = status;

      final uri = Uri.parse('$baseUrl/admin/orders')
          .replace(queryParameters: queryParams);

      print('🌐 Fetching admin orders from: $uri');

      final response = await http.get(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Admin orders response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received ${data['orders']?.length ?? 0} admin orders');
        return List<Map<String, dynamic>>.from(data['orders']);
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load admin orders: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching admin orders: $e');
      throw Exception('Failed to fetch admin orders: $e');
    }
  }

  static Future<Map<String, dynamic>?> getAdminOrderById(String orderId) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/orders/$orderId');
      print('🌐 Fetching admin order by ID: $uri');

      final response = await http.get(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Admin order detail response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received admin order: ${data['order']?['id'] ?? 'Unknown'}');
        return data['order'];
      } else if (response.statusCode == 404) {
        print('❌ Admin order not found: $orderId');
        return null;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load admin order: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching admin order by ID: $e');
      throw Exception('Failed to fetch admin order: $e');
    }
  }

  static Future<Map<String, dynamic>> updateOrder(String orderId, Map<String, dynamic> orderData) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/orders/$orderId');
      print('🌐 Updating order: $uri');

      final response = await http.put(
        uri,
        headers: _adminHeaders,
        body: json.encode(orderData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Update order response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Updated order: ${data['order']?['id'] ?? 'Unknown'}');
        return data['order'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to update order: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error updating order: $e');
      throw Exception('Failed to update order: $e');
    }
  }

  // COLLECTIONS (Admin)
  static Future<List<Map<String, dynamic>>> getAdminCollections() async {
    try {
      final uri = Uri.parse('$baseUrl/admin/collections');
      print('🌐 Fetching admin collections from: $uri');

      final response = await http.get(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Admin collections response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Received ${data['collections']?.length ?? 0} admin collections');
        return List<Map<String, dynamic>>.from(data['collections']);
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load admin collections: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching admin collections: $e');
      throw Exception('Failed to fetch admin collections: $e');
    }
  }

  static Future<Map<String, dynamic>> createCollection(Map<String, dynamic> collectionData) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/collections');
      print('🌐 Creating collection: $uri');

      final response = await http.post(
        uri,
        headers: _adminHeaders,
        body: json.encode(collectionData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Create collection response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Created collection: ${data['collection']?['id'] ?? 'Unknown'}');
        return data['collection'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to create collection: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error creating collection: $e');
      throw Exception('Failed to create collection: $e');
    }
  }

  static Future<Map<String, dynamic>> updateCollection(String collectionId, Map<String, dynamic> collectionData) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/collections/$collectionId');
      print('🌐 Updating collection: $uri');

      final response = await http.put(
        uri,
        headers: _adminHeaders,
        body: json.encode(collectionData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Update collection response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Updated collection: ${data['collection']?['id'] ?? 'Unknown'}');
        return data['collection'];
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to update collection: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error updating collection: $e');
      throw Exception('Failed to update collection: $e');
    }
  }

  static Future<bool> deleteCollection(String collectionId) async {
    try {
      final uri = Uri.parse('$baseUrl/admin/collections/$collectionId');
      print('🌐 Deleting collection: $uri');

      final response = await http.delete(uri, headers: _adminHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Delete collection response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Deleted collection: $collectionId');
        return true;
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to delete collection: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error deleting collection: $e');
      throw Exception('Failed to delete collection: $e');
    }
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  // Search products
  static Future<List<Product>> searchProducts(String query) async {
    print('🔍 Searching for: $query');
    return getProducts(searchQuery: query);
  }

  // Get products by category
  static Future<List<Product>> getProductsByCategory(String categoryId) async {
    print('📂 Getting products for category: $categoryId');
    return getProducts(categoryId: categoryId);
  }

  // Get products by collection
  static Future<List<Product>> getProductsByCollection(String collectionId) async {
    print('📂 Getting products for collection: $collectionId');
    return getProducts(collectionId: collectionId);
  }

  // Get featured products
  static Future<List<Product>> getFeaturedProducts() async {
    try {
      final uri = Uri.parse('$baseUrl/store/products').replace(
        queryParameters: {
          'limit': '10',
        },
      );
      print('🌐 Fetching featured products from: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Featured products response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        print('📦 Received ${decoded.length} featured products');

        if (decoded is List) {
          final products = <Product>[];
          for (int i = 0; i < decoded.length; i++) {
            try {
              final item = decoded[i];
              if (item is Map<String, dynamic>) {
                products.add(Product.fromMedusaJson(item));
              }
            } catch (e) {
              print('⚠️ Error processing featured product at index $i: $e');
            }
          }
          return products;
        } else if (decoded is Map && decoded['products'] is List) {
          final productsList = decoded['products'] as List;
          final products = <Product>[];
          for (int i = 0; i < productsList.length; i++) {
            try {
              final item = productsList[i];
              if (item is Map<String, dynamic>) {
                products.add(Product.fromMedusaJson(item));
              }
            } catch (e) {
              print('⚠️ Error processing featured product at index $i: $e');
            }
          }
          return products;
        } else {
          throw Exception('Unexpected API response format: ${decoded.runtimeType}');
        }
      } else {
        print('❌ Error response: ${response.body}');
        throw Exception('Failed to load featured products: ${response.statusCode}');
      }
    } catch (e) {
      print('🚨 Error fetching featured products: $e');
      throw Exception('Failed to fetch featured products: $e');
    }
  }

  // Get backend info
  static Future<Map<String, dynamic>?> getBackendInfo() async {
    try {
      final uri = Uri.parse('$baseUrl/store/products?limit=1');
      print('ℹ️ Getting backend info: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Backend info timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('ℹ️ Backend info: Found ${data['products']?.length ?? 0} products');
        return {
          'message': 'Medusa Store with ${data['products']?.length ?? 0} products'
        };
      } else {
        print('❌ Failed to get backend info: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('🚨 Error getting backend info: $e');
      return null;
    }
  }

  // Get product variant with price (using the URL structure you provided)
  static Future<Map<String, dynamic>?> getProductVariantPrice(String productId, String variantId) async {
    try {
      final uri = Uri.parse('$baseUrl/app/products/$productId/variants/$variantId');
      print('🌐 Fetching product variant price: $uri');

      final response = await http.get(uri, headers: _storeHeaders).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout - please check your backend connection');
        },
      );

      print('📡 Product variant price response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        print('📦 Received variant price data: $decoded');
        return decoded;
      } else {
        print('❌ Error response: ${response.body}');
        return null;
      }
    } catch (e) {
      print('🚨 Error fetching product variant price: $e');
      return null;
    }
  }

  // Try alternative approaches to get pricing data
  static Future<Map<String, dynamic>?> getVariantPricing(String productId, String variantId) async {
    final endpoints = [
      '$baseUrl/store/products/$productId/variants/$variantId/prices',
      '$baseUrl/store/variants/$variantId/prices',
      '$baseUrl/store/products/$productId/variants/$variantId?fields=*prices,*price_set',
    ];
    
    for (final endpoint in endpoints) {
      try {
        final uri = Uri.parse(endpoint);
        print('🔍 Trying pricing endpoint: $uri');
        
        final response = await http.get(uri, headers: _storeHeaders).timeout(
          const Duration(seconds: 5),
        );
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          print('💰 Found pricing data: $data');
          return data;
        }
      } catch (e) {
        print('⚠️ Pricing endpoint failed: $endpoint - $e');
        continue;
      }
    }
    
    return null;
  }

  // Get product with enhanced price data
  static Future<Product?> getProductWithPrices(String productId, {String? regionId}) async {
    try {
      // First get the product with region context
      final product = await getProductById(productId, regionId: regionId);
      if (product == null) return null;

      // If product has variants, try to fetch price data
      if (product.variants != null) {
        final variants = product.variants as List;
        for (int i = 0; i < variants.length; i++) {
          final variant = variants[i];
          if (variant is Map<String, dynamic> && variant['id'] != null) {
            final variantId = variant['id'];
            
            // Try multiple pricing approaches
            final priceData = await getVariantPricing(productId, variantId);
            if (priceData != null) {
              // Merge pricing data into variant
              variants[i] = {...variant, ...priceData};
            }
          }
        }
      }

      return product;
    } catch (e) {
      print('🚨 Error fetching product with prices: $e');
      return null;
    }
  }

  /// Load image with fallback mechanisms
  static Future<String?> loadImageWithFallback(String imageUrl) async {
    try {
      // First, try to validate the URL
      final uri = Uri.tryParse(imageUrl);
      if (uri == null || uri.hasAbsolutePath != true) {
        print('❌ Invalid image URL: $imageUrl');
        return null;
      }

      // Check if the image URL is accessible
      final response = await http.head(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Image request timed out', const Duration(seconds: 10));
        },
      );

      if (response.statusCode == 200) {
        // Check if the content type is an image
        final contentType = response.headers['content-type'] ?? '';
        if (contentType.startsWith('image/')) {
          print('✅ Image URL is valid: $imageUrl');
          return imageUrl;
        } else {
          print('❌ URL does not point to an image: $imageUrl (content-type: $contentType)');
          return null;
        }
      } else {
        print('❌ Image URL returned status code ${response.statusCode}: $imageUrl');
        return null;
      }
    } catch (e) {
      print('❌ Error validating image URL $imageUrl: $e');
      return null;
    }
  }

  /// Get a list of fallback image URLs for a product
  static List<String> getFallbackImages(String productTitle) {
    // Generate fallback images based on product title
    final fallbackImages = <String>[];
    
    // Add some generic product images based on common categories
    if (productTitle.toLowerCase().contains('shirt') || 
        productTitle.toLowerCase().contains('tee') || 
        productTitle.toLowerCase().contains('t-shirt')) {
      fallbackImages.addAll([
        'https://via.placeholder.com/400x400/3498db/ffffff?text=Shirt',
        'https://via.placeholder.com/400x400/2980b9/ffffff?text=Product',
        'https://picsum.photos/400/400?random=1',
      ]);
    } else if (productTitle.toLowerCase().contains('sweat') || 
               productTitle.toLowerCase().contains('hoodie')) {
      fallbackImages.addAll([
        'https://via.placeholder.com/400x400/e74c3c/ffffff?text=Sweatshirt',
        'https://via.placeholder.com/400x400/c0392b/ffffff?text=Product',
        'https://picsum.photos/400/400?random=2',
      ]);
    } else if (productTitle.toLowerCase().contains('pant') || 
               productTitle.toLowerCase().contains('short')) {
      fallbackImages.addAll([
        'https://via.placeholder.com/400x400/27ae60/ffffff?text=Pants',
        'https://via.placeholder.com/400x400/229954/ffffff?text=Product',
        'https://picsum.photos/400/400?random=3',
      ]);
    } else if (productTitle.toLowerCase().contains('shoe') || 
               productTitle.toLowerCase().contains('sneaker')) {
      fallbackImages.addAll([
        'https://via.placeholder.com/400x400/f39c12/ffffff?text=Shoes',
        'https://via.placeholder.com/400x400/e67e22/ffffff?text=Product',
        'https://picsum.photos/400/400?random=4',
      ]);
    } else {
      // Generic fallback images
      fallbackImages.addAll([
        'https://via.placeholder.com/400x400/95a5a6/ffffff?text=Product',
        'https://via.placeholder.com/400x400/7f8c8d/ffffff?text=Image',
        'https://picsum.photos/400/400?random=5',
      ]);
    }
    
    return fallbackImages;
  }

  /// Generate proxy URL for S3 images
  static String getProxyUrl(String imageUrl) {
    print('🔍 Checking if image needs proxy: $imageUrl');
    print('🔍 Image URL starts with localhost static? ${imageUrl.startsWith('http://localhost:9000/static/')}');
    
    // Check if it's a localhost static file that needs CORS handling
    if (imageUrl.startsWith('http://localhost:9000/static/')) {
      try {
        print('🔄 Converting localhost static URL to proxy...');
        // Extract the file path from the static URL
        final uri = Uri.parse(imageUrl);
        final staticPath = uri.path.replaceFirst('/static/', '');
        final encodedPath = Uri.encodeComponent(staticPath);
        final proxyUrl = '$baseUrl/store/custom?static=$encodedPath';
        print('🔄 Generated static file proxy URL: $proxyUrl');
        return proxyUrl;
      } catch (e) {
        print('❌ Error generating static proxy URL: $e');
        return imageUrl; // Fallback to original URL
      }
    }
    
    // Check if it's an S3 or remote image that needs proxying
    if (imageUrl.contains('s3.') || 
        imageUrl.contains('amazonaws.com') || 
        imageUrl.contains('cloudinary.com') || 
        imageUrl.contains('imgur.com')) {
      try {
        final encodedUrl = Uri.encodeComponent(imageUrl);
        final proxyUrl = '$baseUrl/store/custom?url=$encodedUrl';
        print('🔄 Generated proxy URL: $proxyUrl');
        return proxyUrl;
      } catch (e) {
        print('❌ Error generating proxy URL: $e');
        return imageUrl; // Fallback to original URL
      }
    }
    
    // For other direct URLs, return as-is
    print('✅ Using direct URL (no proxy needed): $imageUrl');
    return imageUrl;
  }
}

