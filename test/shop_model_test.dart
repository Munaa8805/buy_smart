import 'package:buy_smart/data/api_auth_repository.dart';
import 'package:buy_smart/data/api_client.dart';
import 'package:buy_smart/data/api_shop_repository.dart';
import 'package:buy_smart/format.dart';
import 'package:buy_smart/models/account.dart';
import 'package:buy_smart/models/order.dart';
import 'package:buy_smart/models/product.dart';
import 'package:buy_smart/state/shop_model.dart';
import 'package:buy_smart/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'sample_products.dart';

/// Shorter names for the demo shopper's sign-in.
const _email = demoEmail;
const _password = demoPassword;

/// A sample saved card used in several tests.
const _card = PaymentCard(holder: 'A', last4: '1111', expiry: '09/28');

/// Runs the tests for the shop's rules, formats and form checks.
void main() {
  test('totals charge the deal price plus delivery and tax', () async {
    final shop = await newShop();
    expect(CartTotals.of(shop.cartLines).total, 0);
    shop.addToCart(shop.productById('AUD-PULSE-ANC')!);
    shop.addToCart(shop.productById('AUD-PULSE-MINI')!);
    final totals = CartTotals.of(shop.cartLines);
    expect(totals.subtotal, 19900 + 14900);
    expect(totals.delivery, 1200);
    expect(totals.tax, 2784);
    expect(totals.total, 38784);
  });

  test('quantity is capped by stock and by ten', () async {
    final shop = await newShop();
    final mouse = shop.productById('ACC-ERGO-MOUSE')!;
    final bottle = shop.productById('ACC-STEEL-BTL')!;
    expect(shop.addToCart(mouse, 5), 3);
    expect(shop.addToCart(mouse), 0);
    expect(shop.addToCart(bottle, 20), 10);
    shop.setQuantity(mouse, 0);
    expect(shop.cartCount, 10);
  });

  test('a guest cart and favorites follow the shopper into sign-in', () async {
    final shop = await newShop();
    shop.addToCart(shop.productById('AUD-PULSE-MINI')!);
    shop.toggleFavorite(shop.productById('HOM-HALO-LAMP')!);
    await shop.signIn(_email, _password);
    expect(shop.cartLines.map((l) => (l.product.id, l.quantity)), [
      ('AUD-PULSE-ANC', 1),
      ('AUD-PULSE-MINI', 2),
    ]);
    expect(shop.favorites.last.id, 'HOM-HALO-LAMP');
    await pumpEventQueue();
    expect(server.accounts[_email]!.cart['AUD-PULSE-MINI'], 2);
    expect(server.accounts[_email]!.favorites, contains('HOM-HALO-LAMP'));
    await shop.signOut();
    expect(shop.cartCount, 0);
    expect(shop.orders, isEmpty);
  });

  test('session, cart and orders survive a restart', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    final order = await shop.placeOrder(shop.defaultCard!);
    await pumpEventQueue();

    final restarted = await reload();
    expect(restarted.user!.email, _email);
    expect(restarted.cartCount, 0);
    expect(restarted.orders.first.id, order.id);
    // The server doesn't know about delivery and tax.
    expect(restarted.orders.first.totalCents, 19900 + 14900);
    expect(restarted.paidWith(order), 'Visa •••• 4829');
    expect(restarted.countOrders(OrderStatus.pending), 2);
  });

  test(
    'apartment is saved, and older addresses without one still load',
    () async {
      final shop = await newShop();
      await shop.signIn(_email, _password);
      await shop.saveAddress(
        const Address(
          recipient: 'Alex',
          street: '1 Main St',
          apartment: 'Unit 9',
          city: 'Austin',
          state: 'TX',
          zip: '78701',
        ),
      );
      await pumpEventQueue();
      expect(
        (await reload()).address!.singleLine,
        '1 Main St, Unit 9, Austin, TX 78701',
      );

      final old = Address.fromJson({
        'recipient': 'Alex',
        'street': '1 Main St, Apt 2',
        'city': 'Austin, TX 78701',
      });
      expect(old.singleLine, '1 Main St, Apt 2, Austin, TX 78701');
      expect((old.label, old.city), ('Home', 'Austin'));
      expect((old.state, old.zip), ('TX', '78701'));
    },
  );

  test('older one-line cities are split only when they fit the pattern', () {
    (String, String, String) split(String city) {
      final address = Address.fromJson({
        'recipient': 'A',
        'street': 'B',
        'city': city,
      });
      expect(address.cityLine, city);
      return (address.city, address.state, address.zip);
    }

    expect(split('Calgary, AB T2N 3L3'), ('Calgary', 'AB', 'T2N 3L3'));
    expect(split('Taos, New Mexico 87571'), ('Taos', 'New Mexico', '87571'));
    expect(split('Ulaanbaatar'), ('Ulaanbaatar', '', ''));
  });

  test('account details go to the server, the username stays', () async {
    final shop = await newShop();
    await shop.register('sam_lee', 'Sam@Example.com', _password);
    expect((shop.user!.name, shop.user!.username), ('Sam Lee', 'sam_lee'));
    await shop.updateProfile(
      const AppUser(
        name: 'Sam L',
        username: 'sammy',
        email: 'sam@example.com',
        phone: '99112233',
      ),
    );
    expect(server.accounts['sam@example.com']!.name, 'Sam L');
    expect(server.accounts['sam@example.com']!.phone, '99112233');
    final restarted = await reload();
    expect(restarted.user!.username, 'sammy');
    await restarted.signOut();
    await restarted.signIn('sam@example.com', _password);
    expect(
      (restarted.user!.name, restarted.user!.phone),
      ('Sam L', '99112233'),
    );
  });

  test('the server’s reason is given when sign-in fails', () async {
    final shop = await newShop();
    Future<String> reason(Future<void> attempt) => attempt.then(
      (_) => 'worked',
      onError: (Object error) => errorMessage(error, 'fallback'),
    );
    expect(
      await reason(shop.signIn(_email, 'wrong-password1')),
      'Invalid email or password',
    );
    expect(
      await reason(shop.register('alex', _email, _password)),
      'Email is already registered',
    );
    server.offline = true;
    expect(
      await reason(shop.signIn(_email, _password)),
      startsWith('No connection'),
    );
    expect(shop.isSignedIn, isFalse);
  });

  test('cancelled orders are saved and can’t be cancelled twice', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    await shop.cancelOrder(shop.orderById('BS-84920')!);
    final order = (await reload()).orderById('BS-84920')!;
    expect(order.status, OrderStatus.cancelled);
    await expectLater(shop.cancelOrder(order), throwsStateError);
  });

  test('phone numbers are optional but checked', () {
    for (final phone in ['', '+1 (415) 555-0194', '99112233']) {
      expect(Validators.phone(phone), isNull, reason: phone);
    }
    for (final phone in ['123', 'call me', '1234567890123456']) {
      expect(Validators.phone(phone), isNotNull, reason: phone);
    }
  });

  test('accounts are separate', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    await shop.register('sam_lee', 'sam@example.com', _password);
    expect(shop.user!.name, 'Sam Lee');
    expect(shop.cartCount, 0);
    expect(shop.orders, isEmpty);
    expect(shop.cards, isEmpty);
    await shop.signIn(_email, _password);
    expect(shop.orders, hasLength(4));
  });

  test('checkout without an address is refused', () async {
    final shop = await newShop();
    await shop.register('sam_lee', 'sam@example.com', _password);
    shop.addToCart(shop.productById('HOM-HALO-LAMP')!);
    await expectLater(shop.placeOrder(_card), throwsStateError);
    expect(shop.cartCount, 1);
  });

  test('saving cards sets the default and replaces the edited one', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    final original = shop.defaultCard!;
    shop.saveCard(_card, makeDefault: false);
    expect(shop.cards.map((c) => c.last4), ['4829', '1094', '1111']);
    shop.saveCard(_card, makeDefault: true, replacing: original);
    expect(shop.defaultCard!.last4, '1111');
    expect(shop.cards.where((c) => c.last4 == '1111'), hasLength(1));
  });

  test('buy again refills the cart', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    expect(shop.buyAgain(shop.orderById('BS-82914')!), 3);
    expect(shop.cartCount, 5);
  });

  test('formats money and dates', () {
    expect(formatMoney(123456789), r'$1,234,567.89');
    expect(formatMoney(5), r'$0.05');
    expect(formatMoneyShort(19900), r'$199');
    expect(
      formatDateTime(DateTime(2026, 12, 25, 14, 5)),
      'Dec 25, 2026 · 02:05 PM',
    );
    expect(formatDateTime(DateTime(2026, 1, 1)), 'Jan 1, 2026 · 12:00 AM');
  });

  test('card expiry covers the whole month', () {
    final now = DateTime(2026, 12, 25);
    expect(Validators.expiry('12/26', now: now), isNull);
    expect(Validators.expiry('11/26', now: now), 'Card has expired');
    expect(Validators.expiry('13/27', now: now), isNotNull);
    expect(Validators.visaNumber('5532 0000 0000 4829'), isNotNull);
    expect(Validators.visaNumber('4532 0000 0000 4829'), isNull);
  });

  test('billing ZIP accepts letters and numbers', () {
    for (final code in ['94107', '94107-1234', 'K1A 0B1', 'SW1A 1AA']) {
      expect(Validators.zip(code), isNull, reason: code);
    }
    for (final code in ['', '12', 'ABCDE', '94107-', '12345678901']) {
      expect(Validators.zip(code), isNotNull, reason: code);
    }
  });

  test('signing in before the products arrive keeps the guest cart', () async {
    final shop = await newShop();
    shop.addToCart(shop.productById('HOM-HALO-LAMP')!);
    await pumpEventQueue();

    final source = FakeProductRepository(null);
    final offline = await reload(source);
    expect(offline.catalogStatus, CatalogStatus.failed);
    await offline.register('sam_lee', 'sam@example.com', _password);
    source.products = sampleProducts;
    await offline.loadCatalog();
    expect(offline.catalogStatus, CatalogStatus.ready);
    expect(offline.cartLines.single.product.id, 'HOM-HALO-LAMP');
  });

  test('the cart follows stock that changed since', () async {
    final shop = await newShop();
    shop.addToCart(shop.productById('ACC-STEEL-BTL')!, 5);
    shop.addToCart(shop.productById('HOM-HALO-LAMP')!);
    await pumpEventQueue();

    Product stocked(String id, int stock) => Product(
      id: id,
      serverId: 'id-$id',
      name: id,
      brand: '',
      category: 'Audio',
      listPriceCents: 100,
      stock: stock,
      rating: 0,
      reviewCount: 0,
      overview: '',
      specs: const {},
      images: const [],
    );
    final later = await reload(
      FakeProductRepository([
        stocked('ACC-STEEL-BTL', 2),
        stocked('HOM-HALO-LAMP', 0),
      ]),
    );
    expect(later.cartLines.map((l) => (l.product.id, l.quantity)), [
      ('ACC-STEEL-BTL', 2),
    ]);
    expect(later.addToCart(later.productById('HOM-HALO-LAMP')!), 0);
  });

  test('quick taps are sent as one change', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.requests.clear();
    final headphones = shop.productById('AUD-PULSE-ANC')!;
    for (var quantity = 2; quantity <= 5; quantity++) {
      shop.setQuantity(headphones, quantity);
    }
    expect(shop.cartCount, 6);
    await pumpEventQueue();
    expect(server.requests, ['PATCH /cart/items/id-AUD-PULSE-ANC']);
    expect(server.accounts[_email]!.cart['AUD-PULSE-ANC'], 5);
    shop.setQuantity(headphones, 0);
    await pumpEventQueue();
    expect(server.accounts[_email]!.cart, {'AUD-PULSE-MINI': 1});
  });

  test('refused changes are taken back with a reason', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    final notices = <String>[];
    shop.notices.listen((notice) => notices.add(notice.message));

    server.stock['AUD-PULSE-ANC'] = 1;
    shop.setQuantity(shop.productById('AUD-PULSE-ANC')!, 3);
    await pumpEventQueue();
    expect(notices, ['Only 1 in stock']);
    expect(shop.cartCount, 2);

    server.offline = true;
    shop.toggleFavorite(shop.productById('AUD-PULSE-ANC')!);
    expect(shop.favorites, hasLength(2));
    await pumpEventQueue();
    expect(notices.last, startsWith('No connection'));
    expect(shop.favorites, hasLength(3));
  });

  test('a product removed on another device is added again', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.accounts[_email]!.cart.remove('AUD-PULSE-MINI');
    shop.setQuantity(shop.productById('AUD-PULSE-MINI')!, 4);
    await pumpEventQueue();
    expect(server.accounts[_email]!.cart['AUD-PULSE-MINI'], 4);
  });

  test('expired access tokens are renewed once for all requests', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.access.clear();
    server.requests.clear();
    await shop.refreshAccount();
    expect(
      server.requests.where((r) => r == 'POST /auth/refresh-token'),
      hasLength(1),
    );
    // The new tokens were saved as well.
    expect((await reload()).orders, hasLength(4));
  });

  test('a session the server ended signs the shopper out', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    final notices = <ShopNotice>[];
    shop.notices.listen(notices.add);
    server.access.clear();
    server.refresh.clear();
    await shop.refreshAccount();
    await pumpEventQueue();
    expect(shop.isSignedIn, isFalse);
    expect(notices.single.sessionExpired, isTrue);
    expect((await reload()).isSignedIn, isFalse);
  });

  test('stays signed in and shows saved data without a connection', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.offline = true;
    final offline = await reload();
    expect(offline.isSignedIn, isTrue);
    expect(offline.cartCount, 2);
    expect(offline.orders, hasLength(4));
  });

  test('signing out tells the server', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    await shop.signOut();
    await pumpEventQueue();
    expect(server.refresh, isEmpty);
  });

  test('checkout stops when the cart changed elsewhere', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.price['AUD-PULSE-ANC'] = 99900;
    await expectLater(
      shop.placeOrder(shop.defaultCard!),
      throwsA(isA<CartChangedException>()),
    );
    server.price['AUD-PULSE-ANC'] = 19900;
    server.accounts[_email]!.cart['HOM-HALO-LAMP'] = 1;
    await expectLater(
      shop.placeOrder(shop.defaultCard!),
      throwsA(isA<CartChangedException>()),
    );
    // Now it is on screen, so trying again orders it too.
    expect(shop.cartCount, 3);
    final order = await shop.placeOrder(shop.defaultCard!);
    expect(order.itemCount, 3);
    expect(order.address.cityLine, 'San Francisco, CA 94110');
  });

  test('a lost connection while ordering is reported as unknown', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.before = (request) {
      if (request == 'POST /orders') throw Exception('cut off');
    };
    await expectLater(
      shop.placeOrder(shop.defaultCard!),
      throwsA(isA<OrderUnconfirmedException>()),
    );
    expect(shop.cartCount, 2);
  });

  test('an order that has shipped meanwhile isn’t cancelled', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    server.accounts[_email]!.orders.first['status'] = 'shipped';
    await expectLater(
      shop.cancelOrder(shop.orderById('BS-84920')!),
      throwsA(isA<ApiException>()),
    );
    await pumpEventQueue();
    expect(shop.orderById('BS-84920')!.status, OrderStatus.inTransit);
  });

  test('addresses survive the trip to the API and back', () {
    const full = Address(
      recipient: 'Sam',
      street: '1 Main St',
      apartment: 'Unit 9',
      city: 'Austin',
      state: 'TX',
      zip: '78701',
      country: 'US',
      phone: '5550100',
    );
    expect(addressToApi(full)['city'], 'Austin, TX');
    expect(addressFromApi(addressToApi(full)).toJson(), full.toJson());
  });

  test('the reset code is found in a pasted link', () {
    expect(resetToken(' abc '), 'abc');
    expect(resetToken('https://x.dev/reset?token=abc&a=1'), 'abc');
    expect(resetToken('https://x.dev/reset-password/abc'), 'abc');
  });

  test('passwords need a letter and a number', () {
    expect(Validators.password('пароль123'), isNull);
    expect(Validators.password('abcdefgh'), 'Add at least one number');
    expect(Validators.password('12345678'), 'Add at least one letter');
    expect(Validators.password('a1'), 'Use at least 8 characters');
  });

  test('data saved by older versions still loads', () {
    final data = AccountData.fromJson({
      'cart': {'headphones': 1},
      'favorites': <String>[],
      'orders': [
        {
          'id': 'BS-1',
          'status': 'inTransit',
          'placedAt': '2026-12-25T06:05:00.000',
          'deliveryDate': '2026-12-27T00:00:00.000',
          'lines': [
            {
              'productId': 'mouse',
              'name': 'Mouse',
              'variant': 'Black',
              'quantity': 1,
              'unitCents': 100,
            },
          ],
          'totalCents': 100,
          'paidWith': 'Visa',
          'address': {'recipient': 'A', 'street': 'B', 'city': 'C'},
          'trackingNumber': 'X',
          'events': <Object>[],
        },
      ],
      'cards': <Object>[],
      'address': null,
      'alertsEnabled': true,
    });
    expect(data.orders.single.lines.single.image, 'assets/images/mouse.jpg');
    expect(data.orders.single.address.isComplete, isFalse);
  });

  test('the phone and address follow the shopper to another phone', () async {
    final shop = await newShop();
    await shop.register('sam_lee', 'sam@example.com', _password);
    await shop.saveAddress(
      const Address(
        recipient: 'Mom',
        label: 'Office',
        street: '1 Main St',
        apartment: 'Unit 9',
        city: 'Austin',
        state: 'TX',
        zip: '78701',
        country: 'US',
        phone: '5550100',
      ),
    );
    final account = server.accounts['sam@example.com']!;
    expect(account.phone, '5550100');
    expect(account.address, {
      'streetAddress': '1 Main St',
      'aptSuite': 'Unit 9',
      'city': 'Austin',
      'state': 'TX',
      'zipCode': '78701',
      'country': 'US',
    });
    // This phone still knows who receives the parcels.
    await shop.refreshAccount();
    expect((shop.address!.recipient, shop.address!.label), ('Mom', 'Office'));

    SharedPreferences.setMockInitialValues({});
    final other = await reload();
    await other.signIn('sam@example.com', _password);
    expect(other.user!.phone, '5550100');
    expect(other.address!.singleLine, '1 Main St, Unit 9, Austin, TX 78701');
    expect(other.address!.recipient, 'Sam Lee');
    expect(other.address!.isComplete, isTrue);

    // Changed elsewhere, so the first phone follows.
    account.phone = '5550199';
    account.address = {
      'streetAddress': '2 Side St',
      'city': 'Ulaanbaatar',
      'country': 'MN',
    };
    await shop.refreshAccount();
    expect(shop.user!.phone, '5550199');
    expect(shop.address!.singleLine, '2 Side St, Ulaanbaatar');
    expect(shop.address!.phone, '5550199');
  });

  test('details only this phone has are kept until they are saved', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    expect(shop.user!.phone, '+1 (415) 555-0194');
    expect(shop.address!.city, 'San Francisco');
    expect(server.accounts[_email]!.address, isNull);
    await shop.updateProfile(shop.user!, address: shop.address);
    expect(server.accounts[_email]!.phone, '+1 (415) 555-0194');
    expect(server.accounts[_email]!.address!['city'], 'San Francisco');
    await shop.updateProfile(
      const AppUser(name: 'Alex', username: 'alex', email: _email),
    );
    expect(server.accounts[_email]!.phone, isNull);
    expect(server.accounts[_email]!.address, isNotNull);
    expect((await reload()).user!.phone, '');
  });
}
