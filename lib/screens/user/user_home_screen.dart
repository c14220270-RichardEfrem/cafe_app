import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../utils/currency_formatter.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final menuProvider = context.watch<MenuProvider>();
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${authProvider.currentUser?.name ?? 'User'}!'),
        actions: [
          // Order history
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
              );
            },
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
            },
          ),
        ],
      ),
      body: menuProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search menu...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: menuProvider.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => menuProvider.setSearchQuery(''),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    onChanged: (value) => menuProvider.setSearchQuery(value),
                  ),
                ),
                // Category filter
                SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: menuProvider.selectedCategoryId == null,
                          onSelected: (_) => menuProvider.selectCategory(null),
                        ),
                      ),
                      ...menuProvider.categories.map((category) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FilterChip(
                            label: Text(category.name),
                            selected: menuProvider.selectedCategoryId == category.id,
                            onSelected: (_) => menuProvider.selectCategory(category.id),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Menu items
                Expanded(
                  child: menuProvider.filteredMenuItems.isEmpty
                      ? const Center(
                          child: Text('No menu items available'),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: menuProvider.filteredMenuItems.length,
                          itemBuilder: (context, index) {
                            final item = menuProvider.filteredMenuItems[index];
                            final quantity = cartProvider.getItemQuantity(item.id);

                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Image placeholder
                                  AspectRatio(
                                    aspectRatio: 1,
                                    child: Container(
                                      color: Colors.brown[100],
                                      child: item.imageUrl != null
                                          ? Image.network(
                                              item.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(
                                                Icons.coffee,
                                                size: 48,
                                                color: Colors.brown,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.coffee,
                                              size: 48,
                                              color: Colors.brown,
                                            ),
                                    ),
                                  ),
                                  // Details
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          CurrencyFormatter.formatIdr(item.price),
                                          style: TextStyle(
                                            color: Theme.of(context).primaryColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        // Add to cart button
                                        if (quantity == 0)
                                          SizedBox(
                                            width: double.infinity,
                                            height: 32,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                cartProvider.addItem(item);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text('${item.name} added to cart'),
                                                    duration: const Duration(seconds: 1),
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                              ),
                                              child: const Text('Add', style: TextStyle(fontSize: 12)),
                                            ),
                                          )
                                        else
                                          SizedBox(
                                            height: 32,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 32,
                                                  height: 32,
                                                  child: IconButton(
                                                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                                                    onPressed: () {
                                                      cartProvider.updateQuantity(
                                                        item,
                                                        quantity - 1,
                                                      );
                                                    },
                                                    padding: EdgeInsets.zero,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                                  child: Text(
                                                    '$quantity',
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 32,
                                                  height: 32,
                                                  child: IconButton(
                                                    icon: const Icon(Icons.add_circle_outline, size: 20),
                                                    onPressed: () {
                                                      cartProvider.updateQuantity(
                                                        item,
                                                        quantity + 1,
                                                      );
                                                    },
                                                    padding: EdgeInsets.zero,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: cartProvider.itemCount > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              },
              icon: Badge(
                label: Text('${cartProvider.itemCount}'),
                child: const Icon(Icons.shopping_cart),
              ),
              label: Text(CurrencyFormatter.formatIdr(cartProvider.totalAmount)),
            )
          : null,
    );
  }
}
