# Medusa Flutter Frontend

A modern e-commerce Flutter application integrated with Medusa backend. This application provides a complete shopping experience with beautiful UI and smooth user interactions.

## 🚀 Quick Start

### Prerequisites
- Flutter 3.0+ installed
- Dart SDK 3.0+
- Android Studio / VS Code
- Medusa backend running on `http://localhost:9000`

### Installation

1. **Navigate to frontend directory**:
   ```bash
   cd frontend
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the application**:
   ```bash
   flutter run
   ```

## 📱 Features

### Core Features
- ✅ **Product Browsing**: Browse products with categories and search
- ✅ **Product Details**: View detailed product information with images
- ✅ **Shopping Cart**: Add/remove items, update quantities
- ✅ **Wishlist**: Save favorite products
- ✅ **Order Management**: Track order history and status
- ✅ **User Profile**: Manage user information and preferences

### UI/UX Features
- 🎨 **Modern Design**: Material Design 3 with custom theming
- 🌙 **Dark/Light Mode**: Theme switching capability
- 📱 **Responsive Layout**: Adapts to different screen sizes
- ⏳ **Loading States**: Smooth loading animations
- ⚠️ **Error Handling**: User-friendly error messages
- 🔄 **Pull to Refresh**: Refresh data with pull gesture

## 🏗️ Architecture

### State Management
- **Provider Pattern**: Using `provider` package for state management
- **ChangeNotifier**: Reactive state updates
- **MultiProvider**: Multiple providers for different features

### Navigation
- **Go Router**: Declarative routing with nested routes
- **Shell Route**: Bottom navigation with persistent state
- **Deep Linking**: Support for deep links to products

### Data Layer
- **API Service**: Centralized API communication
- **Models**: Type-safe data models
- **Local Storage**: Hive for offline data, SharedPreferences for settings

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── product.dart         # Product model
│   ├── cart_item.dart       # Cart item model
│   ├── order.dart           # Order model
│   └── wishlist_item.dart   # Wishlist item model
├── providers/               # State management
│   ├── product_provider.dart
│   ├── cart_provider.dart
│   ├── auth_provider.dart
│   ├── wishlist_provider.dart
│   ├── order_provider.dart
│   └── search_provider.dart
├── screens/                 # UI screens
│   ├── home_screen.dart
│   ├── products_screen.dart
│   ├── product_detail_screen.dart
│   ├── cart_screen.dart
│   ├── checkout_screen.dart
│   ├── profile_screen.dart
│   ├── search_screen.dart
│   ├── wishlist_screen.dart
│   └── order_history_screen.dart
├── services/               # API services
│   └── api_service.dart
├── utils/                  # Utilities
│   ├── app_colors.dart
│   ├── app_theme.dart
│   └── constants.dart
└── widgets/               # Reusable widgets
    ├── product_card.dart
    ├── category_card.dart
    ├── cart_item_card.dart
    ├── bottom_nav_bar.dart
    ├── loading_widget.dart
    └── error_widget.dart
```

## 🔌 API Integration

### Configuration
The app connects to Medusa backend at `http://localhost:9000`. Update the base URL in `lib/services/api_service.dart` for production:

```dart
static const String baseUrl = 'http://localhost:9000';
```

### Authentication
API keys are configured in `api_service.dart`:
```dart
static const String apiKey = 'your_api_key_here';
static const String publishableKey = 'your_publishable_key_here';
```

### Key Endpoints
- **Products**: `/store/products`
- **Collections**: `/store/collections`
- **Carts**: `/store/carts`
- **Orders**: `/store/orders`
- **Health Check**: `/health`

## 🎨 UI Components

### Screens
- **HomeScreen**: Landing page with featured products
- **ProductsScreen**: Product grid with filtering
- **ProductDetailScreen**: Detailed product view
- **CartScreen**: Shopping cart management
- **CheckoutScreen**: Order completion
- **ProfileScreen**: User account management
- **SearchScreen**: Product search functionality
- **WishlistScreen**: Saved products
- **OrderHistoryScreen**: Past orders

