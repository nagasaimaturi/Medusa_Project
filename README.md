# Medusa Flutter E-Commerce Application

A beautiful and modern e-commerce Flutter application integrated with Medusa backend. This application provides a complete shopping experience with product browsing, cart management, wishlist, and order tracking.

## 🏗️ Architecture

### Backend (Medusa)
- **Framework**: Medusa.js v2.8.8
- **Database**: PostgreSQL
- **Cache**: Redis
- **Port**: 9000
- **API Base URL**: `http://localhost:9000`

### Frontend (Flutter)
- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **Navigation**: Go Router
- **HTTP Client**: Dio & HTTP
- **Local Storage**: Hive & SharedPreferences

## 📁 Project Structure

```
Application/
├── frontend/                 # Flutter application
│   ├── lib/
│   │   ├── models/          # Data models
│   │   ├── providers/       # State management
│   │   ├── screens/         # UI screens
│   │   ├── services/        # API services
│   │   ├── utils/           # Utilities
│   │   └── widgets/         # Reusable widgets
│   └── pubspec.yaml
└── my-medusa-store/         # Medusa backend
    ├── src/
    │   ├── api/            # API routes
    │   ├── modules/        # Business logic
    │   └── scripts/        # Database scripts
    ├── medusa-config.ts
    └── package.json
```

## 🚀 Quick Start

### Prerequisites
- Node.js 20+
- Flutter 3.0+
- PostgreSQL
- Redis

### Backend Setup

1. **Navigate to backend directory**:
   ```bash
   cd my-medusa-store
   ```

2. **Install dependencies**:
   ```bash
   npm install
   ```

3. **Start the backend**:
   ```bash
   npm run dev
   ```

   The backend will be available at `http://localhost:9000`

### Frontend Setup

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

## 🔌 API Integration

### Configuration
The frontend is configured to connect to the Medusa backend at `http://localhost:9000`. The API service (`lib/services/api_service.dart`) handles all communication with the backend.

### Key API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/store/products` | GET | Get all products |
| `/store/products/:id` | GET | Get product by ID |
| `/store/collections` | GET | Get product collections |
| `/store/carts` | POST | Create cart |
| `/store/carts/:id` | GET | Get cart |
| `/store/carts/:id/line-items` | POST | Add item to cart |
| `/store/orders` | POST | Create order |
| `/health` | GET | Health check |

### Authentication
The application uses API keys for authentication:
- **API Key**: `d0d76c9c3b2a454eafc0452a5ef51b0a30e06729661d999c566a5f9fe3549c7d`
- **Publishable Key**: `pk_af9c9f6b73e15610569fd037ccdb3fa987df283cd5688085`

## 📱 Application Features

### Core Features
- **Product Browsing**: Browse products with categories and search
- **Product Details**: View detailed product information with images
- **Shopping Cart**: Add/remove items, update quantities
- **Wishlist**: Save favorite products
- **Order Management**: Track order history and status
- **User Profile**: Manage user information and preferences

### UI/UX Features
- **Modern Design**: Material Design 3 with custom theming
- **Dark/Light Mode**: Theme switching capability
- **Responsive Layout**: Adapts to different screen sizes
- **Loading States**: Smooth loading animations
- **Error Handling**: User-friendly error messages
- **Pull to Refresh**: Refresh data with pull gesture

## 🔄 Data Flow

### Product Loading Flow
1. **App Initialization**: Check backend connection
2. **API Call**: Fetch products from `/store/products`
3. **Data Processing**: Convert Medusa JSON to Product models
4. **State Update**: Update ProductProvider with fetched data
5. **UI Update**: Display products in UI components

### Cart Management Flow
1. **Add to Cart**: Send POST to `/store/carts/:id/line-items`
2. **Cart Update**: Fetch updated cart from `/store/carts/:id`
3. **State Sync**: Update CartProvider with new cart data
4. **UI Refresh**: Update cart UI components

### Order Processing Flow
1. **Checkout**: Create order via `/store/orders`
2. **Payment**: Process payment (integrated with Medusa)
3. **Order Confirmation**: Display order confirmation
4. **Order History**: Update order history in OrderProvider

