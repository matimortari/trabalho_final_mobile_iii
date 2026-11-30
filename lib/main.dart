import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/movement_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/product_provider.dart';
import 'repositories/movement_repository.dart';
import 'repositories/product_repository.dart';
import 'services/notification_service.dart';
import 'services/open_food_facts_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(
    MultiProvider(
      providers: [
        Provider(
          create: (_) => OpenFoodFactsService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider(ProductRepository())..load()),
        ChangeNotifierProxyProvider<ProductProvider, MovementProvider>(
          create: (context) => MovementProvider(
            MovementRepository(),
            onStockChanged: context.read<ProductProvider>().load,
          )..load(),
          update: (_, _, movements) => movements!,
        ),
      ],
      child: const App(),
    ),
  );
}
