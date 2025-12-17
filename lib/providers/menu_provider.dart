import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';

class MenuProvider extends ChangeNotifier {
  final MenuService _menuService = MenuService();
  
  List<Category> _categories = [];
  List<MenuItem> _menuItems = [];
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;
  List<MenuItem> get menuItems => _menuItems;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<MenuItem> get filteredMenuItems {
    var items = _menuItems;
    
    // Filter by category
    if (_selectedCategoryId != null) {
      items = items.where((item) => item.categoryId == _selectedCategoryId).toList();
    }
    
    // Filter by search query (name only)
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      items = items.where((item) =>
          item.name.toLowerCase().contains(query)
      ).toList();
    }
    
    return items;
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _menuService.getCategories();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMenuItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _menuItems = await _menuService.getMenuItems();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAll({bool includeUnavailable = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _menuService.getCategories();
      _menuItems = includeUnavailable 
          ? await _menuService.getAllMenuItems()
          : await _menuService.getMenuItems();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  String getCategoryName(String? categoryId) {
    if (categoryId == null) return 'Unknown';
    final category = _categories.where((c) => c.id == categoryId).firstOrNull;
    return category?.name ?? 'Unknown';
  }
}
