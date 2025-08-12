import 'product.dart';

class CartItem {
  final Product product;
  final int quantity;
  final Map<String, dynamic>? selectedOptions;

  CartItem({
    required this.product,
    required this.quantity,
    this.selectedOptions,
  });

  double get totalPrice => product.price * quantity;
  
  double get totalOriginalPrice => 
      (product.originalPrice ?? product.price) * quantity;
  
  double get totalDiscount => totalOriginalPrice - totalPrice;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product']),
      quantity: json['quantity'],
      selectedOptions: json['selected_options'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'selected_options': selectedOptions,
    };
  }

  CartItem copyWith({
    Product? product,
    int? quantity,
    Map<String, dynamic>? selectedOptions,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions ?? this.selectedOptions,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && 
           other.product.id == product.id &&
           other.selectedOptions == selectedOptions;
  }

  @override
  int get hashCode => 
      product.id.hashCode ^ 
      selectedOptions.hashCode;

  @override
  String toString() {
    return 'CartItem(product: ${product.title}, quantity: $quantity)';
  }
} 