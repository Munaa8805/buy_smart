import 'dart:convert';

import 'package:buy_smart/data/api_auth_repository.dart';
import 'package:buy_smart/data/api_client.dart';
import 'package:buy_smart/data/api_shop_repository.dart';
import 'package:buy_smart/data/local_repositories.dart';
import 'package:buy_smart/data/repositories.dart';
import 'package:buy_smart/models/account.dart';
import 'package:buy_smart/state/shop_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_server.dart';
import 'sample_products.dart';

export 'fake_server.dart';

/// The server used by the current test.
late FakeServer server;

/// What the demo shopper's phone remembers: an address and two cards.
final _demoData = AccountData(
  address: const Address(
    recipient: 'Alex Mercer',
    street: '742 Valencia St',
    apartment: 'Apt 4B',
    city: 'San Francisco',
    state: 'CA',
    zip: '94110',
    country: 'US',
    phone: '+1 (415) 555-0194',
  ),
  cards: const [
    PaymentCard(holder: 'Alex Mercer', last4: '4829', expiry: '09/28'),
    PaymentCard(holder: 'Alex Mercer', last4: '1094', expiry: '04/27'),
  ],
);

/// A shop on a new phone and a new server. Call [reload] to simulate a
/// restart.
Future<ShopModel> newShop() {
  server = FakeServer(sampleProducts);
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({
    'account:$demoEmail': jsonEncode(_demoData.toJson()),
    'profile:$demoEmail': jsonEncode({
      'username': 'alex_mercer',
      'phone': '+1 (415) 555-0194',
    }),
  });
  return reload();
}

/// Loads the shop again from the same phone, like restarting the app.
Future<ShopModel> reload([ProductRepository? products]) async {
  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient(server.client);
  final shop = await ShopModel.load(
    products: products ?? FakeProductRepository(),
    auth: ApiAuthRepository(api, prefs),
    shop: ApiShopRepository(api),
    accounts: LocalAccountRepository(prefs),
    payments: const SimulatedPaymentGateway(delay: Duration.zero),
  );
  await shop.loadCatalog();
  await shop.refreshAccount();
  return shop;
}
