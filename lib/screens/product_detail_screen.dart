import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';
import '../providers/movement_provider.dart';
import '../providers/product_provider.dart';
import '../utils/formatters.dart';
import '../utils/movement_ui.dart';
import '../widgets/movement_dialog.dart';
import '../widgets/movement_tile.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<List<StockMovement>> _history;

  @override
  void initState() {
    super.initState();
    _history = context.read<MovementProvider>().forProduct(widget.productId);
  }

  void _refresh() => setState(() {
        _history = context.read<MovementProvider>().forProduct(widget.productId);
      });

  Future<void> _move(Product product, MovementType type) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => MovementDialog(product: product, type: type),
    );
    if (done == true && mounted) _refresh();
  }

  Future<void> _delete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir produto?'),
        content: Text('"${product.name}" e todo o seu histórico serão apagados.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final navigator = Navigator.of(context);
    await context.read<ProductProvider>().remove(product.id!);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ProductProvider>().byId(widget.productId);
    if (product == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final color = product.isLow ? theme.colorScheme.error : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Excluir',
            onPressed: () => _delete(product),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: theme.textTheme.headlineSmall),
                      Text([product.category, if (product.barcode != null) product.barcode!].join(' · ')),
                      const SizedBox(height: 12),
                      Text(
                        '${formatQuantity(product.quantity)} ${product.unit}',
                        style: theme.textTheme.displaySmall?.copyWith(color: color),
                      ),
                      if (product.isLow) Text('Estoque baixo', style: TextStyle(color: color)),
                      const SizedBox(height: 8),
                      Text('Mínimo: ${formatQuantity(product.minQuantity)} ${product.unit}'),
                      Text('Custo unitário: ${formatMoney(product.costCents)}'),
                      if (product.expiresAt != null) Text('Validade: ${formatDate(product.expiresAt!)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in MovementType.values)
                    FilledButton.tonalIcon(
                      onPressed: () => _move(product, type),
                      icon: Icon(type.icon),
                      label: Text(type.label),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Histórico', style: theme.textTheme.titleMedium),
              FutureBuilder<List<StockMovement>>(
                future: _history,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const Padding(padding: EdgeInsets.all(16), child: Text('Sem movimentações.'));
                  }
                  return Column(children: [for (final m in items) MovementTile(movement: m)]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
