import 'order_item.dart';

enum OrderStatus { pending, processing, done, cancelled }

enum PaymentMethod { cash, qris }

class Order {
  final String id;
  final String userId;
  final int tableNumber;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Joined data
  final String? userName;
  final List<OrderItem>? items;

  Order({
    required this.id,
    required this.userId,
    required this.tableNumber,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    String? name;
    if (json['profiles'] != null) {
      name = json['profiles']['name'] as String?;
    }

    List<OrderItem>? orderItems;
    if (json['order_items'] != null) {
      orderItems = (json['order_items'] as List)
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return Order(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      tableNumber: json['table_number'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == json['payment_method'],
        orElse: () => PaymentMethod.cash,
      ),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userName: name,
      items: orderItems,
    );
  }

  String get statusDisplay {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending Payment';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.done:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get paymentMethodDisplay {
    switch (paymentMethod) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.qris:
        return 'QRIS';
    }
  }
}