## 🎨 UI Components

### Screens
- **HomeScreen**: Featured products, categories, promotions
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

## 🔧 State Management

### Providers
- **ProductProvider**: Manages product data and filtering
- **CartProvider**: Manages shopping cart state
- **AuthProvider**: Manages user authentication
- **WishlistProvider**: Manages wishlist items
- **OrderProvider**: Manages order data
- **SearchProvider**: Manages search functionality

### Data Models
- **Product**: Product information and variants
- **CartItem**: Shopping cart items
- **Order**: Order details and status
- **WishlistItem**: Wishlist items

## 🛠️ Development

### Adding New Features
1. **Create Model**: Add data model in `lib/models/`
2. **Update API Service**: Add API methods in `lib/services/api_service.dart`
3. **Create Provider**: Add state management in `lib/providers/`
4. **Create UI**: Add screens/widgets in `lib/screens/` or `lib/widgets/`
5. **Update Routes**: Add navigation routes in `lib/main.dart`

### Testing
- **Unit Tests**: Test individual components
- **Integration Tests**: Test API integration
- **Widget Tests**: Test UI components

### Debugging
- **API Logs**: Check console for API request/response logs
- **State Logs**: Monitor provider state changes
- **Network**: Use Flutter DevTools for network inspection

## 🚀 Deployment

### Backend Deployment
1. **Environment Setup**: Configure production environment variables
2. **Database**: Set up production PostgreSQL database
3. **Redis**: Configure production Redis instance
4. **Build**: Run `npm run build`
5. **Deploy**: Deploy to your preferred hosting platform

### Frontend Deployment
1. **Build**: Run `flutter build apk` or `flutter build ios`
2. **Update API URL**: Change backend URL to production URL
3. **Deploy**: Deploy to app stores or distribute APK

## 📊 Performance Optimization

### Backend
- **Caching**: Redis caching for frequently accessed data
- **Database Indexing**: Optimized database queries
- **API Pagination**: Limit data transfer with pagination

### Frontend
- **Image Caching**: Cached network images for better performance
- **Lazy Loading**: Load data on demand
- **State Optimization**: Efficient state management
- **Memory Management**: Proper disposal of resources

## 🔒 Security

### API Security
- **Authentication**: API key-based authentication
- **CORS**: Configured CORS policies
- **Input Validation**: Server-side input validation
- **Rate Limiting**: API rate limiting protection

### Frontend Security
- **Secure Storage**: Sensitive data stored securely
- **Input Sanitization**: Client-side input validation
- **Network Security**: HTTPS communication

## 📝 API Documentation

### Product Endpoints

#### Get All Products
```http
GET /store/products?limit=50&offset=0
```

#### Get Product by ID
```http
GET /store/products/{product_id}
```

#### Search Products
```http
GET /store/products?q={search_query}
```

#### Get Products by Collection
```http
GET /store/products?collection_id={collection_id}
```

### Cart Endpoints

#### Create Cart
```http
POST /store/carts
```

#### Get Cart
```http
GET /store/carts/{cart_id}
```

#### Add Item to Cart
```http
POST /store/carts/{cart_id}/line-items
```

### Order Endpoints

#### Create Order
```http
POST /store/orders
```

#### Get Order
```http
GET /store/orders/{order_id}
```

## 🐛 Troubleshooting

### Common Issues

#### Backend Connection Failed
- **Check**: Ensure Medusa backend is running on port 9000
- **Solution**: Start backend with `npm run dev`

#### API Authentication Error
- **Check**: Verify API keys in `api_service.dart`
- **Solution**: Update API keys in Medusa admin panel

#### Database Connection Error
- **Check**: Ensure PostgreSQL and Redis are running
- **Solution**: Start services with Docker Compose

#### Flutter Build Errors
- **Check**: Verify Flutter dependencies
- **Solution**: Run `flutter clean && flutter pub get`

## 📞 Support

For issues and questions:
1. Check the troubleshooting section
2. Review Medusa documentation
3. Check Flutter documentation
4. Create an issue in the repository

## 📄 License

This project is licensed under the MIT License.

---

**Happy Coding! 🚀** 