# CORS Setup for Flutter Web

## Problem
Flutter web is getting "Failed to fetch" errors due to CORS (Cross-Origin Resource Sharing) restrictions when trying to connect to the Medusa backend.

## Solution: Configure CORS in Medusa

### Step 1: Stop Medusa Backend
First, stop your current Medusa server (Ctrl+C in the terminal where it's running).

### Step 2: Create CORS Configuration
Create or update your Medusa configuration file:

**File: `medusa-config.js` (in your Medusa backend directory)**
```javascript
const plugins = [
  // ... other plugins
];

module.exports = {
  projectConfig: {
    // ... other config
    store_cors: "http://localhost:3000,http://localhost:8080,http://localhost:63796,http://127.0.0.1:63796,http://localhost:55370,http://127.0.0.1:55370",
    admin_cors: "http://localhost:3000,http://localhost:8080",
  },
  plugins,
};
```

### Step 3: Restart Medusa
```bash
medusa develop
```

### Step 4: Test Flutter App
```bash
flutter run
```

## Alternative Solutions

### Option 2: Use Flutter Desktop
If you have Flutter desktop support enabled:
```bash
flutter run -d windows
```

### Option 3: Use Flutter Mobile
If you have an Android emulator or device:
```bash
flutter run -d android
```

### Option 4: Use a CORS Proxy (Development Only)
For quick testing, you can use a CORS proxy:

Update `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'https://cors-anywhere.herokuapp.com/http://localhost:9000';
```

## Current Status
- ✅ API key is correct and working
- ✅ Backend is responding to requests
- ✅ Products endpoint is accessible
- ❌ CORS is blocking Flutter web requests

## Expected Result After CORS Fix
Once CORS is configured, you should see:
```
🏥 Checking backend health: http://localhost:9000/store/products?limit=1
✅ Backend is healthy: Found X products
🌐 Fetching products from: http://localhost:9000/store/products
📦 Received X products
✅ Successfully loaded X products, X categories
``` 