class Order {
  final String id;
  final String displayId;
  final String status;
  final String fulfillmentStatus;
  final String paymentStatus;
  final double total;
  final double subtotal;
  final double taxTotal;
  final double shippingTotal;
  final double discountTotal;
  final String currencyCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem> items;
  final ShippingAddress? shippingAddress;
  final BillingAddress? billingAddress;
  final List<Payment> payments;
  final List<Fulfillment> fulfillments;

  Order({
    required this.id,
    required this.displayId,
    required this.status,
    required this.fulfillmentStatus,
    required this.paymentStatus,
    required this.total,
    required this.subtotal,
    required this.taxTotal,
    required this.shippingTotal,
    required this.discountTotal,
    required this.currencyCode,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    this.shippingAddress,
    this.billingAddress,
    required this.payments,
    required this.fulfillments,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      displayId: json['display_id'] ?? '',
      status: json['status'] ?? '',
      fulfillmentStatus: json['fulfillment_status'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      total: (json['total'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      taxTotal: (json['tax_total'] ?? 0).toDouble(),
      shippingTotal: (json['shipping_total'] ?? 0).toDouble(),
      discountTotal: (json['discount_total'] ?? 0).toDouble(),
      currencyCode: json['currency_code'] ?? 'USD',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
      items: (json['items'] as List? ?? [])
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      shippingAddress: json['shipping_address'] != null
          ? ShippingAddress.fromJson(json['shipping_address'])
          : null,
      billingAddress: json['billing_address'] != null
          ? BillingAddress.fromJson(json['billing_address'])
          : null,
      payments: (json['payments'] as List? ?? [])
          .map((payment) => Payment.fromJson(payment))
          .toList(),
      fulfillments: (json['fulfillments'] as List? ?? [])
          .map((fulfillment) => Fulfillment.fromJson(fulfillment))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_id': displayId,
      'status': status,
      'fulfillment_status': fulfillmentStatus,
      'payment_status': paymentStatus,
      'total': total,
      'subtotal': subtotal,
      'tax_total': taxTotal,
      'shipping_total': shippingTotal,
      'discount_total': discountTotal,
      'currency_code': currencyCode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'shipping_address': shippingAddress?.toJson(),
      'billing_address': billingAddress?.toJson(),
      'payments': payments.map((payment) => payment.toJson()).toList(),
      'fulfillments': fulfillments.map((fulfillment) => fulfillment.toJson()).toList(),
    };
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'canceled':
        return 'Canceled';
      case 'requires_action':
        return 'Requires Action';
      default:
        return status;
    }
  }

  String get fulfillmentStatusDisplay {
    switch (fulfillmentStatus) {
      case 'fulfilled':
        return 'Fulfilled';
      case 'not_fulfilled':
        return 'Not Fulfilled';
      case 'partially_fulfilled':
        return 'Partially Fulfilled';
      case 'returned':
        return 'Returned';
      case 'partially_returned':
        return 'Partially Returned';
      case 'shipped':
        return 'Shipped';
      case 'partially_shipped':
        return 'Partially Shipped';
      case 'requires_action':
        return 'Requires Action';
      case 'canceled':
        return 'Canceled';
      default:
        return fulfillmentStatus;
    }
  }

  String get paymentStatusDisplay {
    switch (paymentStatus) {
      case 'awaiting':
        return 'Awaiting Payment';
      case 'captured':
        return 'Paid';
      case 'partially_refunded':
        return 'Partially Refunded';
      case 'refunded':
        return 'Refunded';
      case 'canceled':
        return 'Canceled';
      case 'requires_action':
        return 'Requires Action';
      default:
        return paymentStatus;
    }
  }
}

class OrderItem {
  final String id;
  final String title;
  final int quantity;
  final double unitPrice;
  final double total;
  final String? thumbnail;
  final Map<String, dynamic>? variant;
  final String? color;
  final String? size;

  OrderItem({
    required this.id,
    required this.title,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.thumbnail,
    this.variant,
    this.color,
    this.size,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: (json['unit_price'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      thumbnail: json['thumbnail'],
      variant: json['variant'],
      color: json['color'],
      size: json['size'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total': total,
      'thumbnail': thumbnail,
      'variant': variant,
      'color': color,
      'size': size,
    };
  }
}

class ShippingAddress {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? company;
  final String? address1;
  final String? address2;
  final String? city;
  final String? countryCode;
  final String? province;
  final String? postalCode;
  final String? phone;

  ShippingAddress({
    required this.id,
    this.firstName,
    this.lastName,
    this.company,
    this.address1,
    this.address2,
    this.city,
    this.countryCode,
    this.province,
    this.postalCode,
    this.phone,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      id: json['id'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      company: json['company'],
      address1: json['address_1'],
      address2: json['address_2'],
      city: json['city'],
      countryCode: json['country_code'],
      province: json['province'],
      postalCode: json['postal_code'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'company': company,
      'address_1': address1,
      'address_2': address2,
      'city': city,
      'country_code': countryCode,
      'province': province,
      'postal_code': postalCode,
      'phone': phone,
    };
  }

  String get fullName => '${firstName ?? ''} ${lastName ?? ''}'.trim();
  String get fullAddress => '${address1 ?? ''} ${address2 ?? ''} ${city ?? ''} ${province ?? ''} ${postalCode ?? ''}'.trim();
}

class BillingAddress extends ShippingAddress {
  BillingAddress({
    required super.id,
    super.firstName,
    super.lastName,
    super.company,
    super.address1,
    super.address2,
    super.city,
    super.countryCode,
    super.province,
    super.postalCode,
    super.phone,
  });

  factory BillingAddress.fromJson(Map<String, dynamic> json) {
    return BillingAddress(
      id: json['id'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      company: json['company'],
      address1: json['address_1'],
      address2: json['address_2'],
      city: json['city'],
      countryCode: json['country_code'],
      province: json['province'],
      postalCode: json['postal_code'],
      phone: json['phone'],
    );
  }
}

class Payment {
  final String id;
  final String providerId;
  final double amount;
  final String currencyCode;
  final String status;
  final Map<String, dynamic>? data;

  Payment({
    required this.id,
    required this.providerId,
    required this.amount,
    required this.currencyCode,
    required this.status,
    this.data,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? '',
      providerId: json['provider_id'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currencyCode: json['currency_code'] ?? 'USD',
      status: json['status'] ?? '',
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'amount': amount,
      'currency_code': currencyCode,
      'status': status,
      'data': data,
    };
  }
}

class Fulfillment {
  final String id;
  final String providerId;
  final String status;
  final List<FulfillmentItem> items;
  final String? trackingNumber;
  final String? trackingUrl;
  final DateTime? shippedAt;

  Fulfillment({
    required this.id,
    required this.providerId,
    required this.status,
    required this.items,
    this.trackingNumber,
    this.trackingUrl,
    this.shippedAt,
  });

  factory Fulfillment.fromJson(Map<String, dynamic> json) {
    return Fulfillment(
      id: json['id'] ?? '',
      providerId: json['provider_id'] ?? '',
      status: json['status'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((item) => FulfillmentItem.fromJson(item))
          .toList(),
      trackingNumber: json['tracking_number'],
      trackingUrl: json['tracking_url'],
      shippedAt: json['shipped_at'] != null
          ? DateTime.parse(json['shipped_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'status': status,
      'items': items.map((item) => item.toJson()).toList(),
      'tracking_number': trackingNumber,
      'tracking_url': trackingUrl,
      'shipped_at': shippedAt?.toIso8601String(),
    };
  }
}

class FulfillmentItem {
  final String id;
  final String itemId;
  final int quantity;

  FulfillmentItem({
    required this.id,
    required this.itemId,
    required this.quantity,
  });

  factory FulfillmentItem.fromJson(Map<String, dynamic> json) {
    return FulfillmentItem(
      id: json['id'] ?? '',
      itemId: json['item_id'] ?? '',
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'quantity': quantity,
    };
  }
} 