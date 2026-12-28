import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/new_password_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/product_details_screen.dart';
import 'screens/products_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/track_order_screen.dart';
import 'screens/visa_card_screen.dart';
import 'state/shop_model.dart';
import 'theme/app_theme.dart';
import 'widgets/catalog_gate.dart';
import 'widgets/common.dart';
import 'widgets/shop_page.dart';

/// Creates the list of pages and the paths that open them.
GoRouter buildRouter(ShopModel shop, {String initialLocation = '/'}) {
  // Checkout, orders and cards belong to an account, so guests sign in first.
  String? requireAccount(BuildContext context, GoRouterState state) {
    if (shop.isSignedIn) return null;
    return Uri(
      path: '/login',
      queryParameters: {'from': state.uri.path},
    ).toString();
  }

  GoRoute tab(String path, Widget Function(GoRouterState) build) => GoRoute(
    path: path,
    pageBuilder: (context, state) =>
        NoTransitionPage(key: state.pageKey, child: build(state)),
  );

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/login',
        builder: (_, state) =>
            LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/register',
        builder: (_, state) =>
            RegisterScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, state) =>
            ForgotPasswordScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/new-password',
        builder: (_, state) =>
            NewPasswordScreen(from: state.uri.queryParameters['from']),
      ),
      tab(
        '/home',
        (_) => const CatalogGate(tab: ShopTab.home, child: HomeScreen()),
      ),
      tab(
        '/products',
        (state) => CatalogGate(
          tab: ShopTab.products,
          child: ProductsScreen(
            category: state.uri.queryParameters['cat'],
            query: state.uri.queryParameters['q'],
          ),
        ),
      ),
      tab(
        '/favorites',
        (_) =>
            const CatalogGate(tab: ShopTab.favorites, child: FavoritesScreen()),
      ),
      tab('/profile', (_) => const ProfileScreen()),
      GoRoute(
        path: '/edit-profile',
        redirect: requireAccount,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (_, state) => CatalogGate(
          tab: ShopTab.products,
          child: ProductDetailsScreen(productId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/cart',
        builder: (_, _) => const CatalogGate(child: CartScreen()),
      ),
      GoRoute(
        path: '/checkout',
        redirect: requireAccount,
        builder: (_, _) => const CatalogGate(child: CheckoutScreen()),
      ),
      GoRoute(
        path: '/cards',
        redirect: requireAccount,
        builder: (_, _) => const VisaCardScreen(),
      ),
      GoRoute(
        path: '/orders',
        redirect: requireAccount,
        builder: (_, _) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/track/:id',
        redirect: requireAccount,
        builder: (_, state) =>
            TrackOrderScreen(orderId: state.pathParameters['id']!),
      ),
    ],
  );
}

/// The root widget: shares the state, theme and router with every screen.
class BuySmartApp extends StatefulWidget {
  const BuySmartApp({
    super.key,
    required this.shop,
    this.initialLocation = '/',
  });

  /// The app's state, shared with every screen.
  final ShopModel shop;

  /// The first page to show.
  final String initialLocation;

  /// Creates the state that holds this widget's changing data.
  @override
  State<BuySmartApp> createState() => _BuySmartAppState();
}

/// Keeps the router alive while the app is open.
class _BuySmartAppState extends State<BuySmartApp> {
  /// Created once, so redrawing the app doesn't reset navigation.
  late final _router = buildRouter(
    widget.shop,
    initialLocation: widget.initialLocation,
  );

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    unawaited(_notices.cancel());
    _router.dispose();
    super.dispose();
  }

  /// Gives access to the message bar from outside the pages.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  /// Listens for problems in the background.
  late final StreamSubscription<ShopNotice> _notices;

  /// Starts listening.
  @override
  void initState() {
    super.initState();
    _notices = widget.shop.notices.listen(_showNotice);
  }

  /// Shows the problem, and the sign-in page when the session has ended.
  void _showNotice(ShopNotice notice) {
    if (notice.sessionExpired) _router.go('/login');
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(messageBar(notice.message));
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.shop,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: MaterialApp.router(
          title: 'BuySmart',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _messenger,
          theme: buildAppTheme(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
