import 'dart:convert';

import 'package:buy_smart/models/product.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The demo shopper's email.
const demoEmail = 'alex@buysmart.app';

/// The demo shopper's password.
const demoPassword = 'password1';

/// One account on the [FakeServer].
class FakeAccount {
  FakeAccount(this.name, this.email, this.password);

  /// Details used to sign in.
  String name;
  final String email;
  String password;

  /// Account details in the API's form; null when never saved.
  String? phone;
  Map<String, dynamic>? address;

  /// SKU to quantity.
  final cart = <String, int>{};

  /// SKUs, newest first.
  final favorites = <String>[];

  /// Orders in the API's form, newest first.
  final orders = <Map<String, dynamic>>[];
}

/// An in-memory copy of the REST API, answering like the real one.
class FakeServer {
  FakeServer(List<Product> products) {
    for (final product in products) {
      stock[product.id] = product.stock;
      price[product.id] = product.priceCents;
    }
    final demo = FakeAccount('Alex Mercer', demoEmail, demoPassword);
    demo.cart.addAll({'AUD-PULSE-ANC': 1, 'AUD-PULSE-MINI': 1});
    demo.favorites.addAll([
      'AUD-PULSE-ANC',
      'WEA-PULSE-WATCH',
      'ACC-MECH-KEYS',
    ]);
    demo.orders.addAll([
      _order('BS-84920', 'pending', 25, {
        'AUD-PULSE-ANC': 1,
        'AUD-PULSE-MINI': 1,
      }),
      _order('BS-84105', 'delivered', 11, {'WEA-PULSE-WATCH': 1}),
      _order('BS-83742', 'shipped', 10, {
        'ACC-MECH-KEYS': 1,
        'ACC-ERGO-MOUSE': 1,
      }),
      _order('BS-82914', 'delivered', 9, {
        'ACC-STEEL-BTL': 2,
        'ACC-TRIO-STAND': 1,
      }),
    ]);
    accounts[demoEmail] = demo;
  }

  /// Every account by email.
  final accounts = <String, FakeAccount>{};

  /// Units left and price in cents, by SKU.
  final stock = <String, int>{};
  final price = <String, int>{};

  /// Every request so far, such as `GET /cart`.
  final requests = <String>[];

  /// Makes every request fail, like a missing connection.
  bool offline = false;

  /// Makes new accounts confirm their email first.
  bool verifyEmail = false;

  /// Runs before each request; may change the server or throw.
  void Function(String request)? before;

  /// Token to email. Clear [access] to let the access tokens expire.
  final access = <String, String>{};
  final refresh = <String, String>{};
  int _next = 0;

  /// The connection to give to the app.
  late final http.Client client = MockClient(_answer);

  /// An order in the API's form.
  Map<String, dynamic> _order(
    String id,
    String status,
    int day,
    Map<String, int> items, [
    Map<String, dynamic>? address,
  ]) => {
    '_id': id,
    'status': status,
    'items': [
      for (final MapEntry(:key, :value) in items.entries)
        {
          'sku': key,
          'name': key,
          'image': '',
          'price': price[key]! / 100,
          'quantity': value,
        },
    ],
    'total': _total(items) / 100,
    'shippingAddress':
        address ??
        {
          'fullName': 'Alex Mercer',
          'phone': '+1 415 555 0194',
          'line1': '742 Valencia St',
          'line2': 'Apt 4B',
          'city': 'San Francisco, CA',
          'postalCode': '94110',
          'country': 'US',
        },
    'createdAt': DateTime(2026, 12, day, 9).toUtc().toIso8601String(),
    'updatedAt': DateTime(2026, 12, day, 10).toUtc().toIso8601String(),
  };

  /// Price of [items] in cents.
  int _total(Map<String, int> items) =>
      items.entries.fold(0, (sum, item) => sum + price[item.key]! * item.value);

  /// A successful answer.
  http.Response _ok(Object? data, [int status = 200]) =>
      _json({'success': true, 'message': 'OK', 'data': data}, status);

  /// A refusal.
  http.Response _no(int status, String message) => _json({
    'success': false,
    'message': message,
    'errors': <Object>[],
  }, status);

