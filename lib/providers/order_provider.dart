import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();
  
  List<Order> _orders = [];
  List<Order> _activeOrders = [];
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _dashboardStats;

  List<Order> get orders => _orders;
  List<Order> get activeOrders => _activeOrders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get dashboardStats => _dashboardStats;

  Future<Order?> createOrder({
    required String userId,
    required int tableNumber,
    required double totalAmount,
    required PaymentMethod paymentMethod,
    required List<CartItem> items,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _orderService.createOrder(
        userId: userId,
        tableNumber: tableNumber,
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
        items: items,
      );
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> loadUserOrders(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getUserOrders(userId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getAllOrders();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadActiveOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activeOrders = await _orderService.getActiveOrders();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _orderService.updateOrderStatus(orderId, status);
      
      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        await loadAllOrders();
      }
      
      final activeIndex = _activeOrders.indexWhere((o) => o.id == orderId);
      if (activeIndex >= 0) {
        await loadActiveOrders();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadDashboardStats() async {
    try {
      _dashboardStats = await _orderService.getDashboardStats();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
