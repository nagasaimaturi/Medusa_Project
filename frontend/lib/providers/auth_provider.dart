import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class User {
  final String id;
  final String email;
  final String name;
  final String? avatar;
  final String? phone;
  final Map<String, dynamic>? preferences;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    this.phone,
    this.preferences,
  });

  // Add missing getters
  String get firstName {
    final nameParts = name.split(' ');
    return nameParts.isNotEmpty ? nameParts.first : '';
  }

  String get lastName {
    final nameParts = name.split(' ');
    return nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      avatar: json['avatar'],
      phone: json['phone'],
      preferences: json['preferences'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'avatar': avatar,
      'phone': phone,
      'preferences': preferences,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? avatar,
    String? phone,
    Map<String, dynamic>? preferences,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
      preferences: preferences ?? this.preferences,
    );
  }
}

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _token;
  
  // Callback for notifying other providers when user changes
  Function(String?)? _onUserChanged;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get token => _token;
  bool get isAuthenticated => _user != null && _token != null;

  // Set callback for when user changes (to notify other providers)
  void setOnUserChangedCallback(Function(String?) callback) {
    _onUserChanged = callback;
  }

  // Notify other providers about user change
  void _notifyUserChanged(String? userId) {
    if (_onUserChanged != null) {
      _onUserChanged!(userId);
    }
  }

  // Static flag to track if we've already initialized in this app session
  static bool _hasInitializedThisSession = false;

  // Initialize auth state
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (!_hasInitializedThisSession) {
        // First initialization - clear active session to force fresh login
        // BUT keep registered users data so they can log back in
        await prefs.remove('user');
        await prefs.remove('token');
        
        _hasInitializedThisSession = true;
        
        print('🧹 Fresh app start - cleared active session');
        print('💾 Preserved user registrations for re-login');
        
        // Reset current session state
        _user = null;
        _token = null;
        _error = null;
      } else {
        // Subsequent initializations in same session - try to restore user
        final userJson = prefs.getString('user');
        final token = prefs.getString('token');
        
        if (userJson != null && token != null) {
          try {
            final userData = json.decode(userJson);
            if (userData['id'] != null && userData['email'] != null && userData['name'] != null) {
              _user = User.fromJson(userData);
              _token = token;
              _notifyUserChanged(_user?.id);
              print('🔄 Restored user session: ${_user?.email}');
            }
          } catch (e) {
            print('❌ Error restoring session: $e');
            await prefs.remove('user');
            await prefs.remove('token');
          }
        }
      }
      
    } catch (e) {
      _error = e.toString();
      print('❌ Error initializing auth: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Check against stored registered users
      final prefs = await SharedPreferences.getInstance();
      final registeredUsersJson = prefs.getString('registered_users') ?? '[]';
      final List<dynamic> registeredUsers = json.decode(registeredUsersJson);

      // Find user with matching email and password
      Map<String, dynamic>? matchedUser;
      for (var userData in registeredUsers) {
        if (userData['email'] == email && userData['password'] == password) {
          matchedUser = userData;
          break;
        }
      }

      // Check for demo account (but don't auto-login with it)
      if (matchedUser == null && email == 'demo@example.com' && password == 'password') {
        matchedUser = {
          'id': 'demo_user_1',
          'email': email,
          'name': 'Demo User',
          'avatar': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
          'phone': '+1234567890',
          'preferences': {
            'theme': 'light',
            'notifications': true,
            'language': 'en',
          },
        };
      }

      if (matchedUser != null) {
        _user = User(
          id: matchedUser['id'],
          email: matchedUser['email'],
          name: matchedUser['name'],
          avatar: matchedUser['avatar'],
          phone: matchedUser['phone'],
          preferences: Map<String, dynamic>.from(matchedUser['preferences'] ?? {}),
        );
        _token = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';

        // Save to local storage
        await _saveToLocalStorage();

        _notifyUserChanged(_user?.id); // Notify other providers
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        throw Exception('Invalid email or password');
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign up
  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Check if user already exists
      final prefs = await SharedPreferences.getInstance();
      final registeredUsersJson = prefs.getString('registered_users') ?? '[]';
      List<dynamic> registeredUsers = json.decode(registeredUsersJson);

      // Check for duplicate email
      for (var userData in registeredUsers) {
        if (userData['email'] == email) {
          throw Exception('An account with this email already exists');
        }
      }

      // Create new user data
      final userId = DateTime.now().millisecondsSinceEpoch.toString();
      final newUserData = {
        'id': userId,
        'email': email,
        'name': name,
        'password': password, // Store password for sign-in validation
        'avatar': null,
        'phone': null,
        'preferences': {
          'theme': 'light',
          'notifications': true,
          'language': 'en',
        },
      };

      // Add to registered users list
      registeredUsers.add(newUserData);
      await prefs.setString('registered_users', json.encode(registeredUsers));

      // Create user object (without password for security)
      _user = User(
        id: userId,
        email: email,
        name: name,
        avatar: null,
        phone: null,
        preferences: {
          'theme': 'light',
          'notifications': true,
          'language': 'en',
        },
      );
      _token = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';

      // Save current user to local storage
      await _saveToLocalStorage();

      _notifyUserChanged(_user?.id); // Notify other providers
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      await prefs.remove('token');

      _user = null;
      _token = null;
      _error = null;
      _notifyUserChanged(null); // Notify other providers that user logged out
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? avatar,
    Map<String, dynamic>? preferences,
  }) async {
    if (_user == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      _user = _user!.copyWith(
        name: name,
        phone: phone,
        avatar: avatar,
        preferences: preferences,
      );

      // Save to local storage
      await _saveToLocalStorage();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Change password
  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    if (_user == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock password change - replace with actual API call
      if (currentPassword == 'password') {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        throw Exception('Current password is incorrect');
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock forgot password - replace with actual API call
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Save to local storage
  Future<void> _saveToLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_user != null) {
        await prefs.setString('user', json.encode(_user!.toJson()));
      }
      if (_token != null) {
        await prefs.setString('token', _token!);
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final registeredUsersJson = prefs.getString('registered_users') ?? '[]';
      final List<dynamic> registeredUsers = json.decode(registeredUsersJson);

      for (var userData in registeredUsers) {
        if (userData['email'] == email) {
          return true;
        }
      }
      
      // Also check demo account
      return email == 'demo@example.com';
    } catch (e) {
      return false;
    }
  }

  // Get all registered users (for debugging)
  Future<List<Map<String, dynamic>>> getRegisteredUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final registeredUsersJson = prefs.getString('registered_users') ?? '[]';
      final List<dynamic> registeredUsers = json.decode(registeredUsersJson);
      return registeredUsers.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  // Clear all registered users (for testing)
  Future<void> clearAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('registered_users');
      await signOut(); // Also sign out current user
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Force clear authentication data (for debugging/fixing issues)
  Future<void> forceSignOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      await prefs.remove('token');
      await prefs.remove('registered_users'); // Also clear any demo/test data
      
      _user = null;
      _token = null;
      _error = null;
      _notifyUserChanged(null);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
