import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/address.dart';

class AddressProvider extends ChangeNotifier {
  List<Address> _addresses = [];
  bool _isLoading = false;
  String? _currentUserId;

  List<Address> get addresses => _addresses;
  bool get isLoading => _isLoading;
  bool get hasAddresses => _addresses.isNotEmpty;

  Address? get defaultAddress {
    try {
      return _addresses.firstWhere((address) => address.isDefault);
    } catch (e) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  void setCurrentUser(String? userId) {
    _currentUserId = userId;
    if (userId != null) {
      _loadAddresses();
    } else {
      _addresses.clear();
      notifyListeners();
    }
  }

  Future<void> _loadAddresses() async {
    if (_currentUserId == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final addressesJson = prefs.getStringList('addresses_$_currentUserId') ?? [];
      
      _addresses = addressesJson
          .map((json) => Address.fromJson(jsonDecode(json)))
          .toList();

      // Sort by default first, then by creation date
      _addresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error loading addresses: $e');
    }
  }

  Future<void> _saveAddresses() async {
    if (_currentUserId == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final addressesJson = _addresses
          .map((address) => jsonEncode(address.toJson()))
          .toList();
      
      await prefs.setStringList('addresses_$_currentUserId', addressesJson);
    } catch (e) {
      debugPrint('Error saving addresses: $e');
    }
  }

  Future<void> addAddress(Address address) async {
    try {
      // If this is the first address or marked as default, make it default
      if (_addresses.isEmpty || address.isDefault) {
        // Remove default from other addresses
        _addresses = _addresses.map((a) => a.copyWith(isDefault: false)).toList();
      }

      // Generate unique ID if not provided
      final newAddress = address.copyWith(
        id: address.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : address.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _addresses.add(newAddress);
      
      // Sort addresses
      _addresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      await _saveAddresses();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding address: $e');
      rethrow;
    }
  }

  Future<void> updateAddress(Address address) async {
    try {
      final index = _addresses.indexWhere((a) => a.id == address.id);
      if (index != -1) {
        final updatedAddress = address.copyWith(
          updatedAt: DateTime.now(),
        );

        // If this address is now default, remove default from others
        if (updatedAddress.isDefault) {
          _addresses = _addresses.map((a) => a.copyWith(isDefault: false)).toList();
        }

        _addresses[index] = updatedAddress;
        
        // Sort addresses
        _addresses.sort((a, b) {
          if (a.isDefault && !b.isDefault) return -1;
          if (!a.isDefault && b.isDefault) return 1;
          return b.createdAt.compareTo(a.createdAt);
        });

        await _saveAddresses();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating address: $e');
      rethrow;
    }
  }

  Future<void> deleteAddress(String addressId) async {
    try {
      _addresses.removeWhere((address) => address.id == addressId);
      
      // If we deleted the default address and there are other addresses, make the first one default
      if (_addresses.isNotEmpty && !_addresses.any((a) => a.isDefault)) {
        _addresses[0] = _addresses[0].copyWith(isDefault: true);
      }

      await _saveAddresses();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting address: $e');
      rethrow;
    }
  }

  Future<void> setDefaultAddress(String addressId) async {
    try {
      _addresses = _addresses.map((address) {
        return address.copyWith(
          isDefault: address.id == addressId,
          updatedAt: DateTime.now(),
        );
      }).toList();

      // Sort addresses
      _addresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      await _saveAddresses();
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting default address: $e');
      rethrow;
    }
  }

  Address? getAddressById(String addressId) {
    try {
      return _addresses.firstWhere((address) => address.id == addressId);
    } catch (e) {
      return null;
    }
  }

  void clearAddresses() {
    _addresses.clear();
    notifyListeners();
  }
}