  /// JSON as a response.
  http.Response _json(Object body, int status) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);

  /// New tokens for [account].
  http.Response _session(FakeAccount account, [int status = 200]) {
    _next++;
    access['a$_next'] = account.email;
    refresh['r$_next'] = account.email;
    return _ok({
      'user': _user(account),
      'accessToken': 'a$_next',
      'refreshToken': 'r$_next',
    }, status);
  }

  /// The API's description of an account.
  Map<String, dynamic> _user(FakeAccount account) => {
    'name': account.name,
    'email': account.email,
    'phone': account.phone,
    'address': account.address,
  };

  /// The API's description of a cart.
  http.Response _cart(FakeAccount account) => _ok({
    'items': [
      for (final MapEntry(:key, :value) in account.cart.entries)
        {
          'product': {'sku': key},
          'quantity': value,
        },
    ],
    'subtotal': _total(account.cart) / 100,
  });

  /// Answers one request.
  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path.replaceFirst('/api/v1', '');
    final name = '${request.method} $path';
    requests.add(name);
    if (offline) throw http.ClientException('offline', request.url);
    before?.call(name);
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    switch (name) {
      case 'POST /auth/login':
        final account = accounts[body['email']];
        return account == null || account.password != body['password']
            ? _no(401, 'Invalid email or password')
            : _session(account);
      case 'POST /auth/register':
        final email = body['email'] as String;
        if (accounts.containsKey(email)) {
          return _no(409, 'Email is already registered');
        }
        final account = accounts[email] = FakeAccount(
          body['name'] as String,
          email,
          body['password'] as String,
        );
        return verifyEmail
            ? _ok({'user': _user(account)}, 201)
            : _session(account, 201);
      case 'POST /auth/refresh-token':
        final email = refresh.remove(body['refreshToken']);
        return email == null
            ? _no(401, 'Refresh token is invalid')
            : _session(accounts[email]!);
      case 'POST /auth/logout':
        refresh.remove(body['refreshToken']);
        return _ok(null);
      case 'POST /auth/forgot-password':
        return _ok(null);
      case 'POST /auth/reset-password':
        if (body['token'] != 'code123') {
          return _no(400, 'Password reset token is invalid or has expired');
        }
        accounts[demoEmail]!.password = body['password'] as String;
        return _ok(null);
    }

    final token = request.headers['Authorization']?.split(' ').last;
    final account = accounts[access[token]];
    if (account == null) return _no(401, 'Token is invalid or has expired');
    final sku = path.split('/').last.replaceFirst('id-', '');
    switch (path.split('/')[1]) {
      case 'auth':
        if (request.method == 'GET') return _ok({'user': _user(account)});
        account.name = body['name'] as String;
        if (body.containsKey('phone')) {
          account.phone = body['phone'] as String?;
        }
        if (body.containsKey('address')) {
          account.address = body['address'] as Map<String, dynamic>?;
        }
        return _ok({'user': _user(account)});
      case 'favorites':
        if (request.method == 'GET') {
          return _ok([
            for (final sku in account.favorites) {'sku': sku},
          ]);
        }
        account.favorites.remove(sku);
        if (request.method == 'PUT') account.favorites.insert(0, sku);
        return http.Response('', 204);
      case 'cart':
        return _changeCart(account, request.method, sku, body);
      default:
        return _orders(account, request.method, path, body);
    }
  }

  /// Answers a request about the cart.
  http.Response _changeCart(
    FakeAccount account,
    String method,
    String sku,
    Map<String, dynamic> body,
  ) {
    if (method == 'GET') return _cart(account);
    if (method == 'DELETE') {
      account.cart.remove(sku);
      return _cart(account);
    }
    var id = sku;
    var quantity = body['quantity'] as int;
    if (method == 'POST') {
      id = (body['productId'] as String).replaceFirst('id-', '');
      quantity += account.cart[id] ?? 0;
    } else if (!account.cart.containsKey(id)) {
      return _no(404, 'Product is not in the cart');
    }
    if (quantity > stock[id]!) return _no(409, 'Only ${stock[id]} in stock');
    account.cart[id] = quantity;
    return _cart(account);
  }

  /// Answers a request about orders.
  http.Response _orders(
    FakeAccount account,
    String method,
    String path,
    Map<String, dynamic> body,
  ) {
    if (method == 'GET') return _ok(account.orders);
    if (path.endsWith('/cancel')) {
      final id = path.split('/')[2];
      final order = account.orders.firstWhere((order) => order['_id'] == id);
      if (order['status'] != 'pending' && order['status'] != 'confirmed') {
        return _no(409, 'This order can no longer be cancelled');
      }
      order['status'] = 'cancelled';
      return _ok(order);
    }
    if (account.cart.isEmpty) return _no(400, 'Your cart is empty');
    for (final MapEntry(:key, :value) in account.cart.entries) {
      if (value > stock[key]!) return _no(409, 'Only ${stock[key]} in stock');
    }
    account.cart.forEach((key, value) => stock[key] = stock[key]! - value);
    final order = _order(
      'order-${++_next}',
      'pending',
      27,
      account.cart,
      body['shippingAddress'] as Map<String, dynamic>,
    );
    account.orders.insert(0, order);
    account.cart.clear();
    return _ok(order, 201);
  }
}
