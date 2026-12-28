import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/api_auth_repository.dart';
import 'data/api_client.dart';
import 'data/api_product_repository.dart';
import 'data/api_shop_repository.dart';
import 'data/local_repositories.dart';
import 'state/shop_model.dart';

/// Starts the app: opens storage, loads the shop state, then shows the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient(http.Client());
  final shop = await ShopModel.load(
    products: ApiProductRepository(api),
    auth: ApiAuthRepository(api, prefs),
    shop: ApiShopRepository(api),
    accounts: LocalAccountRepository(prefs),
    payments: const SimulatedPaymentGateway(),
  );
  // Not awaited, so a slow connection doesn't keep the screen empty.
  unawaited(shop.loadCatalog());
  unawaited(shop.refreshAccount());
  runApp(
    BuySmartApp(shop: shop, initialLocation: shop.isSignedIn ? '/home' : '/'),
  );
}
