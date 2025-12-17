class OrderItem {
  final String id;
  final String orderId;
  final String menuItemId;
  final int quantity;
  final double price;
  final String? notes;
  final DateTime createdAt;
  
  // Joined data
  final String? menuItemName;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    required this.quantity,
    required this.price,
    this.notes,
    required this.createdAt,
    this.menuItemName,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    String? itemName;
    if (json['menu_items'] != null) {
      itemName = json['menu_items']['name'] as String?;
    }
    
    return OrderItem(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      menuItemId: json['menu_item_id'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      menuItemName: itemName,
    );
  }

  double get totalPrice => price * quantity;
}
