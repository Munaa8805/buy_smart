import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/local_repositories.dart';
import 'state/shop_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final shop = await ShopModel.load(
    products: const LocalProductRepository(),
    auth: LocalAuthRepository(prefs),
    accounts: LocalAccountRepository(prefs),
    payments: const SimulatedPaymentGateway(),
  );
  runApp(
    BuySmartApp(shop: shop, initialLocation: shop.isSignedIn ? '/home' : '/'),
  );
}
