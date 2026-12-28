import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/api_client.dart';
import '../data/repositories.dart';
import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';

/// One row in the cart.
class CartLine {
  const CartLine(this.product, this.quantity);

  /// The product in this row.
  final Product product;

  /// Units of the product.
  final int quantity;

  /// Today's price for all units, in cents.
  int get totalCents => product.priceCents * quantity;
}

/// The bill for a cart. All amounts are in cents.
class CartTotals {
  const CartTotals._(this.subtotal, this.delivery, this.tax);

  /// Calculates the bill for [lines].
  factory CartTotals.of(List<CartLine> lines) {
    final subtotal = lines.fold(0, (sum, line) => sum + line.totalCents);
    return CartTotals._(
      subtotal,
      lines.isEmpty ? 0 : deliveryCents,
      (subtotal * taxPercent / 100).round(),
    );
  }

  /// Flat delivery fee: $12.00.
  static const deliveryCents = 1200;

  /// Tax, as a percentage of the subtotal.
  static const taxPercent = 8;

  /// Price of all products.
  final int subtotal;

  /// Delivery fee; zero for an empty cart.
  final int delivery;

  /// Tax on the subtotal.
  final int tax;

  /// Everything added together.
  int get total => subtotal + delivery + tax;
}

/// Whether the products have arrived from the server.
enum CatalogStatus { loading, ready, failed }

/// A message about something that went wrong in the background.
class ShopNotice {
  const ShopNotice(this.message, {this.sessionExpired = false});

  /// The text to show.
  final String message;

  /// Whether the shopper has to sign in again.
  final bool sessionExpired;
}

/// Thrown at checkout when the server's cart isn't what the shopper saw.
class CartChangedException implements Exception {
  const CartChangedException();
}

/// Thrown when the connection broke while ordering, so nobody knows whether
/// the order was placed.
class OrderUnconfirmedException implements Exception {
  const OrderUnconfirmedException();
}

/// Catalog, session, and the current shopper's data.
///
/// Cart and favorite changes show at once and are then sent to the server,
/// one at a time. A change that the server refuses is taken back.
class ShopModel extends ChangeNotifier {
  ShopModel._(
    this._catalog,
    this._auth,
    this._shop,
    this._accounts,
    this._payments,
    this._user,
    this._data,
  ) {
    _auth.onSessionExpired = _sessionExpired;
    _rememberServer();
  }

  /// Loads the user and saved data, then creates the model. Call [loadCatalog]
  /// and [refreshAccount] next to get the newest data.
  static Future<ShopModel> load({
    required ProductRepository products,
    required AuthRepository auth,
    required ShopRepository shop,
    required AccountRepository accounts,
    required PaymentGateway payments,
  }) async {
    final user = await auth.currentUser();
    final data = await accounts.load(user?.email);
    return ShopModel._(products, auth, shop, accounts, payments, user, data);
  }

  /// Gets the products.
  final ProductRepository _catalog;

  /// Signs people in and out.
  final AuthRepository _auth;

  /// The signed-in shopper's cart, favorites and orders on the server.
  final ShopRepository _shop;

  /// Loads and saves what is kept on the phone.
  final AccountRepository _accounts;

  /// Takes payments.
  final PaymentGateway _payments;

  /// Every product in the store, newest first; empty until loaded.
  List<Product> get products => _products;
  List<Product> _products = const [];

  /// Whether [products] is loading, ready or failed to load.
  CatalogStatus get catalogStatus => _catalogStatus;
  CatalogStatus _catalogStatus = CatalogStatus.loading;

  /// The signed-in user, or null for a guest.
  AppUser? _user;

  /// The current shopper's cart, favorites, orders, cards and address.
  AccountData _data;

  /// Problems to tell the shopper about.
  Stream<ShopNotice> get notices => _notices.stream;
  final _notices = StreamController<ShopNotice>.broadcast();

  /// Cleans up when the app closes.
  @override
  void dispose() {
    unawaited(_notices.close());
    super.dispose();
  }

  // --- Catalog ---

  /// Downloads the products. Call it again after a failure.
  Future<void> loadCatalog() async {
    _catalogStatus = CatalogStatus.loading;
    notifyListeners();
    try {
      _products = await _catalog.fetchProducts();
      _catalogStatus = CatalogStatus.ready;
    } catch (error) {
      // Any problem, including an unexpected response, can be tried again.
      debugPrint('Loading products failed: $error');
      _catalogStatus = CatalogStatus.failed;
    }
    notifyListeners();
    await _mergeGuest();
  }

