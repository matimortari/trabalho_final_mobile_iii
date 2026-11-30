import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/movement_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/product_provider.dart';
import 'dashboard_screen.dart';
import 'movements_screen.dart';
import 'products_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _titles = ['Início', 'Produtos', 'Movimentações'];
  static const _pages = [DashboardScreen(), ProductsScreen(), MovementsScreen()];

  Future<void> _retry(BuildContext context) async {
    final products = context.read<ProductProvider>();
    final movements = context.read<MovementProvider>();
    await products.load();
    if (products.error == null) await movements.load();
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final error = context.watch<ProductProvider>().error;
    final loading = context.watch<ProductProvider>().loading;

    if (error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.storage_outlined, size: 48, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 16),
                Text(error, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Os dados do estoque ficam neste aparelho. Sem o banco, o app não consegue continuar.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: loading ? null : () => _retry(context),
                  icon: loading
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(loading ? 'Tentando...' : 'Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_titles[nav.index])),
      body: IndexedStack(index: nav.index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: nav.index,
        onDestinationSelected: nav.select,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Produtos'),
          NavigationDestination(icon: Icon(Icons.swap_vert_outlined), selectedIcon: Icon(Icons.swap_vert), label: 'Movimentações'),
        ],
      ),
    );
  }
}
