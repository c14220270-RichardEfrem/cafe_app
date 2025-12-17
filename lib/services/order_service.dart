import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class OrderService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Order> createOrder({
    required String userId,
    required int tableNumber,
    required double totalAmount,
    required PaymentMethod paymentMethod,
    required List<CartItem> items,
  }) async {
    // Determine initial status based on payment method
    final initialStatus = paymentMethod == PaymentMethod.qris
        ? OrderStatus.processing.name
        : OrderStatus.pending.name;

    // Create order
    final orderResponse = await _client.from('orders').insert({
      'user_id': userId,
      'table_number': tableNumber,
      'total_amount': totalAmount,
      'payment_method': paymentMethod.name,
      'status': initialStatus,
    }).select().single();

    final orderId = orderResponse['id'] as String;

    // Create order items
    final orderItems = items.map((item) => item.toOrderItemJson(orderId)).toList();
    await _client.from('order_items').insert(orderItems);

    // Fetch complete order with items
    return await getOrderById(orderId);
  }

  Future<Order> getOrderById(String orderId) async {
    final response = await _client
        .from('orders')
        .select('''
          *,
          profiles(name),
          order_items(*, menu_items(name))
        ''')
        .eq('id', orderId)
        .single();

    return Order.fromJson(response);
  }

  Future<List<Order>> getUserOrders(String userId) async {
    final response = await _client
        .from('orders')
        .select('''
          *,
          order_items(*, menu_items(name))
        ''')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Order.fromJson(json))
        .toList();
  }

  Future<List<Order>> getAllOrders({OrderStatus? status}) async {
    var query = _client.from('orders').select('''
      *,
      profiles(name),
      order_items(*, menu_items(name))
    ''');

    if (status != null) {
      query = query.eq('status', status.name);
    }

    final response = await query.order('created_at', ascending: false);

    return (response as List)
        .map((json) => Order.fromJson(json))
        .toList();
  }

  Future<List<Order>> getActiveOrders() async {
    final response = await _client
        .from('orders')
        .select('''
          *,
          profiles(name),
          order_items(*, menu_items(name))
        ''')
        .or('status.eq.pending,status.eq.processing')
        .order('created_at', ascending: true);

    return (response as List)
        .map((json) => Order.fromJson(json))
        .toList();
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _client.from('orders').update({
      'status': status.name,
    }).eq('id', orderId);
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    // Today's orders
    final todayOrders = await _client
        .from('orders')
        .select()
        .gte('created_at', startOfDay.toIso8601String());

    // Calculate stats
    int totalOrders = (todayOrders as List).length;
    double totalRevenue = 0;
    int pendingOrders = 0;
    int processingOrders = 0;
    int completedOrders = 0;

    for (var order in todayOrders) {
      totalRevenue += (order['total_amount'] as num).toDouble();
      switch (order['status']) {
        case 'pending':
          pendingOrders++;
          break;
        case 'processing':
          processingOrders++;
          break;
        case 'done':
          completedOrders++;
          break;
      }
    }

    return {
      'totalOrders': totalOrders,
      'totalRevenue': totalRevenue,
      'pendingOrders': pendingOrders,
      'processingOrders': processingOrders,
      'completedOrders': completedOrders,
    };
  }

  Stream<List<Map<String, dynamic>>> subscribeToOrders() {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }
}