  /// Gets new prices and stock without showing the loading page.
  Future<void> _refreshCatalog() async {
    try {
      _products = await _catalog.fetchProducts();
      notifyListeners();
    } catch (error) {
      // The products already on screen stay usable.
      debugPrint('Refreshing products failed: $error');
    }
  }

  /// Every category that has products, from A to Z.
  List<String> get categories =>
      {for (final product in _products) product.category}.toList()..sort();

  /// Products on sale that can be bought, biggest discount first.
  List<Product> get deals =>
      _products.where((p) => p.deal != null && !p.isSoldOut).toList()
        ..sort((a, b) => b.deal!.percentOff.compareTo(a.deal!.percentOff));

  /// Products that can be bought, best rated first.
  List<Product> get topRated =>
      _products.where((p) => !p.isSoldOut).toList()
        ..sort((a, b) => b.rating.compareTo(a.rating));

  /// Finds a product, or returns null.
  Product? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  // --- Session ---

  /// The signed-in user, or null for a guest.
  AppUser? get user => _user;

  /// Whether someone is signed in.
  bool get isSignedIn => _user != null;

  /// Signs in and loads that account's data.
  Future<void> signIn(String email, String password) async {
    // Changes by the previous shopper must not reach the next one's account.
    await _syncing;
    await _startSession(await _auth.signIn(email: email, password: password));
  }

  /// Creates an account and signs in.
  Future<void> register(String username, String email, String password) async {
    await _syncing;
    await _startSession(
      await _auth.register(
        username: username,
        email: email,
        password: password,
      ),
    );
  }

  /// Switches to [user]'s data. A guest's cart and favorites are added to it
  /// by [_mergeGuest].
  Future<void> _startSession(AppUser user) async {
    if (_user == null) await _accounts.save(null, _data);
    _useData(user, await _accounts.load(user.email));
    _useProfile(user);
    await refreshAccount();
  }

  /// Shows [data], which belongs to [user] or to a guest.
  void _useData(AppUser? user, AccountData data) {
    _user = user;
    _data = data;
    _accountLoaded = false;
    _changedCart.clear();
    _changedFavorites.clear();
    _rememberServer();
    notifyListeners();
  }

  /// Asks for an email with a link to choose a new password.
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordReset(email);

  /// Sets a new password, using the [code] from the email.
  Future<void> resetPassword(String code, String password) =>
      _auth.resetPassword(code: code, password: password);

  /// Signs out and returns to the guest's data.
  Future<void> signOut() async {
    await _auth.signOut();
    _useData(null, await _accounts.load(null));
  }

  /// Signs out because the server ended the session.
  Future<void> _sessionExpired() async {
    await signOut();
    _notices.add(
      const ShopNotice(
        'Your session has expired. Sign in again.',
        sessionExpired: true,
      ),
    );
  }

  // --- Server ---

  /// Whether the server's data has arrived since signing in.
  bool _accountLoaded = false;

  /// The cart and favorites the server had last, to go back to after a
  /// refused change.
  Map<String, int> _serverCart = const {};
  List<String> _serverFavorites = const [];

  /// Ids of products whose quantity still has to be sent.
  final _changedCart = <String>{};

  /// Ids of favorites that still have to be sent.
  final _changedFavorites = <String>{};

  /// Goes up with every change by the shopper.
  int _edits = 0;

  /// The sending that is running, or null. Gives the error, if any.
  Future<Object?>? _syncing;

  /// Tells the shopper about [error]. [_sessionExpired] has its own message.
  void _report(Object error, String fallback) {
    if (error is SessionEndedException) return;
    _notices.add(ShopNotice(errorMessage(error, fallback)));
  }

  /// Notes that the current data is what the server has.
  void _rememberServer() {
    _serverCart = Map.of(_data.cart);
    _serverFavorites = List.of(_data.favorites);
  }

  /// Takes over the account details from the server. The recipient, label and
  /// delivery phone aren't stored there, so they are kept while the address
  /// stays the same.
  void _useProfile(AppUser user) {
    final oldPhone = _user?.phone;
    _user = user;
    final address = user.address;
    // Not on the server yet: keep what the phone has.
    if (address == null) return;
    final saved = _data.address;
    final same = saved != null && saved.isSamePlace(address);
    final keepPhone = same && saved.phone.isNotEmpty && saved.phone != oldPhone;
    _data.address = Address(
      recipient: same ? saved.recipient : user.name,
      label: same ? saved.label : 'Home',
      street: address.street,
      apartment: address.apartment,
      city: address.city,
      state: address.state,
      zip: address.zip,
      country: address.country,
      phone: keepPhone ? saved.phone : user.phone,
    );
  }

