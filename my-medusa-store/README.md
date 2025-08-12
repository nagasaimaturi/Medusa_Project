<p align="center">
  <a href="https://www.medusajs.com">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://user-images.githubusercontent.com/59018053/229103275-b5e482bb-4601-46e6-8142-244f531cebdb.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://user-images.githubusercontent.com/59018053/229103726-e5b529a3-9b3f-4970-8a1f-c6af37f087bf.svg">
    <img alt="Medusa logo" src="https://user-images.githubusercontent.com/59018053/229103726-e5b529a3-9b3f-4970-8a1f-c6af37f087bf.svg">
    </picture>
  </a>
</p>
<h1 align="center">
  Medusa
</h1>

<h4 align="center">
  <a href="https://docs.medusajs.com">Documentation</a> |
  <a href="https://www.medusajs.com">Website</a>
</h4>

<p align="center">
  Building blocks for digital commerce
</p>
<p align="center">
  <a href="https://github.com/medusajs/medusa/blob/master/CONTRIBUTING.md">
    <img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg?style=flat" alt="PRs welcome!" />
  </a>
    <a href="https://www.producthunt.com/posts/medusa"><img src="https://img.shields.io/badge/Product%20Hunt-%231%20Product%20of%20the%20Day-%23DA552E" alt="Product Hunt"></a>
  <a href="https://discord.gg/xpCwq3Kfn8">
    <img src="https://img.shields.io/badge/chat-on%20discord-7289DA.svg" alt="Discord Chat" />
  </a>
  <a href="https://twitter.com/intent/follow?screen_name=medusajs">
    <img src="https://img.shields.io/twitter/follow/medusajs.svg?label=Follow%20@medusajs" alt="Follow @medusajs" />
  </a>
</p>

## Compatibility

This starter is compatible with versions >= 2 of `@medusajs/medusa`. 

## Getting Started

