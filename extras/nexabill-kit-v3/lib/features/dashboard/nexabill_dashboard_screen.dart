import 'package:flutter/material.dart';

class NexaBillDashboardScreen extends StatelessWidget {
  final VoidCallback onAddSale;
  final VoidCallback onAddPurchase;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  const NexaBillDashboardScreen({
    super.key,
    required this.onAddSale,
    required this.onAddPurchase,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NexaBill — Home'),
        actions: [
          IconButton(tooltip: 'Refresh', icon: const Icon(Icons.refresh), onPressed: onRefresh),
          IconButton(tooltip: 'Settings', icon: const Icon(Icons.settings), onPressed: onOpenSettings),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(onPressed: onAddSale, icon: const Icon(Icons.add), label: const Text('+ Add Sale')),
              FilledButton.tonalIcon(onPressed: onAddPurchase, icon: const Icon(Icons.shopping_cart), label: const Text('+ Add Purchase')),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.8,
            children: const [
              _StatCard(title: 'Total Receivable', value: 'AED 439', subtitle: 'From 5 Parties'),
              _StatCard(title: 'Total Payable', value: 'AED 8,642', subtitle: 'From 11 Parties'),
              _StatCard(title: 'Cash In Hand', value: 'AED 1,576', subtitle: 'As of Now'),
              _StatCard(title: 'Stock Value', value: 'AED 10,110', subtitle: 'Low Stock Alerts Active'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  const _StatCard({required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