### Widgets
- **ProductCard**: Product display component
- **CategoryCard**: Category display component
- **CartItemCard**: Cart item component
- **BottomNavBar**: Navigation bar
- **LoadingWidget**: Loading state component
- **ErrorWidget**: Error state component

## 🔧 Development

### Adding New Features

1. **Create Model** (if needed):
   ```dart
   // lib/models/new_model.dart
   class NewModel {
     final String id;
     final String name;
     
     NewModel({required this.id, required this.name});
     
     factory NewModel.fromJson(Map<String, dynamic> json) {
       return NewModel(
         id: json['id'],
         name: json['name'],
       );
     }
   }
   ```

2. **Update API Service**:
   ```dart
   // lib/services/api_service.dart
   static Future<List<NewModel>> getNewData() async {
     // API implementation
   }
   ```

3. **Create Provider**:
   ```dart
   // lib/providers/new_provider.dart
   class NewProvider with ChangeNotifier {
     List<NewModel> _data = [];
     
     List<NewModel> get data => _data;
     
     Future<void> fetchData() async {
       // Implementation
     }
   }
   ```

4. **Create UI**:
   ```dart
   // lib/screens/new_screen.dart
   class NewScreen extends StatelessWidget {
     @override
     Widget build(BuildContext context) {
       return Scaffold(
         // UI implementation
       );
     }
   }
   ```

5. **Update Routes**:
   ```dart
   // lib/main.dart
   GoRoute(
     path: '/new',
     builder: (context, state) => NewScreen(),
   ),
   ```

### State Management

#### Using Providers
```dart
// Access provider
final productProvider = context.read<ProductProvider>();

// Listen to changes
Consumer<ProductProvider>(
  builder: (context, provider, child) {
    return Text('${provider.products.length} products');
  },
)
```

#### Adding New Provider
```dart
// lib/main.dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => NewProvider()),
    // ... other providers
  ],
  child: MaterialApp.router(
    // ... app configuration
  ),
)
```

### Theming

#### Colors
Define colors in `lib/utils/app_colors.dart`:
```dart
class AppColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color secondary = Color(0xFF1976D2);
  // ... more colors
}
```

#### Theme
Configure themes in `lib/utils/app_theme.dart`:
```dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.primary,
      // ... theme configuration
    );
  }
}
```

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
```dart
testWidgets('Product card displays correctly', (WidgetTester tester) async {
  await tester.pumpWidget(ProductCard(product: mockProduct));
  expect(find.text('Product Name'), findsOneWidget);
});
```

### Integration Tests
```bash
flutter test integration_test/
```

## 🚀 Building

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 📊 Performance

### Optimization Tips
- **Image Caching**: Use `cached_network_image` for better performance
- **Lazy Loading**: Load data on demand
- **State Optimization**: Minimize unnecessary rebuilds
- **Memory Management**: Dispose controllers and listeners

### Debugging
- **Flutter Inspector**: Use DevTools for widget inspection
- **Performance Overlay**: Enable with `flutter run --profile`
- **Network Inspector**: Monitor API calls in DevTools

## 🐛 Troubleshooting

### Common Issues

#### Build Errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

#### API Connection Issues
- Check if Medusa backend is running
- Verify API URL in `api_service.dart`
- Check network connectivity

#### State Management Issues
- Ensure providers are properly registered
- Check for memory leaks
- Verify state updates are calling `notifyListeners()`

### Debug Mode
Enable debug logging:
```dart
// In api_service.dart
print('🌐 API Request: $uri');
print('📡 Response: ${response.statusCode}');
```

## 📱 Platform Support

- ✅ **Android**: API level 21+
- ✅ **iOS**: iOS 11.0+
- ✅ **Web**: Modern browsers
- ⏳ **Desktop**: Windows, macOS, Linux (experimental)

## 🔄 Version Control

### Git Hooks
- Pre-commit: Format code with `dart format`
- Pre-push: Run tests

### Branching Strategy
- `main`: Production-ready code
- `develop`: Development branch
- `feature/*`: Feature branches
- `hotfix/*`: Hotfix branches

## 📄 License

This project is licensed under the MIT License.

---

**Happy Flutter Development! 🚀**
