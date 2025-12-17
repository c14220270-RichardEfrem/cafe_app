import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../services/services.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final AuthService _authService = AuthService();
  List<UserProfile> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      _users = await _authService.getAllUsers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading users: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _changeUserRole(UserProfile user, String newRole) async {
    try {
      await _authService.updateUserRole(user.id, newRole);
      await _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${user.name} role changed to $newRole'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating role: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadUsers,
            child: _users.isEmpty
                ? const Center(child: Text('No users found'))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      return _UserCard(
                        user: user,
                        onRoleChange: (role) => _changeUserRole(user, role),
                      );
                    },
                  ),
          );
  }
}

class _UserCard extends StatelessWidget {
  final UserProfile user;
  final Function(String) onRoleChange;

  const _UserCard({
    required this.user,
    required this.onRoleChange,
  });

  Color _getRoleColor() {
    switch (user.role) {
      case 'admin':
        return Colors.red;
      case 'cashier':
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  IconData _getRoleIcon() {
    switch (user.role) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'cashier':
        return Icons.point_of_sale;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor().withOpacity(0.1),
          child: Icon(_getRoleIcon(), color: _getRoleColor()),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Text(
              'Joined: ${dateFormat.format(user.createdAt.toLocal())}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          initialValue: user.role,
          onSelected: onRoleChange,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'user',
              child: Row(
                children: [
                  Icon(Icons.person, color: Colors.green),
                  SizedBox(width: 8),
                  Text('User'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'cashier',
              child: Row(
                children: [
                  Icon(Icons.point_of_sale, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Cashier'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'admin',
              child: Row(
                children: [
                  Icon(Icons.admin_panel_settings, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Admin'),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getRoleColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.role.toUpperCase(),
                  style: TextStyle(
                    color: _getRoleColor(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: _getRoleColor(),
                ),
              ],
            ),
          ),
        ),
        isThreeLine: true,
      ),
    );
  }
}
