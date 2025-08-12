import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/payment_method.dart';

class PaymentMethodProvider extends ChangeNotifier {
  List<PaymentMethod> _paymentMethods = [];
  bool _isLoading = false;
  String? _currentUserId;

  List<PaymentMethod> get paymentMethods => _paymentMethods;
  bool get isLoading => _isLoading;
  bool get hasPaymentMethods => _paymentMethods.isNotEmpty;

  PaymentMethod? get defaultPaymentMethod {
    try {
      return _paymentMethods.firstWhere((method) => method.isDefault);
    } catch (e) {
      return _paymentMethods.isNotEmpty ? _paymentMethods.first : null;
    }
  }

  void setCurrentUser(String? userId) {
    _currentUserId = userId;
    if (userId != null) {
      _loadPaymentMethods();
    } else {
      _paymentMethods.clear();
      notifyListeners();
    }
  }

  Future<void> _loadPaymentMethods() async {
    if (_currentUserId == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final paymentMethodsJson = prefs.getStringList('payment_methods_$_currentUserId') ?? [];
      
      _paymentMethods = paymentMethodsJson
          .map((json) => PaymentMethod.fromJson(jsonDecode(json)))
          .toList();

      // Sort by default first, then by creation date
      _paymentMethods.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error loading payment methods: $e');
    }
  }

  Future<void> _savePaymentMethods() async {
    if (_currentUserId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final paymentMethodsJson = _paymentMethods
          .map((method) => jsonEncode(method.toJson()))
          .toList();
      
      await prefs.setStringList('payment_methods_$_currentUserId', paymentMethodsJson);
    } catch (e) {
      debugPrint('Error saving payment methods: $e');
    }
  }

  Future<void> addPaymentMethod(PaymentMethod paymentMethod) async {
    try {
      // If this is the first payment method or marked as default, make it default
      if (_paymentMethods.isEmpty || paymentMethod.isDefault) {
        // Remove default from other payment methods
        _paymentMethods = _paymentMethods.map((p) => p.copyWith(isDefault: false)).toList();
      }

      // Generate unique ID if not provided
      final newPaymentMethod = paymentMethod.copyWith(
        id: paymentMethod.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : paymentMethod.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _paymentMethods.add(newPaymentMethod);
      
      // Sort payment methods
      _paymentMethods.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      await _savePaymentMethods();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding payment method: $e');
      rethrow;
    }
  }

  Future<void> updatePaymentMethod(PaymentMethod paymentMethod) async {
    try {
      final index = _paymentMethods.indexWhere((p) => p.id == paymentMethod.id);
      if (index != -1) {
        final updatedPaymentMethod = paymentMethod.copyWith(
          updatedAt: DateTime.now(),
        );

        // If this payment method is now default, remove default from others
        if (updatedPaymentMethod.isDefault) {
          _paymentMethods = _paymentMethods.map((p) => p.copyWith(isDefault: false)).toList();
        }

        _paymentMethods[index] = updatedPaymentMethod;
        
        // Sort payment methods
        _paymentMethods.sort((a, b) {
          if (a.isDefault && !b.isDefault) return -1;
          if (!a.isDefault && b.isDefault) return 1;
          return b.createdAt.compareTo(a.createdAt);
        });

        await _savePaymentMethods();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating payment method: $e');
      rethrow;
    }
  }

  Future<void> deletePaymentMethod(String paymentMethodId) async {
    try {
      _paymentMethods.removeWhere((method) => method.id == paymentMethodId);
      
      // If we deleted the default payment method and there are other methods, make the first one default
      if (_paymentMethods.isNotEmpty && !_paymentMethods.any((p) => p.isDefault)) {
        _paymentMethods[0] = _paymentMethods[0].copyWith(isDefault: true);
      }

      await _savePaymentMethods();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting payment method: $e');
      rethrow;
    }
  }

  Future<void> setDefaultPaymentMethod(String paymentMethodId) async {
    try {
      _paymentMethods = _paymentMethods.map((method) {
        return method.copyWith(
          isDefault: method.id == paymentMethodId,
          updatedAt: DateTime.now(),
        );
      }).toList();

      // Sort payment methods
      _paymentMethods.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      await _savePaymentMethods();
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting default payment method: $e');
      rethrow;
    }
  }

  PaymentMethod? getPaymentMethodById(String paymentMethodId) {
    try {
      return _paymentMethods.firstWhere((method) => method.id == paymentMethodId);
    } catch (e) {
      return null;
    }
  }

  void clearPaymentMethods() {
    _paymentMethods.clear();
    notifyListeners();
  }
}
