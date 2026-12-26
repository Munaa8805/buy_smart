import 'package:buy_smart/app.dart';
import 'package:buy_smart/state/shop_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _pages = [
  '/', '/login', '/register', '/home', '/products', '/favorites', '/profile', //
  '/product/headphones', '/product/bottle', '/product/missing', '/cart',
  '/checkout', '/cards', '/orders', '/track/BS-84920', '/track/BS-84105',
];

Future<ShopModel> _signedIn() async {
  final shop = await newShop();
  await shop.signIn('alex@buysmart.app', 'password1');
  return shop;
}

Future<void> _open(
  WidgetTester tester,
  ShopModel shop,
  String location, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    BuySmartApp(key: UniqueKey(), shop: shop, initialLocation: location),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(390, 844), 1.0),
    (Size(390, 844), 1.6),
    (Size(1024, 768), 1.0),
  ]) {
    testWidgets('every page fits ${size.width} wide at ${scale}x text', (
      tester,
    ) async {
      final shop = await _signedIn();
      for (final page in _pages) {
        await _open(tester, shop, page, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: page);
        final scrollable = find.byType(CustomScrollView);
        await tester.drag(scrollable, const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$page scrolled');
      }
    });
  }

  testWidgets('guest shops, signs in at checkout and pays', (tester) async {
    final shop = await newShop();
    await _open(tester, shop, '/');
    await _tap(tester, find.text('Get Started'));
    await _tap(tester, find.text('Products'));
    await tester.enterText(find.byType(TextField), 'halo');
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);
    await _tap(tester, find.text('Halo Desk Lamp'));
    await _tap(tester, find.byTooltip('Increase quantity'));
    await _tap(tester, find.text('Add to Cart'));
    expect(shop.cartCount, 2);
    await _tap(tester, find.text('View Cart'));
    await _tap(tester, find.textContaining('Place Order'));

    expect(find.text('Sign In to BuySmart'), findsOneWidget);
    await _tap(tester, find.text('Sign In'));
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'alex@buysmart.app',
    );
    await tester.enterText(find.byType(TextFormField).last, 'password1');
    await _tap(tester, find.text('Sign In'));

    expect(find.text('Payment & Order'), findsOneWidget);
    await _tap(tester, find.textContaining(r'Pay $'));
    expect(find.text('Order Confirmed'), findsOneWidget);
    expect(shop.cartCount, 0);
    await _tap(tester, find.text('View Order History'));
    expect(find.text('5 orders'), findsOneWidget);
    await _tap(tester, find.text('Track Order').first);
    expect(find.text('Order Confirmed & Packed'), findsOneWidget);
  });

  testWidgets('new shopper adds an address and pays with a new card', (
    tester,
  ) async {
    final shop = await newShop();
    await shop.register('sam_lee', 'sam@example.com', 'password1');
    shop.addToCart(shop.productById('charger')!);
    await _open(tester, shop, '/checkout');
    await _tap(tester, find.text('Add'));
    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(sheetFields.at(1), '1 Main St');
    await tester.enterText(sheetFields.at(3), 'Austin, TX 78701');
    await _tap(tester, find.text('Save Address'));
    expect(find.text('1 Main St, Austin, TX 78701'), findsOneWidget);

    await _tap(tester, find.textContaining(r'Pay $'));
    expect(find.text('Enter the 16-digit card number'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      '4242424242424242',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '1299');
    await tester.enterText(find.byType(TextFormField).at(2), '123');
    expect(find.text('4242 4242 4242 4242'), findsOneWidget);
    expect(find.text('12/99'), findsOneWidget);
    await _tap(tester, find.textContaining(r'Pay $'));
    expect(find.textContaining('with Visa •••• 4242'), findsOneWidget);
  });

  testWidgets('edits and clears the apartment', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/profile');
    for (final (input, line) in const [
      (' Unit 9 ', '742 Valencia St, Unit 9'),
      ('', '742 Valencia St'),
    ]) {
      await _tap(tester, find.text('Edit Address'));
      final apartment = find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextFormField),
          )
          .at(2);
      await tester.enterText(apartment, input);
      await _tap(tester, find.text('Save Address'));
      expect(find.text('$line\nSan Francisco, CA 94110'), findsOneWidget);
    }
    expect(shop.address!.apartment, '');
  });

  testWidgets('lists saved cards and updates the one tapped', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/cards');
    expect(find.text('1 card'), findsOneWidget);

    Future<void> fill(String name, String number) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), name);
      await tester.enterText(fields.at(1), number);
      await tester.enterText(fields.at(2), '1299');
      await tester.enterText(fields.at(3), '123');
      await tester.enterText(fields.at(4), '94110');
    }

    await fill('Work Card', '4532000000001234');
    await _tap(tester, find.bySemanticsLabel('Set as default card'));
    await _tap(tester, find.text('Register Visa Card'));
    expect(find.text('2 cards'), findsOneWidget);
    expect(find.text('Work Card · Expires 12/99'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);

    await _tap(tester, find.text('Visa •••• 1234'));
    expect(find.text('Update Visa •••• 1234'), findsOneWidget);
    await fill('Work Card', '4532000000005678');
    await _tap(tester, find.text('Update Visa Card'));
    expect(shop.cards.map((c) => c.last4), ['4829', '5678']);
  });

  testWidgets('category links filter the catalog', (tester) async {
    final shop = await newShop();
    await _open(tester, shop, '/home');
    await _tap(tester, find.text('Workspace'));
    expect(find.text('3 items'), findsOneWidget);
  });

  testWidgets('updates a saved card and undoes a removed favorite', (
    tester,
  ) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/cards');
    await _tap(tester, find.text('Update •••• 4829'));
    await tester.enterText(
      find.byType(TextFormField).at(1),
      '4532000000001234',
    );
    await tester.enterText(find.byType(TextFormField).at(3), '123');
    await tester.enterText(find.byType(TextFormField).at(4), 'k1a 0b1!');
    expect(find.text('K1A 0B1'), findsOneWidget);
    await _tap(tester, find.text('Update Visa Card'));
    expect(shop.cards.single.last4, '1234');

    await _tap(tester, find.text('Favorites'));
    await _tap(tester, find.byTooltip('Remove from favorites').first);
    expect(shop.favorites, hasLength(2));
    await _tap(tester, find.text('Undo'));
    expect(shop.favorites, hasLength(3));
  });
}
