import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/navigation_service.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../utils/app_colors.dart';
import 'cached_image_widget.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final bool isGridView;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.isGridView = true,
    this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shadowAnimation;
  late Animation<double> _opacityAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _shadowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onHover(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });
    if (isHovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  Widget _buildProductImage(String imagePath, bool isDark) {
    return CachedImageWidget(
      imageUrl: imagePath,
      fit: BoxFit.cover,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),

    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return widget.isGridView ? _buildGridCard(isDark) : _buildListCard(isDark);
  }

  Widget _buildGridCard(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine font sizes based on screen width
        double categoryFontSize,
            titleFontSize,
            ratingFontSize,
            priceFontSize,
            originalPriceFontSize;

        if (constraints.maxWidth > 1200) {
          // Desktop - 6 cards (smaller fonts)
          categoryFontSize = 8;
          titleFontSize = 11;
          ratingFontSize = 8;
          priceFontSize = 12;
          originalPriceFontSize = 9;
        } else if (constraints.maxWidth > 768) {
          // Tablet - 3 cards (medium fonts)
          categoryFontSize = 10;
          titleFontSize = 13;
          ratingFontSize = 10;
          priceFontSize = 14;
          originalPriceFontSize = 11;
        } else {
          // Mobile - 2 cards (larger fonts)
          categoryFontSize = 11;
          titleFontSize = 14;
          ratingFontSize = 11;
          priceFontSize = 16;
          originalPriceFontSize = 12;
        }

        return MouseRegion(
          onEnter: (_) => _onHover(true),
          onExit: (_) => _onHover(false),
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: GestureDetector(
                  onTap: widget.onTap,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.cardBackgroundDark
                          : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isHovered
                            ? (isDark
                                ? AppColors.cardHoverBorderDark
                                : AppColors.cardHoverBorder)
                            : Colors.transparent,
                        width: _isHovered ? 2 : 0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _isHovered
                              ? (isDark
                                  ? AppColors.cardHoverShadowDark
                                      .withOpacity(_shadowAnimation.value)
                                  : AppColors.cardHoverShadow
                                      .withOpacity(_shadowAnimation.value))
                              : (isDark
                                  ? AppColors.cardShadowDark
                                  : AppColors.shadowLight),
                          blurRadius: _isHovered ? 20 : 12,
                          offset: Offset(0, _isHovered ? 12 : 6),
                          spreadRadius: _isHovered ? 2 : 0,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Image with Enhanced Badges
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20)),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: isDark
                                        ? AppColors.getCardGradientDark(
                                            AppColors.primary)
                                        : AppColors.getCardGradient(
                                            AppColors.primary),
                                  ),
                                  child: widget.product.images.isNotEmpty
                                      ? CachedImageWidget(
                                          imageUrl: widget.product.images.first,
                                          fit: BoxFit.cover,
                                    
                                          productTitle: widget.product.title,
                                        )
                                      : Container(
                                          color: isDark
                                              ? AppColors.backgroundTertiaryDark
                                              : AppColors.gray100,
                                          child: Icon(
                                            Icons.image,
                                            color: isDark
                                                ? AppColors.textTertiaryDark
                                                : AppColors.gray400,
                                            size: 40,
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            // Enhanced Hover Overlay
                            if (_isHovered)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primary.withOpacity(
                                            0.2 * _shadowAnimation.value),
                                        AppColors.primary.withOpacity(
                                            0.1 * _shadowAnimation.value),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(20)),
                                  ),
                                  child: Center(
                                    child: AnimatedOpacity(
                                      opacity: _opacityAnimation.value,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          gradient: AppColors.primaryGradient,
                                          borderRadius:
                                              BorderRadius.circular(25),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withOpacity(0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          'Quick View',
                                          style: GoogleFonts.poppins(
                                            color: AppColors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                            // Enhanced Badges
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (widget.product.isNew)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: AppColors.secondaryGradient,
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.secondary
                                                .withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'NEW',
                                        style: GoogleFonts.poppins(
                                          color: AppColors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  if (widget.product.isOnSale &&
                                      widget.product.discountPercentage != null)
                                    Container(
                                      margin: const EdgeInsets.only(top: 6),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: AppColors.roseGradient,
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                AppColors.rose.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        '${widget.product.discountPercentage!.toInt()}% OFF',
                                        style: GoogleFonts.poppins(
                                          color: AppColors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Enhanced Wishlist Button
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Consumer<WishlistProvider>(
                                builder: (context, wishlistProvider, child) {
                                  final isInWishlist = wishlistProvider
                                      .isInWishlist(widget.product.id);
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.backgroundSecondaryDark
                                              .withOpacity(0.9)
                                          : AppColors.white.withOpacity(0.95),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: isDark
                                              ? AppColors.cardShadowDark
                                              : AppColors.shadowLight,
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        isInWishlist
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isInWishlist
                                            ? AppColors.rose
                                            : (isDark
                                                ? AppColors.textSecondaryDark
                                                : AppColors.textSecondary),
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        wishlistProvider
                                            .toggleWishlist(widget.product);
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),

                        // Enhanced Product Info
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category with Enhanced Styling
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: AppColors.getCardGradient(
                                      AppColors.primary),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  widget.product.category.isNotEmpty 
                                    ? widget.product.category.toUpperCase() 
                                    : 'PRODUCT',
                                  style: GoogleFonts.poppins(
                                    fontSize: categoryFontSize,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Title with Enhanced Typography
                              Text(
                                widget.product.title,
                                style: GoogleFonts.poppins(
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimary,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),

                              // Enhanced Rating
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.accentGradient,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.star,
                                          size: ratingFontSize,
                                          color: AppColors.white,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          widget.product.rating.toString(),
                                          style: GoogleFonts.poppins(
                                            fontSize: ratingFontSize,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '(${widget.product.reviewCount})',
                                    style: GoogleFonts.poppins(
                                      fontSize: ratingFontSize,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Enhanced Price Display (show EUR and USD if available)
                              Row(
                                children: [
                                  if (widget.product.priceEur != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        gradient: AppColors.primaryGradient,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '€${widget.product.priceEur!.toStringAsFixed(2)}',
                                        style: GoogleFonts.poppins(
                                          fontSize: priceFontSize,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  if (widget.product.priceUsd != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.backgroundSecondaryDark
                                            : AppColors.gray800,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '\$${widget.product.priceUsd!.toStringAsFixed(2)}',
                                        style: GoogleFonts.poppins(
                                          fontSize: priceFontSize,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (widget.product.priceEur == null &&
                                      widget.product.priceUsd == null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        gradient: AppColors.primaryGradient,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '\$${widget.product.price.toStringAsFixed(2)}',
                                        style: GoogleFonts.poppins(
                                          fontSize: priceFontSize,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (widget.product.originalPrice != null &&
                                      widget.product.originalPrice! >
                                          widget.product.price) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '\$${widget.product.originalPrice!.toStringAsFixed(2)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: originalPriceFontSize,
                                        color: isDark
                                            ? AppColors.textTertiaryDark
                                            : AppColors.textTertiary,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildListCard(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBackgroundDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.cardShadowDark : AppColors.shadowLight,
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Enhanced Product Image
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Make image size responsive
                      double imageSize = constraints.maxWidth < 360 ? 70 : 90;
                      return Container(
                        width: imageSize,
                        height: imageSize,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: isDark
                              ? AppColors.getCardGradientDark(AppColors.primary)
                              : AppColors.getCardGradient(AppColors.primary),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: widget.product.images.isNotEmpty
                              ? CachedImageWidget(
                                  imageUrl: widget.product.images.first,
                                  fit: BoxFit.cover,
                                  borderRadius: BorderRadius.circular(16),
                            
                                  productTitle: widget.product.title,
                                )
                              : Center(
                                  child: Icon(
                                    Icons.image,
                                    color: isDark
                                        ? AppColors.textTertiaryDark
                                        : AppColors.gray400,
                                    size: imageSize * 0.3,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 16),

                  // Enhanced Product Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            gradient:
                                AppColors.getCardGradient(AppColors.primary),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.product.category.isNotEmpty 
                              ? widget.product.category.toUpperCase() 
                              : 'PRODUCT',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.product.title,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 12,
                                      color: AppColors.white,
                                    ),
                                    const SizedBox(width: 2),
                                    Flexible(
                                      child: Text(
                                        '${widget.product.rating} (${widget.product.reviewCount})',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          children: [
                            if (widget.product.priceEur != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '€${widget.product.priceEur!.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            if (widget.product.priceUsd != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.backgroundSecondaryDark
                                      : AppColors.gray800,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '\$${widget.product.priceUsd!.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                            if (widget.product.priceEur == null &&
                                widget.product.priceUsd == null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '\$${widget.product.price.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                            if (widget.product.originalPrice != null &&
                                widget.product.originalPrice! >
                                    widget.product.price) ...[
                              const SizedBox(width: 8),
                              Text(
                                '\$${widget.product.originalPrice!.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Enhanced Action Buttons
                  Column(
                    children: [
                      Consumer<WishlistProvider>(
                        builder: (context, wishlistProvider, child) {
                          final isInWishlist =
                              wishlistProvider.isInWishlist(widget.product.id);
                          return Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.backgroundSecondaryDark
                                  : AppColors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? AppColors.cardShadowDark
                                      : AppColors.shadowLight,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(
                                isInWishlist
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isInWishlist
                                    ? AppColors.rose
                                    : (isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondary),
                                size: 22,
                              ),
                              onPressed: () {
                                wishlistProvider.toggleWishlist(widget.product);
                              },
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Consumer<CartProvider>(
                        builder: (context, cartProvider, child) {
                          final isInCart =
                              cartProvider.items.containsKey(widget.product.id);
                          return Container(
                            decoration: BoxDecoration(
                              gradient: isInCart
                                  ? AppColors.successGradient
                                  : AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: (isInCart
                                          ? AppColors.success
                                          : AppColors.primary)
                                      .withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                if (isInCart) {
                                  cartProvider
                                      .removeFromCart(widget.product.id);
                                } else {
                                  // Navigate to product detail to select size and color
                                  AppNavigation.navigate('/product/${widget.product.id}');
                                  
                                  // Show message guiding user to select options
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please select size and color before adding to cart'),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: AppColors.white,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                isInCart ? 'Added' : 'Select Options',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
