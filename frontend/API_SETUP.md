# API Key Setup Guide

## Getting Your Medusa Publishable API Key

The Flutter app needs a valid publishable API key to connect to your Medusa backend. Follow these steps to get the correct key:

### Step 1: Access Medusa Admin Panel
1. Open your browser and go to: `http://localhost:9000/app`
2. You should see the Medusa admin interface

### Step 2: Create Admin Account (if needed)
1. If this is your first time, you'll need to create an admin account
2. Follow the setup wizard to create your admin user

### Step 3: Create Publishable API Key
1. In the admin panel, go to **Settings** → **API Keys**
2. Click **Create API Key**
3. Choose **Publishable** as the key type
4. Give it a name like "Flutter App"
5. Copy the generated key (it should start with `pk_`)

### Step 4: Update Flutter App
1. Open `lib/services/api_service.dart`
2. Replace the `publishableKey` value with your new key:

```dart
static const String publishableKey = 'your_new_publishable_key_here';
```

### Step 5: Test Connection
1. Restart your Flutter app: `flutter run`
2. The app should now successfully connect to the backend

## Troubleshooting

### If you get "A valid publishable key is required":
- Make sure you copied the entire API key correctly
- Ensure the key starts with `pk_`
- Check that there are no extra spaces or characters

### If you get CORS errors:
- This is normal for Flutter web development
- The app should still work despite CORS warnings in the console

### If the admin panel doesn't load:
- Make sure your Medusa backend is running: `medusa develop`
- Check that port 9000 is not blocked by firewall

## Current Status
- ✅ Medusa backend is running on port 9000
- ✅ Admin panel is accessible at http://localhost:9000/app
- ❌ Flutter app needs correct publishable API key
- ❌ Current API key in code is invalid

Once you update the API key, the Flutter app should successfully connect to your Medusa backend and load products, categories, and other data. 