import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/product_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final low = products.lowStock;
    final expiring = products.expiringSoon;
    return RefreshIndicator(
      onRefresh: products.load,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _Stat(label: 'Produtos', value: products.all.length, icon: Icons.inventory_2_outlined),
                  _Stat(label: 'Estoque baixo', value: low.length, icon: Icons.warning_amber, alert: low.isNotEmpty),
                  _Stat(label: 'A vencer', value: expiring.length, icon: Icons.event_busy_outlined, alert: expiring.isNotEmpty),
                ],
              ),
              const SizedBox(height: 16),
              _Section(title: 'Estoque baixo', items: low, emptyText: 'Nenhum produto com estoque baixo.'),
              const SizedBox(height: 16),
              _Section(
                title: 'Vencidos ou vencendo em 3 dias',
                items: expiring,
                emptyText: 'Nenhum produto perto do vencimento.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon, this.alert = false});

  final String label;
  final int value;
  final IconData icon;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = alert ? theme.colorScheme.error : null;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color),
              Text('$value', style: theme.textTheme.headlineMedium?.copyWith(color: color)),
              Text(label, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items, required this.emptyText});

  final String title;
  final List<Product> items;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (items.isEmpty) Text(emptyText) else for (final p in items) ProductTile(product: p),
      ],
    );
  }
}
