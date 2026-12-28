import 'package:buy_smart/app.dart';
import 'package:buy_smart/models/order.dart';
import 'package:buy_smart/models/product.dart';
import 'package:buy_smart/state/shop_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';
import 'sample_products.dart';

/// Every page checked for layout problems.
const _pages = [
  '/', '/login', '/register', '/home', '/products', '/favorites', '/profile', //
  '/product/AUD-PULSE-ANC',
  '/product/ACC-STEEL-BTL',
  '/product/missing',
  '/cart',
  '/checkout', '/cards', '/orders', '/track/BS-84920', '/track/BS-84105',
  '/forgot-password', '/new-password', '/edit-profile',
];

/// A shop with the demo shopper signed in.
Future<ShopModel> _signedIn() async {
  final shop = await newShop();
  await shop.signIn('alex@buysmart.app', 'password1');
  return shop;
}

/// Shows the page at [location] with this screen and text size.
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

/// Scrolls to a widget and taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Runs the tests that use the app like a shopper.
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

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(390, 844), 1.0),
    (Size(390, 844), 1.6),
    (Size(1024, 768), 1.0),
  ]) {
    testWidgets('welcome slides fit ${size.width} wide at ${scale}x text', (
      tester,
    ) async {
      await _open(tester, await newShop(), '/', size: size, textScale: scale);
      expect(find.textContaining('Smart Gear'), findsOneWidget);
      await _tap(tester, find.byTooltip('Next'));
      expect(find.textContaining('Shop Smarter.'), findsOneWidget);
      await _tap(tester, find.byTooltip('Next'));
      expect(find.textContaining('Track Orders'), findsOneWidget);
      await _tap(tester, find.byTooltip('Enter BuySmart'));
      expect(find.text('Products'), findsWidgets);
      expect(find.text('Skip'), findsNothing);
    });
  }

  testWidgets('welcome slides can be swiped and stepped through', (
    tester,
  ) async {
    await _open(tester, await newShop(), '/');
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Shop Smarter.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Step 1 of 3'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Smart Gear'), findsOneWidget);
  });

  testWidgets('resets a forgotten password and returns to sign in', (
    tester,
  ) async {
    await _open(tester, await newShop(), '/login?from=/orders');
    await _tap(tester, find.text('Forgot password?'));
    await _tap(tester, find.text('Send Reset Link'));
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), demoEmail);
    await _tap(tester, find.text('Send Reset Link'));
    expect(find.textContaining('If $demoEmail has an account'), findsOneWidget);
    await _tap(tester, find.text('Try another email'));
    expect(find.text('Reset Your Password'), findsOneWidget);
    await _tap(tester, find.text('Send Reset Link'));

    await _tap(tester, find.text('Set New Password'));
    await tester.enterText(find.byType(TextFormField).at(0), 'wrong');
    await tester.enterText(find.byType(TextFormField).at(1), 'password3');
    await tester.enterText(find.byType(TextFormField).last, 'password2');
    await _tap(tester, find.text('Update Password'));
    expect(find.textContaining('Passwords do not match'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'password3');
    await _tap(tester, find.text('Update Password'));
    expect(
      find.text('Password reset token is invalid or has expired'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'https://buysmart.app/reset?token=code123',
    );
    await _tap(tester, find.text('Update Password'));
    expect(find.text('Password Updated'), findsOneWidget);

    // Signing in still continues to the page that asked for it.
    await _tap(tester, find.text('Sign In Now'));
    await tester.enterText(find.byType(TextFormField).first, demoEmail);
    await tester.enterText(find.byType(TextFormField).last, 'password3');
    await _tap(tester, find.text('Sign In'));
    expect(find.text('Order History'), findsOneWidget);
  });

  testWidgets('explains when a new email has to be confirmed', (tester) async {
    final shop = await newShop();
    server.verifyEmail = true;
    await _open(tester, shop, '/register');
    for (final (i, text) in [
      'sam_lee',
      'sam@example.com',
      'secret12',
    ].indexed) {
      await tester.enterText(find.byType(TextFormField).at(i), text);
    }
    await _tap(tester, find.text('Create Account'));
    expect(find.text('Check Your Inbox'), findsOneWidget);
    expect(shop.isSignedIn, isFalse);
  });

  testWidgets('an ended session leads back to sign in', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/home');
    server.access.clear();
    server.refresh.clear();
    shop.toggleFavorite(shop.products.first);
    await tester.pumpAndSettle();
    expect(find.text('Sign In to BuySmart'), findsOneWidget);
    expect(find.text('Your session has expired. Sign in again.'), findsWidgets);
  });

  testWidgets('edits the profile', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/profile');
    await _tap(tester, find.byTooltip('Edit profile'));
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), '');
    // Lets the page finish scrolling to the field.
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Save Profile'));
    expect(find.text('Enter your full name'), findsNWidgets(2));
    expect(find.text('Profile Updated'), findsNothing);

    await tester.enterText(fields.at(0), 'Alexis Mercer');
    await tester.enterText(fields.at(3), '+1 415 555 0100');
    await tester.enterText(fields.at(4), 'Office');
    await tester.enterText(fields.at(9), 't2n 3l3');
    await tester.pumpAndSettle();
    expect(find.text('Alexis Mercer'), findsNWidgets(2));
    await _tap(tester, find.text('Save Profile'));
    expect(find.text('Profile Updated'), findsOneWidget);
    expect(shop.user!.phone, '+1 415 555 0100');
    expect(shop.address!.recipient, 'Alexis Mercer');

    await _tap(tester, find.text('Back to Profile'));
    expect(find.text('Alexis Mercer'), findsOneWidget);
    expect(find.text('Office · Default'), findsOneWidget);
    expect(find.textContaining('San Francisco, CA T2N 3L3'), findsOneWidget);
  });

  testWidgets('a new shopper can save a profile without an address', (
    tester,
  ) async {
    final shop = await newShop();
    await shop.register('sam_lee', 'sam@example.com', 'password1');
    await _open(tester, shop, '/edit-profile');
    await _tap(tester, find.text('Save Profile'));
    expect(find.text('Your account details have been saved.'), findsOneWidget);
    expect(shop.address, isNull);

    // Once part of an address is typed, the rest is needed too.
    await tester.enterText(find.byType(TextFormField).at(5), '1 Main St');
    await _tap(tester, find.text('Save Profile'));
    expect(find.text('Enter a city'), findsOneWidget);
    expect(find.text('Enter a phone number for the delivery'), findsOneWidget);
    expect(shop.address, isNull);
  });

  testWidgets('cancels an order after confirming', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/orders');
    expect(find.text('Cancelled (1)'), findsNothing);
    // The one that has shipped can't be cancelled.
    expect(find.text('Order Placed (1)'), findsOneWidget);
    await _tap(tester, find.text('Cancel Order'));
    await _tap(tester, find.text('Keep Order'));
    expect(shop.countOrders(OrderStatus.pending), 1);

    await _tap(tester, find.text('Cancel Order'));
    await _tap(tester, find.text('Yes, Cancel Order'));
    expect(find.text('Cancelled · Refund initiated'), findsOneWidget);
    expect(find.text('Cancel Order'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Cancelled (1)'));
    await _tap(tester, find.text('Track Order'));
    expect(find.text('Your payment is being refunded'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guest shops, signs in at checkout and pays', (tester) async {
    final shop = await newShop();
    await _open(tester, shop, '/');
    await _tap(tester, find.text('Skip'));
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
    expect(find.text('We’ve received your order'), findsOneWidget);
    expect(find.text('Paid with Visa •••• 4829'), findsOneWidget);
  });

  testWidgets('new shopper adds an address and pays with a new card', (
    tester,
  ) async {
    final shop = await newShop();
    await shop.register('sam_lee', 'sam@example.com', 'password1');
    shop.addToCart(shop.productById('ACC-TRIO-STAND')!);
    await _open(tester, shop, '/checkout');
    await _tap(tester, find.text('Add'));
    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(sheetFields.at(3), '1 Main St');
    await tester.enterText(sheetFields.at(5), 'Austin');
    await tester.enterText(sheetFields.at(6), 'TX');
    await tester.enterText(sheetFields.at(7), '78701');
    await _tap(tester, find.text('Save Address'));
    expect(find.text('Enter a phone number for the delivery'), findsOneWidget);
    await tester.enterText(sheetFields.at(1), '512 555 0100');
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
    await _open(tester, shop, '/checkout');
    for (final (input, line) in const [
      (' Unit 9 ', '742 Valencia St, Unit 9'),
      ('', '742 Valencia St'),
    ]) {
      await _tap(tester, find.text('Change'));
      final apartment = find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextFormField),
          )
          .at(4);
      await tester.enterText(apartment, input);
      await _tap(tester, find.text('Save Address'));
      expect(find.text('$line, San Francisco, CA 94110'), findsOneWidget);
    }
    expect(shop.address!.apartment, '');
  });

  testWidgets('lists saved cards and updates the one tapped', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/cards');
    expect(find.text('2 cards'), findsOneWidget);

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
    expect(find.text('3 cards'), findsOneWidget);
    expect(find.text('Work Card · Exp 12/99'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);

    await _tap(tester, find.text('Visa •••• 1234'));
    expect(find.text('Update Visa •••• 1234'), findsOneWidget);
    await fill('Work Card', '4532000000005678');
    await _tap(tester, find.text('Update Visa Card'));
    expect(shop.cards.map((c) => c.last4), ['4829', '1094', '5678']);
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
    expect(shop.defaultCard!.last4, '1234');

    await _tap(tester, find.text('Favorites'));
    await _tap(tester, find.byTooltip('Remove from favorites').first);
    expect(shop.favorites, hasLength(2));
    await _tap(tester, find.text('Undo'));
    expect(shop.favorites, hasLength(3));
  });

  testWidgets('offers another try when the products don’t load', (
    tester,
  ) async {
    await newShop();
    final source = FakeProductRepository(null);
    final shop = await reload(source);
    await _open(tester, shop, '/home');
    expect(find.text('Couldn’t Load Products'), findsOneWidget);
    source.products = sampleProducts;
    await _tap(tester, find.text('Try Again'));
    expect(find.text('Featured Products'), findsOneWidget);
  });

  testWidgets('a sold-out product without photos or reviews can’t be bought', (
    tester,
  ) async {
    await newShop();
    final shop = await reload(
      FakeProductRepository(const [
        Product(
          id: 'X',
          serverId: 'id-X',
          name: 'Gone Watch',
          brand: 'Apple',
          category: 'Wearables',
          listPriceCents: 100,
          stock: 0,
          rating: 0,
          reviewCount: 0,
          overview: '',
          specs: {},
          images: [],
        ),
      ]),
    );
    for (final page in ['/home', '/products', '/product/X']) {
      await _open(tester, shop, page);
      expect(tester.takeException(), isNull, reason: page);
    }
    expect(find.text('No reviews yet'), findsOneWidget);
    expect(find.text('Sold out'), findsOneWidget);
    await _tap(tester, find.text('Sold Out'));
    expect(shop.cartCount, 0);
  });

  // That hint opens the iPhone's strong password panel, which blocks typing.
  testWidgets('password fields don’t ask for a strong password', (
    tester,
  ) async {
    final shop = await newShop();
    for (final page in ['/login', '/register', '/new-password']) {
      await _open(tester, shop, page);
      final fields = tester.widgetList<EditableText>(find.byType(EditableText));
      expect(fields.where((f) => f.obscureText), isNotEmpty, reason: page);
      for (final field in fields) {
        expect(
          field.autofillHints,
          isNot(contains(AutofillHints.newPassword)),
          reason: page,
        );
      }
    }
  });

  testWidgets('the address form stays open when saving fails', (tester) async {
    final shop = await _signedIn();
    await _open(tester, shop, '/checkout');
    await _tap(tester, find.text('Change'));
    server.offline = true;
    await _tap(tester, find.text('Save Address'));
    expect(
      find.text('No connection. Check your internet and try again.'),
      findsOneWidget,
    );
    server.offline = false;
    await _tap(tester, find.text('Save Address'));
    expect(find.text('Save Address'), findsNothing);
    expect(server.accounts[demoEmail]!.address!['zipCode'], '94110');
  });
}