Visit the [Quickstart Guide](https://docs.medusajs.com/learn/installation) to set up a server.

Visit the [Docs](https://docs.medusajs.com/learn/installation#get-started) to learn more about our system requirements.

## What is Medusa

Medusa is a set of commerce modules and tools that allow you to build rich, reliable, and performant commerce applications without reinventing core commerce logic. The modules can be customized and used to build advanced ecommerce stores, marketplaces, or any product that needs foundational commerce primitives. All modules are open-source and freely available on npm.

Learn more about [Medusa’s architecture](https://docs.medusajs.com/learn/introduction/architecture) and [commerce modules](https://docs.medusajs.com/learn/fundamentals/modules/commerce-modules) in the Docs.

## Community & Contributions

The community and core team are available in [GitHub Discussions](https://github.com/medusajs/medusa/discussions), where you can ask for support, discuss roadmap, and share ideas.

Join our [Discord server](https://discord.com/invite/medusajs) to meet other community members.

## Other channels

- [GitHub Issues](https://github.com/medusajs/medusa/issues)
- [Twitter](https://twitter.com/medusajs)
- [LinkedIn](https://www.linkedin.com/company/medusajs)
- [Medusa Blog](https://medusajs.com/blog/)

# Medusa E-Commerce Backend

A powerful e-commerce backend built with Medusa.js, providing a complete headless commerce solution with RESTful APIs, admin dashboard, and extensive customization capabilities.

## 🚀 Quick Start

### Prerequisites
- Node.js 20+
- PostgreSQL 15+
- Redis 7+
- Docker (optional, for containerized setup)

### Installation

1. **Install dependencies**:
   ```bash
   npm install
   ```

2. **Set up environment variables**:
   Create a `.env` file in the root directory:
   ```env
   NODE_ENV=development
   DATABASE_URL=postgres://postgres:subbu2051@localhost:5432/medusa-store
   REDIS_URL=redis://localhost:6379
   JWT_SECRET=your_jwt_secret_here
   COOKIE_SECRET=your_cookie_secret_here
   ```

3. **Start the development server**:
   ```bash
   npm run dev
   ```

   The server will be available at `http://localhost:9000`

### Docker Setup (Alternative)

1. **Start all services with Docker Compose**:
   ```bash
   docker-compose up --build -d
   ```

2. **Access the services**:
   - **Medusa Backend**: `http://localhost:9000`
   - **PostgreSQL**: `localhost:5432`
   - **Redis**: `localhost:6379`

## 🏗️ Architecture

### Core Components
- **Medusa Framework**: Core e-commerce functionality
- **PostgreSQL**: Primary database for products, orders, users
- **Redis**: Caching and session management
- **Admin Dashboard**: Built-in admin interface
- **RESTful APIs**: Store and admin APIs

### API Structure
- **Store API**: Customer-facing endpoints (`/store/*`)
- **Admin API**: Admin-only endpoints (`/admin/*`)
- **Health Check**: System health endpoint (`/health`)

## 📊 Database Schema

### Key Entities
- **Products**: Product catalog with variants
- **Collections**: Product categorization
- **Orders**: Customer orders and status
- **Users**: Customer accounts
- **Carts**: Shopping cart management
- **Regions**: Multi-region support
- **Payments**: Payment processing

### Relationships
- Products belong to Collections
- Orders contain Order Items
- Carts contain Cart Items
- Users can have multiple Orders

## 🔌 API Endpoints

### Store API (Public)

#### Products
```http
GET /store/products                    # Get all products
GET /store/products/:id               # Get product by ID
GET /store/products?collection_id=:id # Get products by collection
GET /store/products?q=:query          # Search products
```

#### Collections
```http
GET /store/collections                # Get all collections
GET /store/collections/:id            # Get collection by ID
```

#### Carts
```http
POST /store/carts                     # Create cart
GET /store/carts/:id                  # Get cart
POST /store/carts/:id/line-items      # Add item to cart
PUT /store/carts/:id/line-items/:id   # Update cart item
DELETE /store/carts/:id/line-items/:id # Remove cart item
```

#### Orders
```http
POST /store/orders                    # Create order
GET /store/orders/:id                 # Get order
```

#### Customers
```http
POST /store/customers                 # Create customer
GET /store/customers/me               # Get current customer
PUT /store/customers/me               # Update customer
```

### Admin API (Protected)

#### Products
```http
GET /admin/products                   # Get all products
POST /admin/products                  # Create product
GET /admin/products/:id               # Get product by ID
PUT /admin/products/:id               # Update product
DELETE /admin/products/:id            # Delete product
```

#### Orders
```http
GET /admin/orders                     # Get all orders
GET /admin/orders/:id                 # Get order by ID
PUT /admin/orders/:id                 # Update order
```

#### Collections
```http
GET /admin/collections                # Get all collections
POST /admin/collections               # Create collection
PUT /admin/collections/:id            # Update collection
DELETE /admin/collections/:id         # Delete collection
```

## 🔧 Configuration

### Medusa Config (`medusa-config.ts`)
```typescript
import { loadEnv, defineConfig } from "@medusajs/framework/utils"

loadEnv(process.env.NODE_ENV || "development", process.cwd())

module.exports = defineConfig({
  projectConfig: {
    databaseDriverOptions: {
      ssl: false,
      sslmode: "disable",
    },
  },
})
```

### Environment Variables
- `NODE_ENV`: Environment (development/production)
- `DATABASE_URL`: PostgreSQL connection string
- `REDIS_URL`: Redis connection string
- `JWT_SECRET`: JWT signing secret
- `COOKIE_SECRET`: Cookie encryption secret
- `ADMIN_CORS`: Admin CORS origins
- `STORE_CORS`: Store CORS origins

## 🛠️ Development

### Project Structure
```
src/
├── api/                    # API routes
│   ├── admin/             # Admin API endpoints
│   └── store/             # Store API endpoints
├── modules/               # Business logic modules
├── subscribers/           # Event subscribers
├── workflows/             # Business workflows
├── jobs/                  # Background jobs
├── links/                 # Entity relationships
└── scripts/               # Database scripts
```

### Adding Custom Endpoints

1. **Create API route**:
   ```typescript
   // src/api/store/custom/route.ts
   import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http"

   export async function GET(
     req: MedusaRequest,
     res: MedusaResponse
   ): Promise<void> {
     res.json({
       message: "Custom endpoint"
     })
   }
   ```

2. **Create service**:
   ```typescript
   // src/modules/custom/custom.service.ts
   import { Injectable } from "@medusajs/framework"

   @Injectable()
   export class CustomService {
     async getCustomData() {
       // Implementation
     }
   }
   ```

### Database Migrations

1. **Create migration**:
   ```bash
   npx medusa migrations generate
   ```

2. **Run migrations**:
   ```bash
   npx medusa migrations run
   ```

### Seeding Data

1. **Create seed script**:
   ```typescript
   // src/scripts/seed.ts
   export default async function seedDemoData({ container }) {
     // Seed implementation
   }
   ```

2. **Run seed**:
   ```bash
   npm run seed
   ```

## 🧪 Testing

### Unit Tests
```bash
npm run test:unit
```

### Integration Tests
```bash
npm run test:integration:http
npm run test:integration:modules
```

### Test Configuration
Tests are configured in `jest.config.js` with different test types:
- **Unit**: Individual component testing
- **Integration:HTTP**: API endpoint testing
- **Integration:Modules**: Service module testing

## 📊 Monitoring & Logging

### Health Check
```http
GET /health
```

Response:
```json
{
  "message": "OK",
  "timestamp": "2024-01-01T00:00:00.000Z"
}
```

### Logging
- **Console Logging**: Development environment
- **Structured Logging**: Production environment
- **Error Tracking**: Integration with error tracking services

## 🔒 Security

### Authentication
- **JWT Tokens**: For API authentication
- **Session Management**: Redis-based sessions
- **CORS**: Configurable CORS policies

### Authorization
- **Role-based Access**: Admin vs Store APIs
- **API Keys**: For external integrations
- **Rate Limiting**: Request rate limiting

### Data Protection
- **Input Validation**: Request validation
- **SQL Injection Protection**: Parameterized queries
- **XSS Protection**: Output sanitization

## 🚀 Deployment

### Production Setup

1. **Environment Configuration**:
   ```env
   NODE_ENV=production
   DATABASE_URL=postgres://user:pass@host:5432/db
   REDIS_URL=redis://host:6379
   JWT_SECRET=strong_secret_here
   COOKIE_SECRET=strong_cookie_secret
   ```

2. **Build Application**:
   ```bash
   npm run build
   ```

3. **Start Production Server**:
   ```bash
   npm start
   ```

### Docker Deployment

1. **Build Image**:
   ```bash
   docker build -t medusa-backend .
   ```

2. **Run Container**:
   ```bash
   docker run -p 9000:9000 medusa-backend
   ```

### Environment Variables for Production
- `NODE_ENV=production`
- `DATABASE_URL`: Production PostgreSQL URL
- `REDIS_URL`: Production Redis URL
- `JWT_SECRET`: Strong JWT secret
- `COOKIE_SECRET`: Strong cookie secret
- `ADMIN_CORS`: Admin frontend origins
- `STORE_CORS`: Store frontend origins

## 📈 Performance Optimization

### Database Optimization
- **Indexing**: Proper database indexes
- **Query Optimization**: Efficient queries
- **Connection Pooling**: Database connection management

### Caching Strategy
- **Redis Caching**: Frequently accessed data
- **Response Caching**: API response caching
- **Static Asset Caching**: Image and file caching

### API Optimization
- **Pagination**: Large dataset pagination
- **Filtering**: Efficient data filtering
- **Compression**: Response compression

## 🔄 Integration

### Payment Providers
- **Stripe**: Credit card processing
- **PayPal**: PayPal integration
- **Custom Providers**: Custom payment gateways

### Shipping Providers
- **FedEx**: FedEx shipping
- **UPS**: UPS shipping
- **Custom Providers**: Custom shipping methods

### External Services
- **Email Services**: Transactional emails
- **SMS Services**: Order notifications
- **Analytics**: Usage analytics

## 🐛 Troubleshooting

### Common Issues

#### Database Connection
- **Check**: Database server is running
- **Solution**: Verify DATABASE_URL and credentials

#### Redis Connection
- **Check**: Redis server is running
- **Solution**: Verify REDIS_URL and connectivity

#### Port Conflicts
- **Check**: Port 9000 is available
- **Solution**: Change port in configuration

#### CORS Issues
- **Check**: CORS origins are configured
- **Solution**: Update CORS settings

### Debug Mode
Enable debug logging:
```bash
DEBUG=medusa:* npm run dev
```

### Logs
- **Application Logs**: Console output
- **Error Logs**: Error tracking
- **Access Logs**: Request logging

## 📞 Support

### Documentation
- [Medusa Documentation](https://docs.medusajs.com/)
- [API Reference](https://docs.medusajs.com/api/store/)
- [Admin API Reference](https://docs.medusajs.com/api/admin/)

### Community
- [GitHub Issues](https://github.com/medusajs/medusa/issues)
- [Discord Community](https://discord.gg/medusajs)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/medusa)

## 📄 License

This project is licensed under the MIT License.

---

**Happy E-Commerce Development! 🚀**
