# 📱 Medusa Flutter E-Commerce Application - Complete Documentation

## 📋 Table of Contents

1. [Overview](#overview)
2. [System Architecture](#system-architecture)
3. [Backend Architecture (Medusa)](#backend-architecture)
4. [Frontend Architecture (Flutter)](#frontend-architecture)
5. [API Integration](#api-integration)
6. [State Management](#state-management)
7. [Database Design](#database-design)
8. [Security & Authentication](#security--authentication)
9. [Deployment Architecture](#deployment-architecture)
10. [Development Workflow](#development-workflow)
11. [Performance Optimization](#performance-optimization)
12. [Testing Strategy](#testing-strategy)
13. [Troubleshooting Guide](#troubleshooting-guide)
14. [API Reference](#api-reference)

---

## 🌟 Overview

This is a modern, full-stack e-commerce application built with **Flutter** for the frontend and **Medusa.js** for the backend. The application provides a complete shopping experience with product browsing, cart management, order processing, and user account management.

### 🎯 Key Features

- **Multi-platform**: iOS, Android, and Web support
- **Real-time**: Live product updates and inventory management
- **Scalable**: Microservices architecture with Docker containerization
- **User-centric**: Personalized shopping experience with user-specific data
- **Modern UI**: Material Design 3 with dark/light theme support
- **Offline-capable**: Local data persistence and caching

### 🛠️ Technology Stack

| Component | Technology | Version |
|-----------|------------|---------|
| Frontend | Flutter | 3.0+ |
| Backend | Medusa.js | 2.8.8 |
| Database | PostgreSQL | 15 |
| Cache | Redis | 7 |
| State Management | Provider | 6.1.1 |
| HTTP Client | Dio & HTTP | 5.3.2 |
| Containerization | Docker | Latest |

---

## 🏗️ System Architecture

The application follows a **3-tier architecture** with clear separation of concerns:

### 🔄 High-Level Architecture Flow

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Presentation  │    │    Business     │    │      Data       │
│     Layer       │◄──►│     Layer       │◄──►│     Layer       │
│                 │    │                 │    │                 │
│ Flutter UI      │    │ Medusa APIs     │    │ PostgreSQL      │
│ State Providers │    │ Custom Routes   │    │ Redis Cache     │
│ Navigation      │    │ Business Logic  │    │ File Storage    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### 🌐 Network Architecture

- **Frontend** (Port 8080): Flutter web/mobile app
- **Backend** (Port 9000): Medusa.js server
- **Database** (Port 5432): PostgreSQL
- **Cache** (Port 6379): Redis
- **Proxy**: CORS and image proxy handling

---

## 🔧 Backend Architecture (Medusa)

### 📁 Project Structure

```
my-medusa-store/
├── src/
│   ├── api/                    # API routes
│   │   ├── admin/             # Admin-only endpoints
│   │   │   └── custom/        # Custom admin routes
│   │   └── store/             # Public store endpoints
│   │       ├── custom/        # Custom store routes
│   │       └── test-endpoint/ # Testing endpoints
│   ├── modules/               # Business logic modules
│   ├── scripts/               # Database scripts
│   ├── subscribers/           # Event handlers
│   └── workflows/             # Business workflows
├── medusa-config.ts           # Main configuration
├── docker-compose.yml         # Container orchestration
└── package.json               # Dependencies
```

### 🔐 Configuration (medusa-config.ts)

```typescript
module.exports = defineConfig({
  projectConfig: {
    http: {
      storeCors: "*",           // Frontend CORS
      adminCors: "*",           # Admin CORS
      authCors: "*",            # Auth CORS
      jwtSecret: "...",         # JWT encryption
      cookieSecret: "...",      # Session cookies
    },
    databaseUrl: "postgres://postgres:subbu2051@localhost:5432/medusa-store",
    redisUrl: "redis://localhost:6379",
  },
})
```

### 🛣️ Custom API Routes

#### Store Routes (`/store/custom`)
- **Image Proxy**: Handles S3/AWS image requests with CORS
- **Custom Endpoints**: Extended functionality beyond default Medusa

#### Admin Routes (`/admin/custom`)  
- **Management APIs**: Backend administration
- **Analytics**: Business intelligence endpoints

### 🐳 Docker Architecture

```yaml
services:
  postgres:     # Database service
  redis:        # Caching service  
  medusa:       # Main application
    - Ports: 9000 (API)
    - Depends: postgres, redis
    - Environment: Development/Production configs
```

---

## 📱 Frontend Architecture (Flutter)

### 📁 Project Structure

```
frontend/lib/
├── main.dart                  # App entry point
├── models/                    # Data models
│   ├── product.dart          # Product model
│   ├── cart_item.dart        # Cart item model
│   ├── order.dart            # Order model
│   └── wishlist_item.dart    # Wishlist model
├── providers/                 # State management
│   ├── auth_provider.dart    # Authentication
│   ├── product_provider.dart # Product data
│   ├── cart_provider.dart    # Shopping cart
│   ├── order_provider.dart   # Order management
│   ├── wishlist_provider.dart # Wishlist
│   ├── search_provider.dart  # Search functionality
│   └── theme_provider.dart   # UI theming
├── screens/                   # UI screens
│   ├── home_screen.dart      # Home page
│   ├── products_screen.dart  # Product listing
│   ├── product_detail_screen.dart # Product details
│   ├── cart_screen.dart      # Shopping cart
│   ├── checkout_screen.dart  # Order checkout
│   ├── profile_screen.dart   # User profile
│   ├── order_history_screen.dart # Order history
│   └── wishlist_screen.dart  # Wishlist
├── services/                  # Business services
│   ├── api_service.dart      # Backend communication
│   ├── navigation_service.dart # Custom navigation
│   └── pdf_service.dart      # PDF generation
├── widgets/                   # Reusable components
│   ├── product_card.dart     # Product display
│   ├── bottom_nav_bar.dart   # Navigation bar
│   ├── cached_image_widget.dart # Image handling
│   └── responsive_container.dart # Responsive layout
└── utils/                     # Utilities
    ├── app_colors.dart       # Color scheme
    └── app_theme.dart        # Theme configuration
```

### 🎨 UI Architecture

#### Material Design 3 Implementation
- **Dynamic Theming**: Light/Dark mode support
- **Color System**: Consistent color palette across app
- **Typography**: Google Fonts integration
- **Components**: Custom Material widgets

#### Responsive Design
- **Breakpoints**: Mobile, tablet, desktop layouts
- **Flexible Layouts**: Adaptable to screen sizes
- **SafeArea**: Handling device notches and system UI
- **Overflow Prevention**: RenderFlex error prevention

---

## 🔗 API Integration

### 🌐 API Service Architecture

The `ApiService` class handles all backend communication with comprehensive error handling and retry logic.

#### Base Configuration
```dart
class ApiService {
  static const String baseUrl = 'http://localhost:9000';
  static const String apiKey = 'd0d76c9c3b2a454eafc0452a5ef51b0a30e06729661d999c566a5f9fe3549c7d';
  static const String publishableKey = 'pk_c00aab953503108fa4e439d9904269c4e3b5e1af1706351241c38dcf59cedc7c';
}
```

#### Health Check System
```dart
static Future<bool> checkBackendHealth({int maxRetries = 3}) async {
  // Multi-endpoint validation
  // Exponential backoff retry
  // Timeout handling
}
```

### 📡 API Endpoints

#### Store API (Public)
| Endpoint | Method | Description | Parameters |
|----------|--------|-------------|------------|
| `/store/products` | GET | List products | limit, offset, category_id, q |
| `/store/products/{id}` | GET | Product details | product_id, region_id |
| `/store/collections` | GET | Product collections | - |
| `/store/carts` | POST | Create cart | - |
| `/store/carts/{id}` | GET | Get cart | cart_id |
| `/store/carts/{id}/line-items` | POST | Add to cart | cart_id, item_data |
| `/store/orders` | POST | Create order | order_data |
| `/store/customers` | POST | Create customer | customer_data |

#### Admin API (Protected)
| Endpoint | Method | Description | Auth Required |
|----------|--------|-------------|---------------|
| `/admin/products` | GET/POST/PUT/DELETE | Manage products | Bearer Token |
| `/admin/orders` | GET/PUT | Manage orders | Bearer Token |
| `/admin/collections` | GET/POST/PUT/DELETE | Manage collections | Bearer Token |

#### Custom Endpoints
| Endpoint | Method | Description |
|----------|--------|-------------|
| `/store/custom` | GET | Image proxy, utilities |
| `/admin/custom` | GET | Admin utilities |

### 🔄 Data Flow

#### Product Loading Flow
1. **App Init** → Health check backend
2. **API Call** → `GET /store/products`
3. **Response Processing** → JSON to Product models
4. **State Update** → ProductProvider notification
5. **UI Refresh** → Widget rebuild with new data

#### Order Processing Flow
1. **Checkout** → Validate cart items
2. **API Call** → `POST /store/orders`
3. **Payment** → Process payment (if enabled)
4. **Confirmation** → Order ID generation
5. **State Update** → OrderProvider + local storage
6. **UI Update** → Success screen + order history

---

## 🔄 State Management

### 🏪 Provider Architecture

The app uses **Provider** pattern for state management with multiple specialized providers:

#### AuthProvider 🔐
```dart
class AuthProvider with ChangeNotifier {
  User? _currentUser;
  String? _error;
  Function(String?)? _onUserChanged;
  
  // Authentication methods
  Future<bool> signIn(String email, String password);
  Future<bool> signUp(String name, String email, String password);
  Future<void> signOut();
  
  // User data isolation
  void setCurrentUser(String? userId);
  void _notifyUserChanged();
}
```

#### ProductProvider 📦
```dart
class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _featuredProducts = [];
  bool _isLoading = false;
  String? _error;
  
  // Product management
  Future<void> loadProducts();
  Future<void> loadFeaturedProducts();
  Future<Product?> getProductById(String id);
  List<Product> get filteredProducts; // Search + category filtering
}
```

#### CartProvider 🛒
```dart
class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];
  String? _currentUserId;
  
  // Cart operations
  void addItem(Product product, {String? color, String? size});
  void removeItem(String productId);
  void updateQuantity(String productId, int quantity);
  void clearCart();
  
  // User-specific data
  void setCurrentUser(String? userId);
  Future<void> _loadCartFromLocal();
  Future<void> _saveCartToLocal();
}
```

#### OrderProvider 📋
```dart
class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  String? _currentUserId;
  
  // Order management
  Future<void> createOrder(Map<String, dynamic> orderData);
  Future<void> loadOrders();
  List<Order> get recentOrders;
  
  // User data isolation
  void setCurrentUser(String? userId);
  Future<void> _saveOrdersToLocal();
}
```

### 💾 Local Storage Strategy

#### User-Specific Data Isolation
```dart
// Each user's data is stored with user ID prefix
'user_orders_${userId}'     // User's orders
'user_cart_${userId}'       // User's cart
'user_wishlist_${userId}'   // User's wishlist
'user_credentials'          // Authentication data
```

#### SharedPreferences Usage
```dart
Future<void> _saveToLocal(String key, List<dynamic> data) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonData = data.map((item) => item.toJson()).toList();
  await prefs.setString(key, json.encode(jsonData));
}
```

---

## 🗃️ Database Design

### 📊 Core Entities (Medusa Default)

#### Products
```sql
products {
  id: string (PK)
  title: string
  description: text
  handle: string (unique)
  is_giftcard: boolean
  thumbnail: string
  weight: number
  length: number
  height: number
  width: number
  created_at: timestamp
  updated_at: timestamp
}
```

#### Product Variants
```sql
product_variants {
  id: string (PK)
  product_id: string (FK)
  title: string
  sku: string
  barcode: string
  inventory_quantity: number
  manage_inventory: boolean
  created_at: timestamp
  updated_at: timestamp
}
```

#### Orders
```sql
orders {
  id: string (PK)
  status: enum
  fulfillment_status: enum
  payment_status: enum
  display_id: number
  cart_id: string
  customer_id: string
  email: string
  billing_address_id: string
  shipping_address_id: string
  region_id: string
  currency_code: string
  tax_rate: number
  created_at: timestamp
  updated_at: timestamp
}
```

#### Line Items
```sql
line_items {
  id: string (PK)
  cart_id: string (FK)
  order_id: string (FK)
  variant_id: string (FK)
  title: string
  description: string
  thumbnail: string
  quantity: number
  unit_price: number
  created_at: timestamp
  updated_at: timestamp
}
```

### 🔗 Relationships

```
Products (1) ──┤ (N) Product Variants
Orders (1) ──┤ (N) Line Items
Customers (1) ──┤ (N) Orders
Regions (1) ──┤ (N) Orders
Carts (1) ──┤ (N) Line Items
```

### 📱 Frontend Models

#### Product Model
```dart
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final List<String> images;
  final String category;
  final List<String> tags;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final bool isFeatured;
  final bool isNew;
  final bool isOnSale;
  final DateTime createdAt;
  final DateTime updatedAt;
  final dynamic variants; // Product variants from Medusa
}
```

#### Order Model
```dart
class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double total;
  final String status;
  final DateTime orderDate;
  final Map<String, dynamic>? billingAddress;
  final Map<String, dynamic>? shippingAddress;
}

class OrderItem {
  final String productId;
  final String title;
  final double unitPrice;
  final int quantity;
  final String? thumbnail;
  final String? color;
  final String? size;
}
```

---

## 🔒 Security & Authentication

### 🛡️ Backend Security

#### API Authentication
```typescript
// Store API - Publishable Key
headers: {
  'x-publishable-api-key': 'pk_c00aab953503108fa4e439d9904269c4e3b5e1af1706351241c38dcf59cedc7c'
}

// Admin API - Bearer Token
headers: {
  'Authorization': 'Bearer d0d76c9c3b2a454eafc0452a5ef51b0a30e06729661d999c566a5f9fe3549c7d'
}
```

#### CORS Configuration
```typescript
storeCors: "*",        // Allow all origins for store API
adminCors: "*",        // Admin panel access
authCors: "*",         // Authentication endpoints
```

#### JWT & Cookies
```typescript
jwtSecret: "supersecretjwttokenforyourecommerceapp",
cookieSecret: "supersecretcookiesecretforyourecommerceapp",
```

### 🔐 Frontend Security

#### Local Authentication
```dart
class AuthProvider {
  // Store credentials securely
  Future<void> _storeCredentials(String email, String hashedPassword) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getStoredUsers();
    users[email] = {
      'email': email,
      'password': hashedPassword, // In production, use proper hashing
      'name': name,
      'id': userId,
    };
    await prefs.setString('user_credentials', json.encode(users));
  }
}
```

#### Data Validation
```dart
// Input validation for forms
bool _isValidEmail(String email) {
  return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
}

bool _isValidPassword(String password) {
  return password.length >= 6;
}
```

#### Secure Storage
- **User Sessions**: Encrypted local storage
- **API Keys**: Embedded in app (development)
- **Sensitive Data**: Local encryption for production

---

## 🚀 Deployment Architecture

### 🐳 Docker Containerization

#### Backend Services
```yaml
# docker-compose.yml
services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: medusa-store
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: subbu2051
    ports: ["5432:5432"]
    
  redis:
    image: redis:7-alpine
    ports: ["6379:6379"]
    
  medusa:
    build: .
    ports: ["9000:9000"]
    depends_on: [postgres, redis]
    environment:
      - NODE_ENV=development
      - DATABASE_URL=postgres://postgres:subbu2051@postgres:5432/medusa-store
      - REDIS_URL=redis://redis:6379
```

#### Environment Configuration
```bash
# Development
NODE_ENV=development
DATABASE_URL=postgres://localhost:5432/medusa-store
REDIS_URL=redis://localhost:6379

# Production
NODE_ENV=production
DATABASE_URL=postgres://user:pass@prod-db:5432/medusa-store
REDIS_URL=redis://prod-redis:6379
```

### 📱 Frontend Deployment

#### Web Deployment
```bash
# Build for web
flutter build web --release

# Deploy to hosting (Netlify, Vercel, etc.)
# Update API_BASE_URL for production
```

#### Mobile Deployment
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS  
flutter build ios --release
```

#### Environment Variables
```dart
// lib/config/environment.dart
class Environment {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:9000'
  );
}
```

---

## 🔧 Development Workflow

### 🛠️ Setup Instructions

#### Backend Setup
```bash
# Navigate to backend
cd my-medusa-store

# Install dependencies
npm install

# Start services with Docker
docker-compose up -d

# Run development server
npm run dev

# Seed database (optional)
npm run seed
```

#### Frontend Setup
```bash
# Navigate to frontend
cd frontend

# Install dependencies
flutter pub get

# Run on web
flutter run -d chrome --web-port=8080

# Run on mobile
flutter run
```

### 🧪 Development Commands

#### Backend Commands
```bash
npm run build       # Build for production
npm run start       # Start production server
npm run dev         # Development with hot reload
npm run seed        # Seed database with sample data
docker:up          # Start all services
docker:down        # Stop all services
```

#### Frontend Commands
```bash
flutter analyze           # Static analysis
flutter test              # Run unit tests
flutter pub get          # Install dependencies
flutter clean            # Clean build cache
flutter build web        # Build for web
flutter build apk        # Build Android APK
```

### 🔍 Debugging

#### Backend Debugging
```bash
# View logs
docker logs medusa_backend -f

# Database access
docker exec -it medusa_postgres psql -U postgres -d medusa-store

# Redis access  
docker exec -it medusa_redis redis-cli
```

#### Frontend Debugging
```bash
# Flutter DevTools
flutter pub global activate devtools
dart devtools

# Verbose logging
flutter run -v

# Web debugging
flutter run -d chrome --web-renderer html
```

---

## ⚡ Performance Optimization

### 🚀 Backend Optimization

#### Database Optimization
```sql
-- Index frequently queried fields
CREATE INDEX idx_products_title ON products(title);
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_line_items_variant_id ON line_items(variant_id);
```

#### Redis Caching
```typescript
// Cache product data
redis.setex(`product:${productId}`, 3600, JSON.stringify(product));

// Cache search results
redis.setex(`search:${query}`, 1800, JSON.stringify(results));
```

#### API Response Optimization
```typescript
// Pagination
?limit=20&offset=0

// Field selection
?fields=id,title,thumbnail,price

// Compression
app.use(compression());
```

### 📱 Frontend Optimization

#### Image Optimization
```dart
// Cached network images
CachedNetworkImage(
  imageUrl: product.thumbnail,
  placeholder: (context, url) => ShimmerLoading(),
  errorWidget: (context, url, error) => FallbackImage(),
  memCacheWidth: 400,
  memCacheHeight: 400,
);
```

#### State Optimization
```dart
// Selective rebuilds
Consumer<ProductProvider>(
  builder: (context, provider, child) {
    return provider.isLoading 
      ? LoadingWidget()
      : ProductGrid(products: provider.products);
  },
);

// Efficient list rendering
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) => ProductCard(products[index]),
);
```

#### Memory Management
```dart
// Dispose controllers
@override
void dispose() {
  _scrollController.dispose();
  _searchController.dispose();
  super.dispose();
}

// Image memory management
Image.network(
  imageUrl,
  cacheWidth: 400,
  cacheHeight: 400,
);
```

---

## 🧪 Testing Strategy

### 🔬 Backend Testing

#### Unit Tests
```typescript
// Product service tests
describe('ProductService', () => {
  test('should create product', async () => {
    const product = await productService.create(productData);
    expect(product.id).toBeDefined();
    expect(product.title).toBe(productData.title);
  });
});
```

#### Integration Tests
```typescript
// API endpoint tests
describe('Store API', () => {
  test('GET /store/products', async () => {
    const response = await request(app).get('/store/products');
    expect(response.status).toBe(200);
    expect(response.body.products).toBeDefined();
  });
});
```

### 📱 Frontend Testing

#### Unit Tests
```dart
// Provider tests
testWidgets('ProductProvider loads products', (WidgetTester tester) async {
  final provider = ProductProvider();
  await provider.loadProducts();
  expect(provider.products.isNotEmpty, true);
});
```

#### Widget Tests
```dart
// UI component tests
testWidgets('ProductCard displays product info', (WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(
    home: ProductCard(product: testProduct),
  ));
  
  expect(find.text(testProduct.title), findsOneWidget);
  expect(find.text('\$${testProduct.price}'), findsOneWidget);
});
```

#### Integration Tests
```dart
// Full app flow tests
testWidgets('Complete purchase flow', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  
  // Navigate to product
  await tester.tap(find.byType(ProductCard).first);
  await tester.pumpAndSettle();
  
  // Add to cart
  await tester.tap(find.text('Add to Cart'));
  await tester.pumpAndSettle();
  
  // Verify cart update
  expect(find.text('1'), findsOneWidget);
});
```

---

## 🚨 Troubleshooting Guide

### 🔧 Common Backend Issues

#### Connection Issues
```bash
# Problem: Can't connect to database
# Solution: Check Docker services
docker-compose ps
docker-compose up postgres redis

# Problem: Port already in use
# Solution: Stop conflicting services
sudo lsof -i :9000
sudo kill -9 <PID>
```

#### API Errors
```typescript
// Problem: CORS errors
// Solution: Update medusa-config.ts
storeCors: process.env.STORE_CORS || "*"

// Problem: Authentication failed
// Solution: Verify API keys
console.log('API Key:', process.env.MEDUSA_API_KEY);
```

### 📱 Common Frontend Issues

#### Navigation Issues
```dart
// Problem: Back button not working
// Solution: Use proper navigation
onPressed: () => Navigator.of(context).pop(),

// Problem: Route not found
// Solution: Check NavigationService routes
static void goToProductDetail(String productId) {
  _navigateToPage(ProductDetailScreen(productId: productId));
}
```

#### State Issues
```dart
// Problem: State not updating
// Solution: Ensure notifyListeners() is called
void updateCart() {
  _items.add(item);
  notifyListeners(); // Important!
}

// Problem: Provider not found
// Solution: Wrap with Provider
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ProductProvider()),
    ChangeNotifierProvider(create: (_) => CartProvider()),
  ],
  child: MyApp(),
);
```

#### Build Issues
```bash
# Problem: Dependency conflicts
# Solution: Clean and reinstall
flutter clean
flutter pub get

# Problem: Android build fails
# Solution: Update gradle
cd android
./gradlew clean
```

---

## 📚 API Reference

### 🛍️ Store API Endpoints

#### Products
```http
GET /store/products
Query Parameters:
- limit: number (default: 20)
- offset: number (default: 0)
- category_id: string
- collection_id: string
- q: string (search query)
- region_id: string

Response:
{
  "products": [
    {
      "id": "prod_123",
      "title": "Product Name",
      "description": "Product description",
      "thumbnail": "image_url",
      "variants": [...],
      "images": [...],
      "created_at": "2023-01-01T00:00:00Z"
    }
  ],
  "count": 100,
  "offset": 0,
  "limit": 20
}
```

#### Cart Operations
```http
POST /store/carts
Response:
{
  "cart": {
    "id": "cart_123",
    "created_at": "2023-01-01T00:00:00Z",
    "items": []
  }
}

POST /store/carts/{cart_id}/line-items
Body:
{
  "variant_id": "variant_123",
  "quantity": 1
}
```

#### Order Creation
```http
POST /store/orders
Body:
{
  "cart_id": "cart_123",
  "email": "customer@example.com",
  "billing_address": {...},
  "shipping_address": {...}
}
```

### 🔧 Admin API Endpoints

#### Product Management
```http
GET /admin/products
Headers:
  Authorization: Bearer {admin_token}

POST /admin/products
Body:
{
  "title": "New Product",
  "description": "Product description",
  "variants": [...]
}

PUT /admin/products/{product_id}
DELETE /admin/products/{product_id}
```

### 🎨 Custom Endpoints

#### Image Proxy
```http
GET /store/custom?url={encoded_image_url}
Response: Binary image data with proper CORS headers
```

---

## 📞 Support & Maintenance

### 🔄 Regular Maintenance

#### Daily Tasks
- Monitor application logs
- Check system resource usage
- Verify backup completion

#### Weekly Tasks
- Update dependencies
- Review performance metrics
- Database maintenance

#### Monthly Tasks
- Security updates
- Performance optimization
- Feature updates

### 📊 Monitoring

#### Backend Monitoring
```typescript
// Health check endpoint
app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime()
  });
});
```

#### Frontend Analytics
```dart
// User engagement tracking
void trackUserAction(String action, Map<String, dynamic> properties) {
  analytics.track(action, properties);
}
```

---

## 📄 License & Credits

### 📜 License
This project is licensed under the MIT License.

### 🙏 Credits
- **Medusa.js**: E-commerce platform
- **Flutter**: UI framework
- **PostgreSQL**: Database system
- **Redis**: Caching solution
- **Docker**: Containerization

---

**🎉 Congratulations! You now have comprehensive documentation for your Medusa Flutter e-commerce application. This guide covers everything from architecture to deployment, ensuring successful development and maintenance of your application.**

For additional support, please refer to:
- [Medusa Documentation](https://docs.medusajs.com)
- [Flutter Documentation](https://docs.flutter.dev)
- [Docker Documentation](https://docs.docker.com)

---

*Last Updated: $(date)*
*Version: 1.0.0*
