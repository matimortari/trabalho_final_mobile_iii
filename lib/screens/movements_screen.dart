import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/movement_provider.dart';
import '../widgets/movement_tile.dart';

class MovementsScreen extends StatelessWidget {
  const MovementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final movements = context.watch<MovementProvider>();
    final history = movements.history;
    return RefreshIndicator(
      onRefresh: movements.load,
      child: history.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(child: Text('Nenhuma movimentação registrada.')),
              ],
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: history.length,
                  itemBuilder: (_, i) => MovementTile(movement: history[i], showProduct: true),
                ),
              ),
            ),
    );
  }
}
