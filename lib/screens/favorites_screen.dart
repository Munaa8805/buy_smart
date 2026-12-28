import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

/// The Favorites tab: every saved product.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<ShopModel>().favorites;
    return ShopPage.column(
      tab: ShopTab.favorites,
      header: TitleHeader(
        title: 'Favorite Products',
        fallback: '/home',
        trailing: InfoChip('${favorites.length} saved'),
      ),
      children: [
        if (favorites.isEmpty)
          EmptyState(
            icon: Symbols.favorite,
            title: 'No Saved Favorites',
            message: 'Tap the heart icon on any product details page to save it here.',
            action: PillButton(
              label: 'Browse Products',
              onPressed: () => context.go('/products'),
            ),
          ),
        for (final product in favorites)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: _FavoriteTile(product),
          ),
      ],
    );
  }
}

/// One favorite, with buttons to remove it or add it to the cart.
class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile(this.product);

  /// The product to show.
  final Product product;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.read<ShopModel>();

    return SurfaceCard(
      radius: Radii.lg,
      padding: const EdgeInsets.all(Gap.md),
      onTap: () => context.push('/product/${product.id}'),
      child: Row(
        children: [
          ProductThumb(product.image, size: 80, radius: Radii.lg),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(product.name, style: AppText.titleMd)),
                    CircleIconButton(
                      icon: Symbols.favorite,
                      label: 'Remove from favorites',
                      color: AppColors.orange,
                      filled: true,
                      size: 32,
                      bordered: false,
                      onPressed: () {
                        shop.toggleFavorite(product);
                        showMessage(
                          context,
                          'Removed ${product.name}',
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () => shop.toggleFavorite(product),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Wrap(
                  spacing: Gap.sm,
                  children: [StockText(product), RatingText(product)],
                ),
                const SizedBox(height: Gap.xs),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: PriceText(product),
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    SmallPill(
                      label: product.isSoldOut ? 'Sold Out' : 'Add to Cart',
                      onPressed: product.isSoldOut
                          ? null
                          : () {
                              final added = shop.addToCart(product);
                              showMessage(
                                context,
                                added > 0
                                    ? 'Added to cart'
                                    : 'Your cart already has the most you can order '
                                          '(${product.maxQuantity})',
                                action: SnackBarAction(
                                  label: 'View Cart',
                                  onPressed: () => context.push('/cart'),
                                ),
                              );
                            },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
