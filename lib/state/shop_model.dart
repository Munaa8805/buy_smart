import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/repositories.dart';
import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';

class CartLine {
  const CartLine(this.product, this.quantity);

  final Product product;
  final int quantity;

  int get totalCents => product.priceCents * quantity;
}

class CartTotals {
  const CartTotals._(this.subtotal, this.delivery, this.tax);

  factory CartTotals.of(List<CartLine> lines) {
    final subtotal = lines.fold(0, (sum, line) => sum + line.totalCents);
    return CartTotals._(
      subtotal,
      lines.isEmpty ? 0 : deliveryCents,
      (subtotal * taxPercent / 100).round(),
    );
  }

  static const deliveryCents = 1200;
  static const taxPercent = 8;

  final int subtotal;
  final int delivery;
  final int tax;

  int get total => subtotal + delivery + tax;
}

/// Catalog, session, and the current shopper's saved data.
class ShopModel extends ChangeNotifier {
  ShopModel._(
    this._auth,
    this._accounts,
    this._payments,
    this.products,
    this._user,
    this._data,
  );

  static Future<ShopModel> load({
    required ProductRepository products,
    required AuthRepository auth,
    required AccountRepository accounts,
    required PaymentGateway payments,
  }) async {
    final catalog = await products.fetchProducts();
    final user = await auth.currentUser();
    final data = await accounts.load(user?.email);
    return ShopModel._(auth, accounts, payments, catalog, user, data);
  }

  final AuthRepository _auth;
  final AccountRepository _accounts;
  final PaymentGateway _payments;
  final List<Product> products;

  AppUser? _user;
  AccountData _data;

  // --- Catalog ---

  Product? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  // --- Session ---

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;

  Future<void> signIn(String email, String password) async =>
      _startSession(await _auth.signIn(email: email, password: password));

  Future<void> register(String username, String email, String password) async =>
      _startSession(
        await _auth.register(
          username: username,
          email: email,
          password: password,
        ),
      );

  /// Switches to [user]'s data, carrying over anything a guest had collected.
  Future<void> _startSession(AppUser user) async {
    final previous = _data;
    final wasGuest = _user == null;
    final data = await _accounts.load(user.email);
    _user = user;
    _data = data;
    if (wasGuest) {
      previous.cart.forEach(_addQuantity);
      for (final id in previous.favorites) {
        if (!data.favorites.contains(id)) data.favorites.add(id);
      }
      await _accounts.save(null, AccountData());
    }
    _commit();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    final guest = await _accounts.load(null);
    _user = null;
    _data = guest;
    notifyListeners();
  }

  // --- Cart ---

  List<CartLine> get cartLines => [
    for (final MapEntry(:key, :value) in _data.cart.entries)
      if (productById(key) case final product?) CartLine(product, value),
  ];

  int get cartCount => cartLines.fold(0, (sum, line) => sum + line.quantity);

  /// Adds units and returns how many fit under the per-product limit.
  int addToCart(Product product, [int quantity = 1]) {
    final added = _addQuantity(product.id, quantity);
    _commit();
    return added;
  }

  int _addQuantity(String id, int quantity) {
    final product = productById(id);
    if (product == null) return 0;
    final current = _data.cart[id] ?? 0;
    final next = min(current + quantity, product.maxQuantity);
    if (next > 0) _data.cart[id] = next;
    return next - current;
  }

  /// Sets an exact quantity; zero removes the line.
  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      _data.cart.remove(product.id);
    } else {
      _data.cart[product.id] = min(quantity, product.maxQuantity);
    }
    _commit();
  }

  // --- Favorites ---

  List<Product> get favorites => [
    for (final id in _data.favorites) ?productById(id),
  ];

  bool isFavorite(Product product) => _data.favorites.contains(product.id);

  /// Returns whether the product is a favorite afterwards.
  bool toggleFavorite(Product product) {
    final removed = _data.favorites.remove(product.id);
    if (!removed) _data.favorites.add(product.id);
    _commit();
    return !removed;
  }

  // --- Profile ---

  Address? get address => _data.address;

  void saveAddress(Address address) {
    _data.address = address;
    _commit();
  }

  bool get alertsEnabled => _data.alertsEnabled;

  void setAlertsEnabled(bool enabled) {
    _data.alertsEnabled = enabled;
    _commit();
  }

  List<PaymentCard> get cards => List.unmodifiable(_data.cards);
  PaymentCard? get defaultCard => _data.cards.firstOrNull;

  /// Saves [card], replacing [replacing] or any card with the same last four.
  void saveCard(
    PaymentCard card, {
    required bool makeDefault,
    PaymentCard? replacing,
  }) {
    final cards = _data.cards;
    final index = cards.indexWhere(
      (c) => c.last4 == (replacing?.last4 ?? card.last4),
    );
    cards.removeWhere(
      (c) => c.last4 == card.last4 || c.last4 == replacing?.last4,
    );
    final position = makeDefault
        ? 0
        : index < 0
        ? cards.length
        : min(index, cards.length);
    cards.insert(position, card);
    _commit();
  }

  // --- Orders ---

  List<Order> get orders => List.unmodifiable(_data.orders);

  Order? orderById(String id) {
    for (final order in _data.orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  int countOrders(OrderStatus status) =>
      _data.orders.where((order) => order.status == status).length;

  /// Charges [card] for the cart as it stands now and records the order.
  Future<Order> placeOrder(PaymentCard card) async {
    final data = _data;
    final email = _user?.email;
    final address = data.address;
    final lines = cartLines;
    if (email == null || address == null || lines.isEmpty) {
      throw StateError('Checkout needs a signed-in user, an address and items');
    }
    final total = CartTotals.of(lines).total;
    await _payments.charge(cents: total, card: card);

    final now = DateTime.now();
    final order = Order(
      id: _nextOrderId(data),
      status: OrderStatus.inTransit,
      placedAt: now,
      deliveryDate: DateTime(now.year, now.month, now.day + 2),
      lines: [
        for (final line in lines)
          OrderLine(
            productId: line.product.id,
            name: line.product.name,
            variant: line.product.variant,
            quantity: line.quantity,
            unitCents: line.product.priceCents,
          ),
      ],
      totalCents: total,
      paidWith: card.label,
      address: address,
      trackingNumber: 'BSX-${_fourDigits()}-${_fourDigits()}',
      events: [
        ShipmentEvent(
          title: 'Order Confirmed & Packed',
          detail: 'Payment verified · ${card.label}',
          at: now,
        ),
      ],
    );
    data.orders.insert(0, order);
    for (final line in lines) {
      data.cart.remove(line.product.id);
    }
    // Saved against the account that paid, even if the session has changed.
    await _accounts.save(email, data);
    notifyListeners();
    return order;
  }

  static final _random = Random();
  static int _fourDigits() => 1000 + _random.nextInt(9000);

  static String _nextOrderId(AccountData data) {
    var highest = 84920;
    for (final order in data.orders) {
      highest = max(highest, int.tryParse(order.id.split('-').last) ?? 0);
    }
    return 'BS-${highest + 1}';
  }

  /// Adds a past order's items back to the cart and returns how many fit.
  int buyAgain(Order order) {
    var added = 0;
    for (final line in order.lines) {
      added += _addQuantity(line.productId, line.quantity);
    }
    _commit();
    return added;
  }

  void _commit() {
    notifyListeners();
    unawaited(_accounts.save(_user?.email, _data));
  }
}
