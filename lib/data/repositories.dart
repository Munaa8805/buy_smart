import 'package:flutter/foundation.dart';

import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';

/// The seams a backend plugs into. The `api_*` files use the REST API;
/// `local_repositories.dart` holds what stays on the device.
abstract interface class ProductRepository {
  /// Gets every product in the store, newest first; throws if it fails.
  Future<List<Product>> fetchProducts();
}

/// Signs people in and out.
abstract interface class AuthRepository {
  /// Runs when the server ends the session.
  set onSessionExpired(VoidCallback callback);

  /// The signed-in user, or null for a guest. Works without a connection.
  Future<AppUser?> currentUser();

  /// Signs in and returns the user; throws if it fails.
  Future<AppUser> signIn({required String email, required String password});

  /// Creates an account, signs in and returns the user. Throws
  /// [EmailNotVerifiedException] when the email has to be confirmed first.
  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  });

  /// Gets the newest details of the signed-in user.
  Future<AppUser> fetchUser();

  /// Saves a new name, username, phone and address, and returns the user. The
  /// email can't be changed, and a missing address leaves the old one.
  Future<AppUser> updateUser(AppUser user);

  /// Emails a link for choosing a new password.
  Future<void> sendPasswordReset(String email);

  /// Sets a new password, using the [code] from the reset email.
  Future<void> resetPassword({required String code, required String password});

  /// Ends the session.
  Future<void> signOut();
}

/// Thrown when an account exists but its email isn't confirmed yet.
class EmailNotVerifiedException implements Exception {
  const EmailNotVerifiedException();
}

/// The cart as the server knows it.
class ServerCart {
  const ServerCart({required this.quantities, required this.subtotalCents});

  /// Product id to quantity.
  final Map<String, int> quantities;

  /// Price of everything today, in cents.
  final int subtotalCents;
}

/// The signed-in shopper's cart, favorites and orders. Everything throws if
/// it fails.
abstract interface class ShopRepository {
  /// Gets the cart.
  Future<ServerCart> fetchCart();

  /// Changes the units of [product] from [before] to [quantity], where zero
  /// means not in the cart. Returns the new cart.
  Future<ServerCart> setCartQuantity(
    Product product,
    int quantity, {
    required int before,
  });

  /// Gets the ids of the favorite products.
  Future<List<String>> fetchFavorites();

  /// Adds or removes a favorite.
  Future<void> setFavorite(Product product, {required bool saved});

  /// Gets all orders, newest first.
  Future<List<Order>> fetchOrders();

  /// Orders everything in the server's cart, which is empty afterwards.
  Future<Order> placeOrder(Address address);

  /// Cancels an order that hasn't been shipped and returns it.
  Future<Order> cancelOrder(String id);
}

/// Loads and saves what the phone keeps for each shopper.
abstract interface class AccountRepository {
  /// Loads the data for [email], or for the guest session when null.
  Future<AccountData> load(String? email);

  /// Saves [data] for [email], or for the guest when null.
  Future<void> save(String? email, AccountData data);
}

/// Takes and returns payment for an order.
abstract interface class PaymentGateway {
  /// Completes when the charge succeeds; throws if it fails.
  Future<void> charge({required int cents, required PaymentCard card});

  /// Completes when the refund for [orderId] has started; throws if it fails.
  Future<void> refund({required String orderId});
}
