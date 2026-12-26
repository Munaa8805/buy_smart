import 'package:buy_smart/format.dart';
import 'package:buy_smart/models/account.dart';
import 'package:buy_smart/models/order.dart';
import 'package:buy_smart/state/shop_model.dart';
import 'package:buy_smart/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _email = 'alex@buysmart.app';
const _password = 'password1';
const _card = PaymentCard(holder: 'A', last4: '1111', expiry: '09/28');

void main() {
  test('totals charge the deal price plus delivery and tax', () async {
    final shop = await newShop();
    expect(CartTotals.of(shop.cartLines).total, 0);
    shop.addToCart(shop.productById('headphones')!);
    shop.addToCart(shop.productById('earbuds')!);
    final totals = CartTotals.of(shop.cartLines);
    expect(totals.subtotal, 19900 + 14900);
    expect(totals.delivery, 1200);
    expect(totals.tax, 2784);
    expect(totals.total, 38784);
  });

  test('quantity is capped by stock and by ten', () async {
    final shop = await newShop();
    final mouse = shop.productById('mouse')!;
    final bottle = shop.productById('bottle')!;
    expect(shop.addToCart(mouse, 5), 3);
    expect(shop.addToCart(mouse), 0);
    expect(shop.addToCart(bottle, 20), 10);
    shop.setQuantity(mouse, 0);
    expect(shop.cartCount, 10);
  });

  test('a guest cart and favorites follow the shopper into sign-in', () async {
    final shop = await newShop();
    shop.addToCart(shop.productById('earbuds')!);
    shop.toggleFavorite(shop.productById('lamp')!);
    await shop.signIn(_email, _password);
    expect(shop.cartLines.map((l) => (l.product.id, l.quantity)), [
      ('headphones', 1),
      ('earbuds', 2),
    ]);
    expect(shop.favorites.last.id, 'lamp');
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
    expect(restarted.orders.first.totalCents, 38784);
    expect(restarted.countOrders(OrderStatus.inTransit), 2);
  });

  test(
    'apartment is saved, and older addresses without one still load',
    () async {
      final shop = await newShop();
      await shop.signIn(_email, _password);
      shop.saveAddress(
        const Address(
          recipient: 'Alex',
          street: '1 Main St',
          apartment: 'Unit 9',
          city: 'Austin, TX 78701',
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
    },
  );

  test('accounts are separate', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    await shop.register('sam_lee', 'sam@example.com', _password);
    expect(shop.user!.name, 'Sam Lee');
    expect(shop.orders, isEmpty);
    expect(shop.cards, isEmpty);
    await shop.signIn(_email, _password);
    expect(shop.orders, hasLength(4));
  });

  test('checkout without an address is refused', () async {
    final shop = await newShop();
    await shop.register('sam_lee', 'sam@example.com', _password);
    shop.addToCart(shop.productById('lamp')!);
    await expectLater(shop.placeOrder(_card), throwsStateError);
    expect(shop.cartCount, 1);
  });

  test('saving cards sets the default and replaces the edited one', () async {
    final shop = await newShop();
    await shop.signIn(_email, _password);
    final original = shop.defaultCard!;
    shop.saveCard(_card, makeDefault: false);
    expect(shop.cards.map((c) => c.last4), ['4829', '1111']);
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
}
