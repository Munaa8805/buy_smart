import 'package:buy_smart/data/local_repositories.dart';
import 'package:buy_smart/state/shop_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A shop on empty in-memory storage. Call [reload] to simulate a restart.
Future<ShopModel> newShop() {
  SharedPreferences.setMockInitialValues({});
  return reload();
}

Future<ShopModel> reload() async {
  final prefs = await SharedPreferences.getInstance();
  return ShopModel.load(
    products: const LocalProductRepository(),
    auth: LocalAuthRepository(prefs),
    accounts: LocalAccountRepository(prefs),
    payments: const SimulatedPaymentGateway(delay: Duration.zero),
  );
}
