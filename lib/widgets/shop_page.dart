import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// The four tabs in the bottom navigation.
enum ShopTab {
  /// Deals and featured products.
  home('Home', '/home', Symbols.home),

  /// The full catalog.
  products('Products', '/products', Symbols.grid_view),

  /// Saved products.
  favorites('Favorites', '/favorites', Symbols.favorite),

  /// Account, orders and settings.
  profile('Profile', '/profile', Symbols.person);

  const ShopTab(this.label, this.path, this.icon);

  /// Text under the icon.
  final String label;

  /// Page the tab opens.
  final String path;

  /// The tab's icon.
  final IconData icon;
}

/// Page frame: fixed header, scrolling slivers and the bottom navigation.
class ShopPage extends StatelessWidget {
  const ShopPage({
    super.key,
    required this.header,
    required this.slivers,
    this.tab,
  });

  /// Convenience for pages whose content is one short column.
  ShopPage.column({
    super.key,
    required this.header,
    required List<Widget> children,
    this.tab,
  }) : slivers = [
         SliverPadding(
           padding: const EdgeInsets.all(Gap.lg),
           sliver: SliverToBoxAdapter(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.stretch,
               children: children,
             ),
           ),
         ),
       ];

  /// Fixed bar at the top.
  final Widget header;

  /// The scrolling parts of the page.
  final List<Widget> slivers;

  /// The highlighted destination, if the page belongs to one.
  final ShopTab? tab;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            header,
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: slivers,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Hero(
        tag: 'bottom-navigation',
        transitionOnUserGestures: true,
        child: _BottomNavigation(active: tab),
      ),
    );
  }
}

/// Spacing and bottom line shared by both headers.
class _HeaderFrame extends StatelessWidget {
  const _HeaderFrame({required this.child});

  /// Content of the header.
  final Widget child;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 65),
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: child,
    );
  }
}

/// Logo header with sign-in and cart shortcuts, for top-level tabs.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final (signedIn, count) = context.select(
      (ShopModel shop) => (shop.isSignedIn, shop.cartCount),
    );
    return _HeaderFrame(
      child: Row(
        children: [
          const Expanded(
            child: Align(alignment: Alignment.centerLeft, child: BrandLogo()),
          ),
          if (!signedIn) ...[
            CircleIconButton(
              icon: Symbols.login,
              label: 'Sign in',
              onPressed: () => context.push('/login'),
            ),
            const SizedBox(width: Gap.sm),
          ],
          Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            textStyle: AppText.monoSm,
            textColor: AppColors.onOrange,
            backgroundColor: AppColors.orange,
            largeSize: 20,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            offset: const Offset(3, -3),
            child: CircleIconButton(
              icon: Symbols.shopping_bag,
              label: 'Open shopping cart',
              onPressed: () => context.push('/cart'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Back button, centred title and an optional trailing widget.
class TitleHeader extends StatelessWidget {
  const TitleHeader({
    super.key,
    required this.title,
    required this.fallback,
    this.trailing,
  });

  /// The page's title.
  final String title;

  /// Where back goes when there is no page underneath.
  final String fallback;

  /// Widget at the right side.
  final Widget? trailing;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return _HeaderFrame(
      child: Row(
        children: [
          CircleIconButton(
            icon: Symbols.arrow_back,
            label: 'Back',
            onPressed: () => goBack(context, fallback),
          ),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.headlineMd,
              ),
            ),
          ),
          const SizedBox(width: Gap.sm),
          trailing ?? const SizedBox(width: 40),
        ],
      ),
    );
  }
}

/// Goes to the previous page, or to [fallback] when there is none.
void goBack(BuildContext context, String fallback) {
  context.canPop() ? context.pop() : context.go(fallback);
}

/// The bolt icon and the name BuySmart.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 32});

  /// Width and height of the icon.
  final double size;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.orange,
            borderRadius: BorderRadius.circular(
              size >= 40 ? Radii.md : Radii.base,
            ),
          ),
          child: Icon(
            Symbols.bolt,
            size: size * 0.6,
            color: AppColors.onOrange,
          ),
        ),
        const SizedBox(width: Gap.sm),
        Flexible(child: Text('BuySmart', style: AppText.headlineMd)),
      ],
    );
  }
}

/// The bar with the four tabs.
class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.active});

  /// The highlighted tab, or null.
  final ShopTab? active;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLowest,
      shape: const Border(top: BorderSide(color: AppColors.outlineVariant)),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final tab in ShopTab.values)
              Expanded(child: _item(context, tab, tab == active)),
          ],
        ),
      ),
    );
  }

  /// Draws one tab.
  Widget _item(BuildContext context, ShopTab tab, bool selected) {
    final color = selected ? AppColors.orange : AppColors.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: () => context.go(tab.path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(tab.icon, size: 20, color: color),
              const SizedBox(height: Gap.xs),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelSm.tint(color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