  /// Gets the account details, cart, favorites and orders from the server.
  Future<void> refreshAccount() async {
    final data = _data;
    if (!isSignedIn) return;
    try {
      while (true) {
        // Unsent changes would be lost.
        await _syncing;
        final edits = _edits;
        final (user, cart, favorites, orders) = await _fetchAccount();
        if (!identical(data, _data)) return;
        data.orders
          ..clear()
          ..addAll(orders);
        // Something changed meanwhile, so the answer is already old.
        if (edits != _edits) continue;
        _useProfile(user);
        _useServerCart(cart);
        data.favorites
          ..clear()
          ..addAll(favorites);
        _serverFavorites = favorites;
        break;
      }
      _accountLoaded = true;
      _save();
      await _mergeGuest();
    } catch (error) {
      debugPrint('Loading the account failed: $error');
      if (!identical(data, _data)) return;
      _report(error, 'Couldn’t update your account.');
    }
  }

  /// Downloads all four at the same time.
  Future<(AppUser, ServerCart, List<String>, List<Order>)>
  _fetchAccount() async {
    final results = await Future.wait<Object>([
      _auth.fetchUser(),
      _shop.fetchCart(),
      _shop.fetchFavorites(),
      _shop.fetchOrders(),
    ]);
    return (
      results[0] as AppUser,
      results[1] as ServerCart,
      results[2] as List<String>,
      results[3] as List<Order>,
    );
  }

  /// Replaces the cart with the server's.
  void _useServerCart(ServerCart cart) {
    _serverCart = cart.quantities;
    _data.cart
      ..clear()
      ..addAll(cart.quantities);
  }

  /// Whether the guest's things are being moved right now.
  bool _merging = false;

  /// Moves the guest's cart and favorites to the account, once both the
  /// account and the products have loaded.
  Future<void> _mergeGuest() async {
    final ready = _catalogStatus == CatalogStatus.ready;
    if (!isSignedIn || !_accountLoaded || !ready || _merging) return;
    _merging = true;
    try {
      final data = _data;
      final guest = await _accounts.load(null);
      if (!identical(data, _data)) return;
      if (guest.cart.isEmpty && guest.favorites.isEmpty) return;
      guest.cart.forEach(_addQuantity);
      for (final id in guest.favorites) {
        if (data.favorites.contains(id) || productById(id) == null) continue;
        data.favorites.add(id);
        _changedFavorites.add(id);
      }
      await _accounts.save(null, AccountData());
      _commit();
    } finally {
      _merging = false;
    }
  }

  /// Sends all unsent changes. Gives the error when one was refused.
  Future<Object?> _sync() => _syncing ??= _sendChanges();

  /// Sends changes until none are left. Quick taps on the same product are
  /// sent as one change.
  Future<Object?> _sendChanges() async {
    // Makes sure that [_syncing] is set before this can finish.
    await Future<void>.value();
    final data = _data;
    try {
      while (identical(data, _data)) {
        if (_changedCart.firstOrNull case final id?) {
          _changedCart.remove(id);
          final product = productById(id);
          if (product == null) continue;
          final cart = await _shop.setCartQuantity(
            product,
            data.cart[id] ?? 0,
            before: _serverCart[id] ?? 0,
          );
          if (!identical(data, _data)) break;
          _serverCart = cart.quantities;
          // The server's answer counts, unless more changes are waiting.
          if (_changedCart.isEmpty) _useServerCart(cart);
        } else if (_changedFavorites.firstOrNull case final id?) {
          _changedFavorites.remove(id);
          final product = productById(id);
          if (product == null) continue;
          final saved = data.favorites.contains(id);
          await _shop.setFavorite(product, saved: saved);
          if (!identical(data, _data)) break;
          _serverFavorites = List.of(data.favorites);
        } else {
          _save();
          break;
        }
      }
      return null;
    } catch (error) {
      debugPrint('Sending changes failed: $error');
      if (!identical(data, _data)) return error;
      _changedCart.clear();
      _changedFavorites.clear();
      data.cart
        ..clear()
        ..addAll(_serverCart);
      data.favorites
        ..clear()
        ..addAll(_serverFavorites);
      _save();
      _report(error, 'Couldn’t save your change.');
      // Usually the stock has changed.
      if (error is ApiException) unawaited(_refreshCatalog());
      return error;
    } finally {
      _syncing = null;
    }
  }

