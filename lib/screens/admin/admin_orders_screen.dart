import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../utils/currency_formatter.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  OrderStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadAllOrders();
    });
  }

  List<Order> get filteredOrders {
    final orders = context.read<OrderProvider>().orders;
    if (_filterStatus == null) return orders;
    return orders.where((o) => o.status == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    return Column(
      children: [
        // Filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _filterStatus == null,
                onSelected: (_) => setState(() => _filterStatus = null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Pending'),
                selected: _filterStatus == OrderStatus.pending,
                onSelected: (_) => setState(() => _filterStatus = OrderStatus.pending),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Processing'),
                selected: _filterStatus == OrderStatus.processing,
                onSelected: (_) => setState(() => _filterStatus = OrderStatus.processing),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Done'),
                selected: _filterStatus == OrderStatus.done,
                onSelected: (_) => setState(() => _filterStatus = OrderStatus.done),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Cancelled'),
                selected: _filterStatus == OrderStatus.cancelled,
                onSelected: (_) => setState(() => _filterStatus = OrderStatus.cancelled),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Orders list
        Expanded(
          child: orderProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : filteredOrders.isEmpty
                  ? const Center(child: Text('No orders found'))
                  : RefreshIndicator(
                      onRefresh: () => orderProvider.loadAllOrders(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          return _AdminOrderCard(order: order);
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final Order order;

  const _AdminOrderCard({required this.order});

  Color _getStatusColor() {
    switch (order.status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.blue;
      case OrderStatus.done:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor().withOpacity(0.1),
          child: Text(
            '${order.tableNumber}',
            style: TextStyle(
              color: _getStatusColor(),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                order.userName ?? 'Unknown',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                order.statusDisplay,
                style: TextStyle(
                  color: _getStatusColor(),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${dateFormat.format(order.createdAt.toLocal())} • ${order.paymentMethodDisplay} • ${CurrencyFormatter.formatIdr(order.totalAmount)}',
          style: const TextStyle(fontSize: 12),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Items:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                if (order.items != null)
                  ...order.items!.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text('${item.quantity}x'),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item.menuItemName ?? 'Unknown')),
                            Text(CurrencyFormatter.formatIdr(item.totalPrice)),
                          ],
                        ),
                      )),
                if (order.items?.any((i) => i.notes != null && i.notes!.isNotEmpty) ?? false) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Notes:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  ...order.items!
                      .where((i) => i.notes != null && i.notes!.isNotEmpty)
                      .map((item) => Text(
                            '• ${item.menuItemName}: ${item.notes}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          )),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      CurrencyFormatter.formatIdr(order.totalAmount),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
