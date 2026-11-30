import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../utils/formatters.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expires = product.expiresAt;
    return Card(
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id!)),
        ),
        title: Text(product.name),
        subtitle: Text([product.category, if (expires != null) 'vence ${formatDate(expires)}'].join(' · ')),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (product.isLow) Icon(Icons.warning_amber, color: scheme.error, size: 20),
            const SizedBox(width: 6),
            Text(
              '${formatQuantity(product.quantity)} ${product.unit}',
              style: TextStyle(fontWeight: FontWeight.bold, color: product.isLow ? scheme.error : null),
            ),
          ],
        ),
      ),
    );
  }
}
