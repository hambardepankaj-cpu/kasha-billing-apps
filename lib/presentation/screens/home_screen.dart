import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_billing_app/presentation/router/app_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Billing'),
        actions: [
          IconButton(
            tooltip: 'Shop settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _DashboardTile(
                icon: Icons.point_of_sale,
                label: 'New Bill',
                color: Colors.blue,
                onTap: () => context.push(AppRoutes.billing),
              ),
              _DashboardTile(
                icon: Icons.inventory_2,
                label: 'Products',
                color: Colors.teal,
                onTap: () => context.push(AppRoutes.products),
              ),
              _DashboardTile(
                icon: Icons.add_box,
                label: 'Add Product',
                color: Colors.orange,
                onTap: () => context.push(AppRoutes.addProduct),
              ),
              _DashboardTile(
                icon: Icons.receipt_long,
                label: 'Invoice History',
                color: Colors.purple,
                onTap: () => context.push(AppRoutes.invoices),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DashboardTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(label, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
