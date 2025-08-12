import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/order.dart';
import '../services/api_service.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  String? _currentUserId;

  // Getters
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Set current user (call this when user logs in/out)
  void setCurrentUser(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _orders.clear(); // Clear current orders when user changes
      if (userId != null) {
        loadOrders(); // Load orders for new user
      }
      notifyListeners();
    }
  }

  // Load orders from local storage for current user
  Future<void> loadOrders() async {
    if (_currentUserId == null) {
      print('⚠️ No current user, skipping order load');
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userOrdersKey = 'user_orders_$_currentUserId';
      final ordersJson = prefs.getString(userOrdersKey) ?? '[]';
      final List<dynamic> ordersList = json.decode(ordersJson);

      _orders = ordersList.map((orderJson) {
        return Order.fromJson(orderJson);
      }).toList();

      // Sort orders by creation date (newest first)
      _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _isLoading = false;
      notifyListeners();

      print(
          '📦 Loaded ${_orders.length} orders for user $_currentUserId from local storage');
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      print('❌ Error loading orders: $e');
    }
  }

  // Get order by ID from backend
  Future<Order?> getOrderById(String orderId) async {
    try {
      final orderData = await ApiService.getOrder(orderId);
      if (orderData != null) {
        return Order.fromJson(orderData);
      }
      return null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      print('❌ Error getting order by ID: $e');
      return null;
    }
  }

  // Create new order and store locally
  Future<Order?> createOrder(Map<String, dynamic> orderData) async {
    try {
      // Create order object with frontend data
      final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';
      final displayId = _orders.length + 1000;

      // Calculate totals
      double subtotal = 0;
      final items = <OrderItem>[];

      for (var item in orderData['items']) {
        final orderItem = OrderItem(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_${items.length}',
          title: item['title'] ?? 'Product',
          quantity: item['quantity'] ?? 1,
          unitPrice: (item['unit_price'] ?? 0).toDouble(),
          total: (item['quantity'] ?? 1) * (item['unit_price'] ?? 0).toDouble(),
          thumbnail: item['thumbnail'],
          color: item['color'], // Use actual selected color
          size: item['size'], // Use actual selected size
        );
        items.add(orderItem);
        subtotal += orderItem.total;
      }

      // Create shipping address
      final shippingAddr = orderData['shipping_address'];
      final shippingAddress = ShippingAddress(
        id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
        firstName: shippingAddr['first_name'],
        lastName: shippingAddr['last_name'],
        address1: shippingAddr['address_1'],
        city: shippingAddr['city'],
        postalCode: shippingAddr['postal_code'],
        countryCode: shippingAddr['country_code'],
      );

      // Create billing address
      final billingAddr = orderData['billing_address'];
      final billingAddress = BillingAddress(
        id: 'addr_${DateTime.now().millisecondsSinceEpoch}_billing',
        firstName: billingAddr['first_name'],
        lastName: billingAddr['last_name'],
        address1: billingAddr['address_1'],
        city: billingAddr['city'],
        postalCode: billingAddr['postal_code'],
        countryCode: billingAddr['country_code'],
      );

      // Calculate totals
      const double taxRate = 0.1; // 10% tax
      const double shippingCost = 9.99; // Standard shipping
      final double taxTotal = subtotal * taxRate;
      final double total = subtotal + taxTotal + shippingCost;

      final newOrder = Order(
        id: orderId,
        displayId: displayId.toString(),
        status: 'pending',
        fulfillmentStatus: 'not_fulfilled',
        paymentStatus: 'captured',
        total: total,
        subtotal: subtotal,
        taxTotal: taxTotal,
        shippingTotal: shippingCost,
        discountTotal: 0.0,
        currencyCode: 'USD',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: items,
        shippingAddress: shippingAddress,
        billingAddress: billingAddress,
        payments: [
          Payment(
            id: 'payment_${DateTime.now().millisecondsSinceEpoch}',
            providerId:
                orderData['payment_method']['provider_id'] ?? 'credit_card',
            amount: total,
            currencyCode: 'USD',
            status: 'captured',
          ),
        ],
        fulfillments: [],
      );

      // Add to local list
      _orders.insert(0, newOrder);

      // Save to local storage
      await _saveOrdersToLocal();

      notifyListeners();
      print('✅ Created new order: ${newOrder.id}');
      return newOrder;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      print('❌ Error creating order: $e');
      return null;
    }
  }

  // Update order
  Future<bool> updateOrder(String orderId, Map<String, dynamic> updates) async {
    try {
      final updatedOrderData = await ApiService.updateOrder(orderId, updates);
      final updatedOrder = Order.fromJson(updatedOrderData);

      // Update the order in the list
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        _orders[index] = updatedOrder;
        notifyListeners();
        print('✅ Updated order: $orderId');
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      print('❌ Error updating order: $e');
      return false;
    }
  }

  // Refresh orders
  Future<void> refresh() async {
    await loadOrders();
  }

  // Save orders to local storage for current user
  Future<void> _saveOrdersToLocal() async {
    if (_currentUserId == null) {
      print('⚠️ No current user, skipping order save');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final userOrdersKey = 'user_orders_$_currentUserId';
      final ordersJson =
          json.encode(_orders.map((order) => order.toJson()).toList());
      await prefs.setString(userOrdersKey, ordersJson);
      print(
          '💾 Saved ${_orders.length} orders for user $_currentUserId to local storage');
    } catch (e) {
      print('❌ Error saving orders to local storage: $e');
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get order by ID from local storage
  Order? getLocalOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }
}