  // --- Cart ---

  /// The cart rows, in the order items were added. Stock can shrink after an
  /// item was added, so quantities are kept within today's limit.
  List<CartLine> get cartLines => [
    for (final MapEntry(:key, :value) in _data.cart.entries)
      if (productById(key) case final product? when !product.isSoldOut)
        CartLine(product, min(value, product.maxQuantity)),
  ];

  /// Total units in the cart, shown on the cart badge.
  int get cartCount => cartLines.fold(0, (sum, line) => sum + line.quantity);

  /// Adds units and returns how many fit under the per-product limit.
  int addToCart(Product product, [int quantity = 1]) {
    final added = _addQuantity(product.id, quantity);
    _commit();
    return added;
  }

  /// Adds units up to the limit without saving. Returns how many fit.
  int _addQuantity(String id, int quantity) {
    final product = productById(id);
    if (product == null) return 0;
    // Units already in the cart.
    final current = min(_data.cart[id] ?? 0, product.maxQuantity);
    // Units after adding, never above the product's limit.
    final next = min(current + quantity, product.maxQuantity);
    if (next > 0) _data.cart[id] = next;
    if (next > current) _changedCart.add(id);
    return next - current;
  }

  /// Sets an exact quantity; zero removes the line.
  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      _data.cart.remove(product.id);
    } else {
      _data.cart[product.id] = min(quantity, product.maxQuantity);
    }
    _changedCart.add(product.id);
    _commit();
  }

  // --- Favorites ---

  /// The favorite products.
  List<Product> get favorites => [
    for (final id in _data.favorites) ?productById(id),
  ];

  /// Whether [product] is a favorite.
  bool isFavorite(Product product) => _data.favorites.contains(product.id);

  /// Returns whether the product is a favorite afterwards.
  bool toggleFavorite(Product product) {
    final removed = _data.favorites.remove(product.id);
    if (!removed) _data.favorites.add(product.id);
    _changedFavorites.add(product.id);
    _commit();
    return !removed;
  }

  // --- Profile ---

  /// Saves new account details, and the [address] when there is one.
  Future<void> updateProfile(AppUser user, {Address? address}) async {
    if (!isSignedIn) throw StateError('No one is signed in');
    final data = _data;
    final updated = await _auth.updateUser(user.copyWith(address: address));
    if (!identical(data, _data)) return;
    // A refresh that is running has the old details.
    _edits++;
    if (address != null) data.address = address;
    _useProfile(updated);
    _save();
  }

  /// The shipping address, or null.
  Address? get address => _data.address;

  /// Replaces the shipping address. Its phone number is also used for the
  /// account when that has none.
  Future<void> saveAddress(Address address) async {
    final user = _user;
    if (user == null) throw StateError('No one is signed in');
    await updateProfile(
      user.phone.isEmpty ? user.copyWith(phone: address.phone) : user,
      address: address,
    );
  }

  /// Whether order and restock alerts are on.
  bool get alertsEnabled => _data.alertsEnabled;

  /// Turns the alerts setting on or off.
  void setAlertsEnabled(bool enabled) {
    _data.alertsEnabled = enabled;
    _save();
  }

  /// The saved cards, default first. The list is read-only.
  List<PaymentCard> get cards => List.unmodifiable(_data.cards);

  /// The default card, or null when none is saved.
  PaymentCard? get defaultCard => _data.cards.firstOrNull;

  /// Saves [card], replacing [replacing] or any card with the same last four.
  void saveCard(
    PaymentCard card, {
    required bool makeDefault,
    PaymentCard? replacing,
  }) {
    final cards = _data.cards;
    // Where the old card was, so an update keeps its place.
    final index = cards.indexWhere(
      (c) => c.last4 == (replacing?.last4 ?? card.last4),
    );
    cards.removeWhere(
      (c) => c.last4 == card.last4 || c.last4 == replacing?.last4,
    );
    // Default goes first, new goes last, and updates stay in place.
    final position = makeDefault
        ? 0
        : index < 0
        ? cards.length
        : min(index, cards.length);
    cards.insert(position, card);
    _save();
  }

  // --- Orders ---

  /// All orders, newest first. The list is read-only.
  List<Order> get orders => List.unmodifiable(_data.orders);

  /// Finds an order, or returns null.
  Order? orderById(String id) {
    for (final order in _data.orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  /// How many orders have this [status].
  int countOrders(OrderStatus status) =>
      _data.orders.where((order) => order.status == status).length;

  /// The label of the card that paid for [order], or null when it was paid on
  /// another phone.
  String? paidWith(Order order) => _data.paidWith[order.id];

  /// Orders the cart as the shopper sees it now, and charges [card].
  Future<Order> placeOrder(PaymentCard card) async {
    final data = _data;
    final email = _user?.email;
    final address = data.address;
    final lines = cartLines;
    if (email == null ||
        address == null ||
        !address.isComplete ||
        lines.isEmpty) {
      throw StateError('Checkout needs a signed-in user, an address and items');
    }
    // Fixed before ordering, so the charge matches the screen.
    final totals = CartTotals.of(lines);
    await _prepareServerCart(lines, totals.subtotal);

    final Order order;
    try {
      order = await _shop.placeOrder(address);
    } on ApiException catch (error) {
      if (error.status < 500) {
        // Usually the stock has changed. Nothing was ordered.
        unawaited(_refreshCatalog());
        rethrow;
      }
      throw const OrderUnconfirmedException();
    } on Exception {
      throw const OrderUnconfirmedException();
    }
    try {
      await _payments.charge(cents: totals.total, card: card);
    } on Exception {
      // Not paid, so the products go back to the store and into the cart.
      await _shop.cancelOrder(order.id);
      if (identical(data, _data)) {
        _serverCart = const {};
        _changedCart.addAll(data.cart.keys);
        _commit();
      }
      rethrow;
    }

    data.orders.insert(0, order);
    data.paidWith[order.id] = card.label;
    data.cart.clear();
    // Saved for the account that paid, even if the session has changed.
    await _accounts.save(email, data);
    if (identical(data, _data)) {
      _serverCart = const {};
      notifyListeners();
    }
    unawaited(_refreshCatalog());
    return order;
  }

  /// Makes sure the server will order exactly [lines] for [subtotal] cents.
  Future<void> _prepareServerCart(List<CartLine> lines, int subtotal) async {
    final data = _data;
    final shown = {for (final line in lines) line.product.id: line.quantity};
    // Things the shopper can't see, such as sold-out products.
    for (final id in data.cart.keys.toList()) {
      if (data.cart[id] == shown[id] || productById(id) == null) continue;
      if (shown[id] case final quantity?) {
        data.cart[id] = quantity;
      } else {
        data.cart.remove(id);
      }
      _changedCart.add(id);
    }
    if (await _sync() != null) throw const CartChangedException();

    final cart = await _shop.fetchCart();
    if (!identical(data, _data)) throw const CartChangedException();
    if (mapEquals(cart.quantities, shown) && cart.subtotalCents == subtotal) {
      return;
    }
    // Changed on another device, or a price has changed.
    _useServerCart(cart);
    _save();
    await _refreshCatalog();
    throw const CartChangedException();
  }

  /// Cancels an order that hasn't been shipped, and refunds it.
  Future<void> cancelOrder(Order order) async {
    final data = _data;
    final email = _user?.email;
    if (!order.canCancel) {
      throw StateError('This order can’t be cancelled any more');
    }
    final Order cancelled;
    try {
      cancelled = await _shop.cancelOrder(order.id);
    } on ApiException {
      // Probably shipped or cancelled already, so get the real status.
      unawaited(refreshAccount());
      rethrow;
    }
    await _payments.refund(orderId: order.id);
    final index = data.orders.indexWhere((other) => other.id == order.id);
    if (index >= 0) data.orders[index] = cancelled;
    await _accounts.save(email, data);
    notifyListeners();
    // The products are back in stock.
    unawaited(_refreshCatalog());
  }

  /// Adds a past order's items back to the cart and returns how many fit.
  int buyAgain(Order order) {
    // Units that fit under the limits.
    var added = 0;
    for (final line in order.lines) {
      added += _addQuantity(line.productId, line.quantity);
    }
    _commit();
    return added;
  }

  /// Redraws the screens and saves the data on the phone.
  void _save() {
    notifyListeners();
    unawaited(_accounts.save(_user?.email, _data));
  }

  /// Saves a change by the shopper and sends it to the server.
  void _commit() {
    _edits++;
    _save();
    if (isSignedIn) {
      unawaited(_sync());
    } else {
      _changedCart.clear();
      _changedFavorites.clear();
    }
  }
}
