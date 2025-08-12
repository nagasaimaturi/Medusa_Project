class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final double? originalPrice;
  final double? priceEur;
  final double? priceUsd;
  final List<String> images;
  final String category;
  final String categoryId;
  final List<String> tags;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final int stockQuantity;
  final List<dynamic>? variants;
  final Map<String, dynamic>? specifications;
  final bool isFeatured;
  final bool isNew;
  final bool isOnSale;
  final double? discountPercentage;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.originalPrice,
    this.priceEur,
    this.priceUsd,
    required this.images,
    required this.category,
    required this.categoryId,
    required this.tags,
    required this.rating,
    required this.reviewCount,
    required this.inStock,
    required this.stockQuantity,
    this.variants,
    this.specifications,
    required this.isFeatured,
    required this.isNew,
    required this.isOnSale,
    this.discountPercentage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      originalPrice: json['original_price'] != null
          ? (json['original_price'] as num).toDouble()
          : null,
      images: List<String>.from(json['images']),
      category: json['category'],
      categoryId: json['category_id'] ?? json['category'],
      tags: List<String>.from(json['tags']),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['review_count'],
      inStock: json['in_stock'],
      stockQuantity: json['stock_quantity'],
      variants: json['variants'] is List ? (json['variants'] as List) : null,
      specifications: json['specifications'],
      isFeatured: json['is_featured'],
      isNew: json['is_new'],
      isOnSale: json['is_on_sale'],
      discountPercentage: json['discount_percentage'] != null
          ? (json['discount_percentage'] as num).toDouble()
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Factory method to handle Medusa's JSON format
  factory Product.fromMedusaJson(Map<String, dynamic> json) {
    print('🔍 Starting Product.fromMedusaJson for product: ${json['id']}');

    // Extract price from variants if available
    double price = 0.0;
    double? originalPrice;
    // Capture prices for specific currencies
    double? priceEur;
    double? priceUsd;

    try {
      print('🔍 Checking variants field...');
      if (json['variants'] != null && (json['variants'] as List).isNotEmpty) {
        print('🔍 Variants type: ${json['variants'].runtimeType}');
        print('🔍 Number of variants: ${(json['variants'] as List).length}');

        // Gather minimum price per currency across variants
        double? minEur;
        double? minUsd;

        for (int i = 0; i < (json['variants'] as List).length; i++) {
          final variant = json['variants'][i];
          print('🔍 Checking variant $i: ${variant.runtimeType}');

          if (variant is Map<String, dynamic>) {
            // Check for prices array
            if (variant['prices'] != null && variant['prices'] is List) {
              final prices = (variant['prices'] as List)
                  .whereType<Map<String, dynamic>>()
                  .toList();
              print('🔍 Found ${prices.length} prices in variant $i');
              for (final p in prices) {
                final code = p['currency_code']?.toString().toLowerCase();
                double? amount;
                if (p['amount'] != null) {
                  amount = (p['amount'] as num).toDouble();
                  // Convert minor units to major units if needed
                  if (amount >= 1000) amount = amount / 100.0;
                } else if (p['price'] != null) {
                  amount = (p['price'] as num).toDouble();
                  if (amount >= 1000) amount = amount / 100.0;
                } else if (p['value'] != null) {
                  amount = (p['value'] as num).toDouble();
                  if (amount >= 1000) amount = amount / 100.0;
                }

                if (amount != null) {
                  print('🔍 Extracted price: $amount $code');
                  if (code == 'eur') {
                    minEur = minEur == null
                        ? amount
                        : (amount < minEur ? amount : minEur);
                  } else if (code == 'usd') {
                    minUsd = minUsd == null
                        ? amount
                        : (amount < minUsd ? amount : minUsd);
                  }

                  if (p['compare_at_amount'] != null && originalPrice == null) {
                    final compareAtRaw = (p['compare_at_amount'] as num).toDouble();
                    originalPrice = compareAtRaw >= 1000 ? compareAtRaw / 100.0 : compareAtRaw;
                  }
                }
              }
            }

            // Check for direct price field in variant
            if (variant['price'] != null &&
                price == 0.0 &&
                minEur == null &&
                minUsd == null) {
              final direct = (variant['price'] as num).toDouble();
              // Assume direct variant price may be in minor units for Medusa
              price = direct >= 100 ? direct / 100.0 : direct;
              print('🔍 Extracted price from variant price field: $price');
            }
          }
        }

        // Assign collected currency prices
        if (minEur != null) {
          priceEur = minEur;
          print('🔍 Set EUR price: €$priceEur');
        }
        if (minUsd != null) {
          priceUsd = minUsd;
          print('🔍 Set USD price: \$$priceUsd');
        }
        // Use EUR as default display price if available, else USD
        if (price == 0.0) {
          if (priceEur != null) {
            price = priceEur;
          } else if (priceUsd != null) {
            price = priceUsd;
          }
        }
      }

      // If no price found in variants, try direct price field in product
      if (price == 0.0 && json['price'] != null) {
        final direct = (json['price'] as num).toDouble();
        price = direct >= 100 ? direct / 100.0 : direct;
        print('🔍 Using direct product price field: $price');
      }

      // If still no price, try to extract from any price-related fields
      if (price == 0.0) {
        final priceFields = [
          'sale_price',
          'original_price',
          'list_price',
          'retail_price'
        ];
        for (final field in priceFields) {
          if (json[field] != null) {
            price = (json[field] as num).toDouble();
            print('🔍 Found price in $field field: $price');
            if (price > 1000) price = price / 100;
            if (price > 0) break;
          }
        }
      }

      // If no price found, try alternative pricing strategies
      if (price == 0.0) {
        // Try to extract price from any variant directly (sometimes variants have direct price fields)
        if (json['variants'] != null && (json['variants'] as List).isNotEmpty) {
          for (final variant in json['variants'] as List) {
            if (variant is Map<String, dynamic>) {
              // Look for any price-related fields in the variant
              final fields = ['price', 'amount', 'value', 'cost_price', 'original_price'];
              for (final field in fields) {
                if (variant[field] != null) {
                  double tempPrice = (variant[field] as num).toDouble();
                  if (tempPrice > 0) {
                    price = tempPrice >= 100 ? tempPrice / 100.0 : tempPrice;
                    print('🔍 Found fallback price from variant.$field: $price');
                    break;
                  }
                }
              }
              if (price > 0) break;
            }
          }
        }
        
        // If still no price, check product-level price fields
        if (price == 0.0) {
          final productFields = ['price', 'amount', 'value', 'cost_price', 'original_price'];
          for (final field in productFields) {
            if (json[field] != null) {
              double tempPrice = (json[field] as num).toDouble();
              if (tempPrice > 0) {
                price = tempPrice >= 100 ? tempPrice / 100.0 : tempPrice;
                print('🔍 Found fallback price from product.$field: $price');
                break;
              }
            }
          }
        }
        
        // Set a reasonable default price if still 0
        if (price == 0.0) {
          price = 29.99; // Default price
          print('🔍 Using default price: $price');
        }
      }
    } catch (e) {
      print('⚠️ Error processing variants: $e');
      price = 29.99; // Fallback price
    }

    // Extract images from multiple sources (S3, thumbnail, images array)
    List<String> images = [];
    try {
      print('🔍 Processing images from backend...');
      
      // 1. Check for thumbnail first
      if (json['thumbnail'] != null) {
        final thumbnail = json['thumbnail'].toString();
        if (thumbnail.isNotEmpty) {
          images.add(thumbnail);
          print('🔍 Added thumbnail: $thumbnail');
        }
      }
      
      // 2. Check for images array (main source for S3 images)
      if (json['images'] != null) {
        print('🔍 Images type: ${json['images'].runtimeType}');
        print('🔍 Images content: ${json['images']}');

        if (json['images'] is List) {
          final imageList = json['images'] as List;
          print('🔍 Found ${imageList.length} images in array');
          
          for (int i = 0; i < imageList.length; i++) {
            final img = imageList[i];
            print('🔍 Processing image $i: $img (type: ${img.runtimeType})');
            
            if (img is Map<String, dynamic>) {
              // Try different possible field names for image URL
              final url = img['url'] ?? img['src'] ?? img['image_url'] ?? img['link'] ?? '';
              if (url.isNotEmpty && !images.contains(url)) {
                // Ensure the URL is properly formatted
                String formattedUrl = url;
                if (!formattedUrl.startsWith('http://') && !formattedUrl.startsWith('https://')) {
                  formattedUrl = 'https://$formattedUrl';
                }
                images.add(formattedUrl);
                print('✅ Added image $i: $formattedUrl');
              } else if (url.isNotEmpty) {
                print('⚠️ Image $i already exists: $url');
              } else {
                print('⚠️ Image $i has no valid URL field');
              }
            } else if (img is String) {
              // Direct string URL
              String formattedUrl = img;
              if (!formattedUrl.startsWith('http://') && !formattedUrl.startsWith('https://')) {
                formattedUrl = 'https://$formattedUrl';
              }
              if (!images.contains(formattedUrl)) {
                images.add(formattedUrl);
                print('✅ Added direct image URL $i: $formattedUrl');
              } else {
                print('⚠️ Direct image URL $i already exists: $formattedUrl');
              }
            } else {
              print('⚠️ Image $i has unsupported type: ${img.runtimeType}');
            }
          }
        }
      }
      
      // 3. Check for variant images (if any)
      if (json['variants'] != null && json['variants'] is List) {
        final variants = json['variants'] as List;
        for (int i = 0; i < variants.length; i++) {
          final variant = variants[i];
          if (variant is Map<String, dynamic> && variant['images'] != null) {
            print('🔍 Found images in variant $i');
            if (variant['images'] is List) {
              final variantImages = variant['images'] as List;
              for (final img in variantImages) {
                if (img is Map<String, dynamic>) {
                  final url = img['url'] ?? '';
                  if (url.isNotEmpty && !images.contains(url)) {
                    String formattedUrl = url;
                    if (!formattedUrl.startsWith('http://') && !formattedUrl.startsWith('https://')) {
                      formattedUrl = 'https://$formattedUrl';
                    }
                    images.add(formattedUrl);
                    print('✅ Added variant image: $formattedUrl');
                  }
                }
              }
            }
          }
        }
      }
      
      print('📸 Total images extracted: ${images.length}');
      for (int i = 0; i < images.length; i++) {
        print('📸 Image $i: ${images[i]}');
      }

      // If no images from backend, use local assets based on product ID
      if (images.isEmpty) {
        final productId = json['id'] ?? '';
        // Try to extract a number from the product ID or use a fallback
        int imageNumber = 1;
        try {
          // Extract number from product ID (e.g., "prod_01K20K4CWEQ16M4A5XHKT00YWP" -> 1)
          final idMatch = RegExp(r'(\d+)').firstMatch(productId);
          if (idMatch != null) {
            imageNumber =
                int.parse(idMatch.group(1)!) % 10 + 1; // Ensure it's 1-10
          } else {
            // Use hash of product ID to get consistent image number
            imageNumber = productId.hashCode.abs() % 10 + 1;
          }
        } catch (e) {
          print('⚠️ Error parsing product ID for image: $e');
          imageNumber = 1;
        }

        final localImagePath =
            'assets/images/products/product_$imageNumber.jpg';
        images.add(localImagePath);
        print('🔍 Using local image: $localImagePath');
      }
      
      // Add fallback local images for better user experience
      if (images.isEmpty) {
        // Add a default placeholder image
        images.add('assets/images/products/product_1.jpg');
        print('🔍 Using default placeholder image');
      }
      
      // Ensure we always have at least one image (even if it's a placeholder)
      if (images.isEmpty) {
        images.add('assets/images/products/product_1.jpg');
        print('🔍 Using fallback placeholder image');
      }
    } catch (e) {
      print('⚠️ Error processing images: $e');
      // Fallback to a default local image
      images.add('assets/images/products/product_1.jpg');
    }

    // Extract category information
    String category = '';
    String categoryId = '';
    try {
      print('🔍 Processing collection...');
      if (json['collection'] != null) {
        print('🔍 Collection type: ${json['collection'].runtimeType}');
        print('🔍 Collection content: ${json['collection']}');

        if (json['collection'] is Map<String, dynamic>) {
          category = json['collection']['title'] ?? '';
          categoryId = json['collection']['id'] ?? '';
        }
      }
      
      // If no collection, try to derive category from title or use a default
      if (category.isEmpty) {
        final title = json['title']?.toString().toLowerCase() ?? '';
        if (title.contains('shirt') || title.contains('tee')) {
          category = 'Clothing';
        } else if (title.contains('sweat') || title.contains('hoodie')) {
          category = 'Apparel';
        } else if (title.contains('pant') || title.contains('short')) {
          category = 'Bottoms';
        } else if (title.contains('shoe') || title.contains('sneaker')) {
          category = 'Footwear';
        } else {
          category = 'General';
        }
      }
    } catch (e) {
      print('⚠️ Error processing collection: $e');
      category = 'General';
    }

    // Extract tags
    List<String> tags = [];
    try {
      print('🔍 Processing tags...');
      if (json['tags'] != null) {
        print('🔍 Tags type: ${json['tags'].runtimeType}');
        print('🔍 Tags content: ${json['tags']}');

        if (json['tags'] is List) {
          tags = (json['tags'] as List)
              .map((tag) {
                print('🔍 Processing tag: $tag (type: ${tag.runtimeType})');
                if (tag is Map<String, dynamic>) {
                  return tag['value'] ?? '';
                }
                return '';
              })
              .where((tag) => tag.isNotEmpty)
              .cast<String>()
              .toList();
        }
      }
    } catch (e) {
      print('⚠️ Error processing tags: $e');
    }

    print('🔍 Creating Product object...');
    print('🔍 Constructor parameters:');
    print('  - id: ${json['id']}');
    print('  - title: ${json['title']}');
    print('  - description: ${json['description'] ?? ''}');
    print('  - price: $price');
    print('  - originalPrice: $originalPrice');
    print('  - images: $images');
    print('  - category: $category');
    print('  - categoryId: $categoryId');
    print('  - tags: $tags');
    print('  - rating: ${(json['rating'] as num?)?.toDouble() ?? 4.0}');
    print('  - reviewCount: ${json['review_count'] ?? 0}');
    print('  - inStock: ${json['in_stock'] ?? true}');
    print('  - stockQuantity: ${json['stock_quantity'] ?? 0}');
    print('  - variants: ${json['variants']}');
    print('  - specifications: ${json['specifications']}');
    print('  - isFeatured: ${json['is_featured'] ?? false}');
    print('  - isNew: ${json['is_new'] ?? false}');
    print('  - isOnSale: ${json['is_on_sale'] ?? false}');
    print(
        '  - discountPercentage: ${json['discount_percentage'] != null ? (json['discount_percentage'] as num).toDouble() : null}');
    print(
        '  - createdAt: ${json['created_at'] ?? DateTime.now().toIso8601String()}');
    print(
        '  - updatedAt: ${json['updated_at'] ?? DateTime.now().toIso8601String()}');

    return Product(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      price: price,
      originalPrice: originalPrice,
      priceEur: priceEur,
      priceUsd: priceUsd,
      images: images,
      category: category,
      categoryId: categoryId,
      tags: tags,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      reviewCount: json['review_count'] ?? 0,
      inStock: json['in_stock'] ?? true,
      stockQuantity: json['stock_quantity'] ?? 0,
      variants: json['variants'] is List ? (json['variants'] as List) : null,
      specifications: json['specifications'],
      isFeatured: json['is_featured'] ?? false,
      isNew: json['is_new'] ?? false,
      isOnSale: json['is_on_sale'] ?? false,
      discountPercentage: json['discount_percentage'] != null
          ? (json['discount_percentage'] as num).toDouble()
          : null,
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'price_eur': priceEur,
      'price_usd': priceUsd,
      'images': images,
      'category': category,
      'category_id': categoryId,
      'tags': tags,
      'rating': rating,
      'review_count': reviewCount,
      'in_stock': inStock,
      'stock_quantity': stockQuantity,
      'variants': variants,
      'specifications': specifications,
      'is_featured': isFeatured,
      'is_new': isNew,
      'is_on_sale': isOnSale,
      'discount_percentage': discountPercentage,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    double? originalPrice,
    double? priceEur,
    double? priceUsd,
    List<String>? images,
    String? category,
    String? categoryId,
    List<String>? tags,
    double? rating,
    int? reviewCount,
    bool? inStock,
    int? stockQuantity,
    List<dynamic>? variants,
    Map<String, dynamic>? specifications,
    bool? isFeatured,
    bool? isNew,
    bool? isOnSale,
    double? discountPercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      priceEur: priceEur ?? this.priceEur,
      priceUsd: priceUsd ?? this.priceUsd,
      images: images ?? this.images,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      tags: tags ?? this.tags,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      inStock: inStock ?? this.inStock,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      variants: variants ?? this.variants,
      specifications: specifications ?? this.specifications,
      isFeatured: isFeatured ?? this.isFeatured,
      isNew: isNew ?? this.isNew,
      isOnSale: isOnSale ?? this.isOnSale,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, title: $title, price: $price, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
