import 'package:flutter/material.dart';
import '../models/models.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  int _tableNumber = 1;

  List<CartItem> get items => List.unmodifiable(_items);
  int get tableNumber => _tableNumber;
  
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  
  double get totalAmount => _items.fold(0, (sum, item) => sum + item.totalPrice);

  void setTableNumber(int number) {
    _tableNumber = number;
    notifyListeners();
  }

  void addItem(MenuItem menuItem, {String? notes}) {
    final existingIndex = _items.indexWhere(
      (item) => item.menuItem.id == menuItem.id && item.notes == notes,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(menuItem: menuItem, notes: notes));
    }
    notifyListeners();
  }

  void removeItem(MenuItem menuItem) {
    _items.removeWhere((item) => item.menuItem.id == menuItem.id);
    notifyListeners();
  }

  void updateQuantity(MenuItem menuItem, int quantity) {
    final index = _items.indexWhere((item) => item.menuItem.id == menuItem.id);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void updateNotes(MenuItem menuItem, String? notes) {
    final index = _items.indexWhere((item) => item.menuItem.id == menuItem.id);
    if (index >= 0) {
      _items[index].notes = notes;
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  bool containsItem(String menuItemId) {
    return _items.any((item) => item.menuItem.id == menuItemId);
  }

  int getItemQuantity(String menuItemId) {
    final item = _items.where((item) => item.menuItem.id == menuItemId).firstOrNull;
    return item?.quantity ?? 0;
  }
}
