import 'package:share_plus/share_plus.dart';
import '../models/product.dart';

class ShareService {
  // Configurable base URL for your store
  static String _baseUrl = 'https://yourstore.com';
  
  /// Configure the base URL for product links
  static void setBaseUrl(String url) {
    _baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
  
  /// Get current base URL
  static String get baseUrl => _baseUrl;
  /// Share a product with details
  static Future<void> shareProduct(Product product) async {
    try {
      final String shareText = _buildProductShareText(product);
      
      await Share.share(
        shareText,
        subject: 'Check out this amazing product: ${product.title}',
      );
    } catch (e) {
      print('Error sharing product: $e');
      // Fallback: could show a snackbar or dialog to inform user
    }
  }

  /// Share a product with custom message
  static Future<void> shareProductWithMessage(Product product, String customMessage) async {
    try {
      final String shareText = '$customMessage\n\n${_buildProductShareText(product)}';
      
      await Share.share(
        shareText,
        subject: 'Check out this product: ${product.title}',
      );
    } catch (e) {
      print('Error sharing product with message: $e');
    }
  }

  /// Share just the product link (minimal sharing)
  static Future<void> shareProductLink(Product product) async {
    try {
      final String productLink = _generateProductLink(product);
      final String shareText = '''
🛍️ ${product.title}

Check out this amazing product!

🔗 $productLink

#Shopping #GreatDeals
      ''';
      
      await Share.share(
        shareText,
        subject: '${product.title} - Check it out!',
      );
    } catch (e) {
      print('Error sharing product link: $e');
    }
  }

  /// Share app recommendation
  static Future<void> shareApp() async {
    try {
      final String shareText = '''
🛒 Check out this amazing shopping app!

Discover great products at unbeatable prices with fast shipping. 
Shop electronics, fashion, home & garden, and more!

🔗 Visit: $_baseUrl
📱 Download the app and start shopping! ✨

#Shopping #OnlineStore #GreatDeals
      ''';
      
      await Share.share(
        shareText,
        subject: 'Amazing Shopping App - Download Now!',
      );
    } catch (e) {
      print('Error sharing app: $e');
    }
  }

  /// Share product with image (if supported)
  static Future<void> shareProductWithImage(Product product, [String? imagePath]) async {
    try {
      final String shareText = _buildProductShareText(product);
      
      if (imagePath != null) {
        // Share with image file
        await Share.shareXFiles(
          [XFile(imagePath)],
          text: shareText,
          subject: 'Check out this product: ${product.title}',
        );
      } else {
        // Fallback to text-only sharing
        await shareProduct(product);
      }
    } catch (e) {
      print('Error sharing product with image: $e');
      // Fallback to text-only sharing
      await shareProduct(product);
    }
  }

  /// Share order confirmation
  static Future<void> shareOrderConfirmation(String orderId, double total) async {
    try {
      final String shareText = '''
🎉 Order Confirmed!

Order ID: $orderId
Total: \$${total.toStringAsFixed(2)}

Thank you for your purchase! Your order is being processed and will be shipped soon.

Track your order in our app! 📦
      ''';
      
      await Share.share(
        shareText,
        subject: 'Order Confirmation - $orderId',
      );
    } catch (e) {
      print('Error sharing order confirmation: $e');
    }
  }

  /// Share wishlist
  static Future<void> shareWishlist(List<Product> wishlistProducts) async {
    try {
      if (wishlistProducts.isEmpty) {
        const String shareText = '''
💝 My Wishlist

My wishlist is empty right now, but I'm always discovering new products!

Check out our amazing store! 🛍️
        ''';
        
        await Share.share(
          shareText,
          subject: 'My Wishlist',
        );
        return;
      }

      String productsText = wishlistProducts.take(5).map((product) {
        String price = '';
        if (product.priceEur != null) {
          price = '€${product.priceEur!.toStringAsFixed(2)}';
        } else if (product.priceUsd != null) {
          price = '\$${product.priceUsd!.toStringAsFixed(2)}';
        } else {
          price = '\$${product.price.toStringAsFixed(2)}';
        }
        return '• ${product.title} - $price';
      }).join('\n');

      if (wishlistProducts.length > 5) {
        productsText += '\n... and ${wishlistProducts.length - 5} more items!';
      }

      final String shareText = '''
💝 My Wishlist

$productsText

Check out these amazing products I'm interested in! 🛍️✨
      ''';
      
      await Share.share(
        shareText,
        subject: 'My Wishlist - ${wishlistProducts.length} items',
      );
    } catch (e) {
      print('Error sharing wishlist: $e');
    }
  }

  /// Build formatted product share text
  static String _buildProductShareText(Product product) {
    String price = '';
    if (product.priceEur != null) {
      price = '€${product.priceEur!.toStringAsFixed(2)}';
      if (product.priceUsd != null) {
        price += ' / \$${product.priceUsd!.toStringAsFixed(2)}';
      }
    } else if (product.priceUsd != null) {
      price = '\$${product.priceUsd!.toStringAsFixed(2)}';
    } else {
      price = '\$${product.price.toStringAsFixed(2)}';
    }

    String rating = '';
    if (product.rating > 0) {
      rating = '\n⭐ ${product.rating}/5 (${product.reviewCount} reviews)';
    }

    String category = '';
    if (product.category.isNotEmpty) {
      category = '\n📂 Category: ${product.category}';
    }

    // Generate product link
    String productLink = _generateProductLink(product);

    return '''
🛍️ ${product.title}

💰 Price: $price$rating$category

${product.description.isNotEmpty ? '📝 ${product.description}\n' : ''}
Check out this amazing product! Perfect quality at a great price. 

🔗 View Product: $productLink

#Shopping #GreatDeals #Quality
    ''';
  }

  /// Generate product link
  static String _generateProductLink(Product product) {
    // Use the configurable base URL
    return '$_baseUrl/product/${product.id}';
  }

  /// Get share options for different platforms
  static List<ShareOption> getShareOptions() {
    return [
      ShareOption(
        icon: 'assets/icons/whatsapp.png',
        name: 'WhatsApp',
        action: _shareToWhatsApp,
      ),
      ShareOption(
        icon: 'assets/icons/telegram.png', 
        name: 'Telegram',
        action: _shareToTelegram,
      ),
      ShareOption(
        icon: 'assets/icons/facebook.png',
        name: 'Facebook',
        action: _shareToFacebook,
      ),
      ShareOption(
        icon: 'assets/icons/twitter.png',
        name: 'Twitter',
        action: _shareToTwitter,
      ),
      ShareOption(
        icon: 'assets/icons/copy.png',
        name: 'Copy Link',
        action: _copyToClipboard,
      ),
    ];
  }

  // Platform-specific sharing methods
  static Future<void> _shareToWhatsApp(String text) async {
    // Implementation would use url_launcher to open WhatsApp
    await Share.share(text);
  }

  static Future<void> _shareToTelegram(String text) async {
    await Share.share(text);
  }

  static Future<void> _shareToFacebook(String text) async {
    await Share.share(text);
  }

  static Future<void> _shareToTwitter(String text) async {
    await Share.share(text);
  }

  static Future<void> _copyToClipboard(String text) async {
    // This would copy to clipboard instead of sharing
    await Share.share(text);
  }
}

/// Share option model
class ShareOption {
  final String icon;
  final String name;
  final Future<void> Function(String) action;

  ShareOption({
    required this.icon,
    required this.name,
    required this.action,
  });
}
