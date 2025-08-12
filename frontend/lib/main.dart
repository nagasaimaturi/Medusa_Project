import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'screens/products_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/wishlist_screen.dart';
import 'screens/search_screen.dart';
import 'widgets/bottom_nav_bar.dart';
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/wishlist_provider.dart';
import 'providers/order_provider.dart';
import 'providers/search_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/address_provider.dart';
import 'providers/payment_method_provider.dart';
import 'utils/app_colors.dart';
import 'utils/app_theme.dart';
import 'services/navigation_service.dart';
import 'services/share_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize SharedPreferences
  await SharedPreferences.getInstance();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configure sharing service with your store URL
  // You can change this to your actual domain when deployed
  ShareService.setBaseUrl('https://yourstore.com');
  // For development, you might want to use:
  // ShareService.setBaseUrl('http://localhost:61690');

  runApp(const MedusaApp());
}

class MedusaApp extends StatelessWidget {
  const MedusaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => PaymentMethodProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Medusa Commerce',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            navigatorKey: NavigationService.navigatorKey,
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _isInitialized = false;

  // List of screens to navigate between
  final List<Widget> _screens = [
    const HomeScreen(),
    const ProductsScreen(),
    const SearchScreen(),
    const WishlistScreen(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Register bottom navigation callback
    NavigationService.setBottomNavCallback((index) {
      setState(() {
        _currentIndex = index;
      });
    });
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Add a small delay to show the loading screen
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    try {
      // Wait for the widget to be fully built before accessing providers
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        try {
          // Get providers from context
          final productProvider = context.read<ProductProvider>();
          final cartProvider = context.read<CartProvider>();
          final authProvider = context.read<AuthProvider>();
          final orderProvider = context.read<OrderProvider>();
          final wishlistProvider = context.read<WishlistProvider>();
          final addressProvider = context.read<AddressProvider>();
          final paymentMethodProvider = context.read<PaymentMethodProvider>();

          // Set up user change callback to notify other providers
          authProvider.setOnUserChangedCallback((String? userId) {
            if (mounted) {
              try {
                cartProvider.setCurrentUser(userId);
                orderProvider.setCurrentUser(userId);
                wishlistProvider.setCurrentUser(userId);
                addressProvider.setCurrentUser(userId);
                paymentMethodProvider.setCurrentUser(userId);
                print(
                    '🔄 User changed to: ${userId ?? "null"} - all providers updated');
              } catch (e) {
                print('❌ Error in user change callback: $e');
              }
            }
          });

          // Initialize auth first - clear any stale data on first run
          await authProvider.initialize();
          print('✅ Auth provider initialized');

          if (!mounted) return;

          // Load real data from API
          await productProvider.initializeWithApiDataOnly();
          print('✅ Product provider initialized with real backend data');

          if (!mounted) return;

          // Initialize cart
          await cartProvider.initializeCart();
          print('✅ Cart provider initialized');

          print('✅ App fully initialized');

          if (mounted) {
            setState(() {
              _isInitialized = true;
            });
          }
        } catch (e) {
          print('❌ Error initializing app: $e');
          if (mounted) {
            setState(() {
              _isInitialized = true;
            });
          }
        }
      });
    } catch (e) {
      print('❌ Error in _initializeApp: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.shopping_bag,
                  color: AppColors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),

              // App Title
              Text(
                'Medusa Commerce',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // Loading message
              Text(
                'Connecting to backend...',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),

              // Loading indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              const SizedBox(height: 16),

              // Connection status
              Consumer<ProductProvider>(
                builder: (context, productProvider, child) {
                  return Text(
                    productProvider.connectionStatus,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
