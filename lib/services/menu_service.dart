import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class MenuService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Category>> getCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .order('name');

    return (response as List)
        .map((json) => Category.fromJson(json))
        .toList();
  }

  Future<List<MenuItem>> getMenuItems({String? categoryId}) async {
    var query = _client.from('menu_items').select();

    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }

    final response = await query
        .eq('is_available', true)
        .order('name');

    return (response as List)
        .map((json) => MenuItem.fromJson(json))
        .toList();
  }

  Future<List<MenuItem>> getAllMenuItems() async {
    final response = await _client
        .from('menu_items')
        .select()
        .order('name');

    return (response as List)
        .map((json) => MenuItem.fromJson(json))
        .toList();
  }

  Future<MenuItem> addMenuItem(MenuItem item) async {
    final response = await _client.from('menu_items').insert({
      'name': item.name,
      'description': item.description,
      'price': item.price,
      'category_id': item.categoryId,
      'image_url': item.imageUrl,
      'is_available': item.isAvailable,
    }).select().single();

    return MenuItem.fromJson(response);
  }

  Future<void> updateMenuItem(MenuItem item) async {
    await _client.from('menu_items').update({
      'name': item.name,
      'description': item.description,
      'price': item.price,
      'category_id': item.categoryId,
      'image_url': item.imageUrl,
      'is_available': item.isAvailable,
    }).eq('id', item.id);
  }

  Future<void> deleteMenuItem(String id) async {
    await _client.from('menu_items').delete().eq('id', id);
  }

  Future<Category> addCategory(String name, String? description) async {
    final response = await _client.from('categories').insert({
      'name': name,
      'description': description,
    }).select().single();

    return Category.fromJson(response);
  }

  Future<void> deleteCategory(String id) async {
    await _client.from('categories').delete().eq('id', id);
  }
}
