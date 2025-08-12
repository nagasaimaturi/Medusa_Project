import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import '../utils/app_colors.dart';
import '../services/api_service.dart';

class CachedImageWidget extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final String? productTitle; // For fallback images

  const CachedImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.productTitle,
  });

  @override
  State<CachedImageWidget> createState() => _CachedImageWidgetState();
}

class _CachedImageWidgetState extends State<CachedImageWidget> {
  bool _useFallback = false;
  int _fallbackIndex = 0;
  late List<String> _fallbackUrls;

  @override
  void initState() {
    super.initState();
    _loadFallbackUrls();
  }

  Future<void> _loadFallbackUrls() async {
    if (widget.productTitle != null) {
      try {
        _fallbackUrls = await ApiService.getFallbackImages(widget.productTitle!);
      } catch (e) {
        _fallbackUrls = [];
      }
    } else {
      _fallbackUrls = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Handle local images (assets)
    if (!widget.imageUrl.startsWith('http')) {
      return _buildLocalImage(isDark);
    }

    return _buildNetworkImage(isDark);
  }

  Widget _buildLocalImage(bool isDark) {
    Widget image = Image.asset(
      widget.imageUrl,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (context, error, stackTrace) {
        return _buildErrorWidget(isDark);
      },
    );

    if (widget.borderRadius != null) {
      image = ClipRRect(
        borderRadius: widget.borderRadius!,
        child: image,
      );
    }

    return image;
  }

  Widget _buildNetworkImage(bool isDark) {
    // Determine the current URL to try
    String currentUrl = _useFallback &&
            _fallbackUrls.isNotEmpty &&
            _fallbackIndex < _fallbackUrls.length
        ? _fallbackUrls[_fallbackIndex]
        : widget.imageUrl;

    // Check if URL is valid
    if (currentUrl.isEmpty) {
      return _buildErrorWidget(isDark);
    }

    final uri = Uri.tryParse(currentUrl);
    if (uri == null) {
      return _tryNextFallback(isDark);
    }

    // Check if this is a localhost static file that needs special handling
    if (currentUrl.startsWith('http://localhost:9000/static/')) {
      // Extract filename and create proxy URL directly
      final uri = Uri.parse(currentUrl);
      final staticPath = uri.path.replaceFirst('/static/', '');
      final encodedPath = Uri.encodeComponent(staticPath);
      final proxyUrl = '${ApiService.baseUrl}/store/custom?static=$encodedPath';
      
      return Image.network(
        proxyUrl,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        headers: const {
          'x-publishable-api-key': ApiService.publishableKey,
          'Accept': '*/*',
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildProxiedImage(proxyUrl, isDark);
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildLoadingPlaceholder(isDark);
        },
      );
    }
    
    // Use proxy for S3 images and other remote images
    final finalImageUrl = ApiService.getProxyUrl(currentUrl);
    if (finalImageUrl != currentUrl) {
      // Try direct Image.network first with proxy URL, then fallback to custom fetch
      return Image.network(
        finalImageUrl,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        headers: const {
          'x-publishable-api-key': ApiService.publishableKey,
          'Accept': '*/*',
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildProxiedImage(finalImageUrl, isDark);
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildLoadingPlaceholder(isDark);
        },
      );
    }

    // For direct URLs (non-proxied), use CachedNetworkImage with headers
    Map<String, String> headers = {};
    
    // Add API key for localhost URLs
    if (currentUrl.contains('localhost')) {
      headers['x-publishable-api-key'] = ApiService.publishableKey;
    }

    return Image.network(
      finalImageUrl,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      headers: headers,
      errorBuilder: (context, error, stackTrace) {
        return _tryNextFallback(isDark);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildLoadingPlaceholder(isDark);
      },
    );
  }

  Widget _tryNextFallback(bool isDark) {
    // Try the next fallback URL
    if (!_useFallback && _fallbackUrls.isNotEmpty) {
      // Start using fallback
      setState(() {
        _useFallback = true;
        _fallbackIndex = 0;
      });
      return _buildLoadingPlaceholder(isDark);
    } else if (_useFallback && _fallbackIndex < _fallbackUrls.length - 1) {
      // Try next fallback
      setState(() {
        _fallbackIndex++;
      });
      return _buildLoadingPlaceholder(isDark);
    }

    // All fallbacks exhausted
    return _buildErrorWidget(isDark);
  }

  Widget _buildProxiedImage(String proxyUrl, bool isDark) {
    return FutureBuilder<Uint8List?>(
      future: _fetchImageWithAuth(proxyUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingPlaceholder(isDark);
        } else if (snapshot.hasError) {
          return _tryNextFallback(isDark);
        } else if (snapshot.hasData && snapshot.data != null) {
          try {
            return Image.memory(
              snapshot.data!,
              width: widget.width,
              height: widget.height,
              fit: widget.fit,
              errorBuilder: (context, error, stackTrace) {
                return _tryNextFallback(isDark);
              },
            );
          } catch (e) {
            return _tryNextFallback(isDark);
          }
        } else {
          return _tryNextFallback(isDark);
        }
      });
  }

  Future<Uint8List?> _fetchImageWithAuth(String proxyUrl) async {
    try {
      final response = await http.get(
        Uri.parse(proxyUrl),
        headers: {
          'x-publishable-api-key': ApiService.publishableKey,
          'Accept': '*/*',
          'User-Agent': 'Flutter/Medusa-Store',
        },
      );

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type'];
        final bodyBytes = response.bodyBytes;

        if (bodyBytes.length < 10) {
          return null;
        }

        if (_isValidImageData(bodyBytes)) {
          return bodyBytes;
        } else if (contentType?.startsWith('image/') == true) {
          // Trust content-type if it says image, even if headers don't match
          return bodyBytes;
        } else {
          return null;
        }
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  bool _isValidImageData(Uint8List data) {
    if (data.length < 8) return false;
    
    // Check for common image file signatures
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (data.length >= 8 && 
        data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47) {
      return true;
    }
    
    // JPEG: FF D8 FF
    if (data.length >= 3 && data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF) {
      return true;
    }
    
    // WebP: RIFF....WEBP
    if (data.length >= 12 && 
        data[0] == 0x52 && data[1] == 0x49 && data[2] == 0x46 && data[3] == 0x46 &&
        data[8] == 0x57 && data[9] == 0x45 && data[10] == 0x42 && data[11] == 0x50) {
      return true;
    }
    
    // GIF: GIF8
    if (data.length >= 4 && 
        data[0] == 0x47 && data[1] == 0x49 && data[2] == 0x46 && data[3] == 0x38) {
      return true;
    }
    
    return false;
  }

  Widget _buildLoadingPlaceholder(bool isDark) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundSecondaryDark : AppColors.gray100,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorWidget(bool isDark) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundSecondaryDark : AppColors.gray100,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: isDark ? AppColors.textTertiaryDark : AppColors.gray400,
            ),
            const SizedBox(height: 8),
            Text(
              'Image not available',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textTertiaryDark : AppColors.gray400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Simplified ProductImageWidget
class ProductImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const ProductImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(8),
      child: CachedImageWidget(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        borderRadius: borderRadius,
      ),
    );
  }
}