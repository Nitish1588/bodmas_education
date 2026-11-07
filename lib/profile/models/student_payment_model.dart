
class CreatePaymentOrder {
  final int paymentRecordId;
  final String orderId;
  final int amount; // Razorpay amount in paise
  final String currency;
  final int serviceId;
  final String serviceName;
  final String razorpayKey;
  final double finalAmount;
  final double discount;
  final String? couponCode;

  const CreatePaymentOrder({
    required this.paymentRecordId,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.serviceId,
    required this.serviceName,
    required this.razorpayKey,
    required this.finalAmount,
    required this.discount,
    this.couponCode,
  });

  factory CreatePaymentOrder.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : <String, dynamic>{};

    return CreatePaymentOrder(
      paymentRecordId: _int(data['payment_record_id']),
      orderId: data['order_id']?.toString() ?? '',
      amount: _int(data['amount']),
      currency: data['currency']?.toString() ?? 'INR',
      serviceId: _int(data['service_id']),
      serviceName: data['service_name']?.toString() ?? '',
      razorpayKey: data['razorpay_key']?.toString() ?? '',
      finalAmount: _double(data['final_amount']),
      discount: _double(data['discount']),
      couponCode: data['coupon_code']?.toString(),
    );
  }
}

class PaymentHistoryResponse {
  final List<PaymentHistoryItem> payments;
  final int currentPage;
  final int lastPage;
  final int total;

  const PaymentHistoryResponse({
    required this.payments,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory PaymentHistoryResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    final outer = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : <String, dynamic>{};

    final records = outer['data'] is List
        ? outer['data'] as List
        : <dynamic>[];

    return PaymentHistoryResponse(
      payments: records
          .whereType<Map>()
          .map(
            (item) => PaymentHistoryItem.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList(),
      currentPage: _int(outer['current_page'], fallback: 1),
      lastPage: _int(outer['last_page'], fallback: 1),
      total: _int(outer['total']),
    );
  }
}

class PaymentHistoryItem {
  final int id;
  final String? orderId;
  final String productName;
  final int productId;
  final String paymentType;
  final String packageType;
  final double price;
  final double amount;
  final double gst;
  final double gstAmount;
  final String currency;
  final String paymentStatus;
  final String? paymentMethod;
  final String? transactionDate;
  final String? createdAt;
  final String? paymentId;

  const PaymentHistoryItem({
    required this.id,
    this.orderId,
    required this.productName,
    required this.productId,
    required this.paymentType,
    required this.packageType,
    required this.price,
    required this.amount,
    required this.gst,
    required this.gstAmount,
    required this.currency,
    required this.paymentStatus,
    this.paymentMethod,
    this.transactionDate,
    this.createdAt,
    this.paymentId,
  });

  factory PaymentHistoryItem.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryItem(
      id: _int(json['id']),
      orderId: json['order_id']?.toString(),
      productName: json['product_name']?.toString() ?? 'Service',
      productId: _int(json['product_id']),
      paymentType: json['payment_type']?.toString() ?? '-',
      packageType: json['package_type']?.toString() ?? '-',
      price: _double(json['price']),
      amount: _double(json['amount']),
      gst: _double(json['gst']),
      gstAmount: _double(json['gst_amount']),
      currency: json['currency']?.toString() ?? 'INR',
      paymentStatus: json['payment_status']?.toString() ?? 'unknown',
      paymentMethod: json['payment_method']?.toString(),
      transactionDate: json['txn_date']?.toString(),
      createdAt: json['created_at']?.toString(),
      paymentId: json['payment_id']?.toString(),
    );
  }
}

int _int(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
