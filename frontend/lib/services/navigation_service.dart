import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/products_screen.dart';
import '../screens/search_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/order_history_screen.dart';
import '../screens/addresses_screen.dart';
import '../screens/payment_methods_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/help_screen.dart';
import '../screens/solutions_screen.dart';
import '../screens/pricing_screen.dart';
import '../screens/developers_screen.dart';


class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  
  static BuildContext? get context => navigatorKey.currentContext;
  
  // Callback for bottom navigation
  static Function(int)? _bottomNavCallback;
  
  // Set callback for bottom navigation
  static void setBottomNavCallback(Function(int) callback) {
    _bottomNavCallback = callback;
  }
  
  // Navigation methods for bottom nav (use callback if available, otherwise push new page)
  static void goHome() {
    if (_bottomNavCallback != null) {
      _bottomNavCallback!(0);
    } else {
      _navigateToPage(const HomeScreen());
    }
  }
  
  static void goToProducts() {
    if (_bottomNavCallback != null) {
      _bottomNavCallback!(1);
    } else {
      _navigateToPage(const ProductsScreen());
    }
  }
  
  static void goToSearch() {
    if (_bottomNavCallback != null) {
      _bottomNavCallback!(2);
    } else {
      _navigateToPage(const SearchScreen());
    }
  }
  
  static void goToWishlist() {
    if (_bottomNavCallback != null) {
      _bottomNavCallback!(3);
    } else {
      _navigateToPage(const WishlistScreen());
    }
  }
  
  static void goToCart() {
    if (_bottomNavCallback != null) {
      _bottomNavCallback!(4);
    } else {
      _navigateToPage(const CartScreen());
    }
  }
  
  static void goToProfile() {
    if (_bottomNavCallback != null) {
      _bottomNavCallback!(5);
    } else {
      _navigateToPage(const ProfileScreen());
    }
  }
  
  static void goToProductDetail(String productId) {
    _navigateToPage(ProductDetailScreen(productId: productId));
  }
  
  static void goToCheckout() {
    _navigateToPage(const CheckoutScreen());
  }
  
  static void goToOrders() {
    _navigateToPage(const OrderHistoryScreen());
  }
  
  static void goToAddresses() {
    _navigateToPage(const AddressesScreen());
  }
  
  static void goToPaymentMethods() {
    _navigateToPage(const PaymentMethodsScreen());
  }
  
  static void goToSettings() {
    _navigateToPage(const SettingsScreen());
  }
  
  static void goToHelp() {
    _navigateToPage(const HelpScreen());
  }
  
  static void goToSolutions() {
    _navigateToPage(const SolutionsScreen());
  }
  
  static void goToPricing() {
    _navigateToPage(const PricingScreen());
  }
  
  static void goToDevelopers() {
    _navigateToPage(const DevelopersScreen());
  }
  

  
  // Helper method to navigate to a page
  static void _navigateToPage(Widget page) {
    if (context != null) {
      Navigator.of(context!).push(
        MaterialPageRoute(builder: (context) => page),
      );
    }
  }
  
  // Back navigation
  static void goBack() {
    if (context != null && Navigator.of(context!).canPop()) {
      Navigator.of(context!).pop();
    }
  }
  
  // Replace current page
  static void replacePage(Widget page) {
    if (context != null) {
      Navigator.of(context!).pushReplacement(
        MaterialPageRoute(builder: (context) => page),
      );
    }
  }
  
  // Push and remove all previous routes
  static void pushAndRemoveUntil(Widget page) {
    if (context != null) {
      Navigator.of(context!).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => page),
        (route) => false,
      );
    }
  }
}

// Helper class for route navigation
class AppNavigation {
  static void navigate(String route) {
    switch (route) {
      case '/':
        NavigationService.goHome();
        break;
      case '/products':
        NavigationService.goToProducts();
        break;
      case '/search':
        NavigationService.goToSearch();
        break;
      case '/wishlist':
        NavigationService.goToWishlist();
        break;
      case '/cart':
        NavigationService.goToCart();
        break;
      case '/profile':
        NavigationService.goToProfile();
        break;
      case '/checkout':
        NavigationService.goToCheckout();
        break;
      case '/orders':
        NavigationService.goToOrders();
        break;
      case '/addresses':
        NavigationService.goToAddresses();
        break;
      case '/payment-methods':
        NavigationService.goToPaymentMethods();
        break;
      case '/settings':
        NavigationService.goToSettings();
        break;
      case '/help':
        NavigationService.goToHelp();
        break;
      case '/solutions':
        NavigationService.goToSolutions();
        break;
      case '/pricing':
        NavigationService.goToPricing();
        break;
      case '/developers':
        NavigationService.goToDevelopers();
        break;

      default:
        // Handle product detail routes like '/product/123'
        if (route.startsWith('/product/')) {
          final productId = route.substring('/product/'.length);
          NavigationService.goToProductDetail(productId);
        }
        break;
    }
  }
}
