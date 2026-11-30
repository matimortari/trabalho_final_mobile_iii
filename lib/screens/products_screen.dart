import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/product_tile.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final items = products.filtered;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Novo produto',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProductFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: products.search,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nome ou código',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FilterChip(
                    label: const Text('Estoque baixo'),
                    selected: products.onlyLow,
                    onSelected: (_) => products.toggleOnlyLow(),
                  ),
                ),
              ),
              Expanded(
                child: products.loading && products.all.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : items.isEmpty
                        ? Center(
                            child: Text(
                              products.all.isEmpty
                                  ? 'Nenhum produto cadastrado.\nToque em + para começar.'
                                  : 'Nenhum produto encontrado.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            itemCount: items.length,
                            itemBuilder: (_, i) => ProductTile(product: items[i]),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
