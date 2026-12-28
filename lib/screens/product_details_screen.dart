import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../models/product.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

/// One product: photos, price, description and Add to Cart.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  /// Id of the product to show.
  final String productId;

  /// Creates the state that holds this widget's changing data.
  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

/// Remembers the chosen photo and quantity.
class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  /// Index of the photo showing.
  int _image = 0;

  /// Units to add to the cart.
  int _quantity = 1;

  /// Saves or removes the favorite and shows a message.
  void _toggleFavorite(ShopModel shop, Product product) {
    final saved = shop.toggleFavorite(product);
    showMessage(
      context,
      saved ? 'Saved to Favorite Products' : 'Removed from Favorite Products',
      action: saved
          ? SnackBarAction(
              label: 'View Favorites',
              onPressed: () => context.go('/favorites'),
            )
          : null,
    );
  }

  /// Adds to the cart and says so if the limit was reached.
  void _addToCart(ShopModel shop, Product product) {
    final added = shop.addToCart(product, _quantity);
    showMessage(
      context,
      switch (added) {
        0 =>
          'Your cart already has the most you can order (${product.maxQuantity})',
        _ when added < _quantity =>
          'Added $added. The limit is ${product.maxQuantity} per order',
        _ => 'Added to cart',
      },
      action: SnackBarAction(
        label: 'View Cart',
        onPressed: () => context.push('/cart'),
      ),
    );
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final product = shop.productById(widget.productId);

    if (product == null) {
      return ShopPage.column(
        tab: ShopTab.products,
        header: const TitleHeader(
          title: 'Product Details',
          fallback: '/products',
        ),
        children: [
          EmptyState(
            icon: Symbols.search_off,
            title: 'Product Not Found',
            message: 'It may have been removed from the store.',
            action: PillButton(
              label: 'Browse Products',
              onPressed: () => context.go('/products'),
            ),
          ),
        ],
      );
    }

    final favorite = shop.isFavorite(product);
    final muted = AppColors.onSurfaceVariant;

    return ShopPage.column(
      tab: ShopTab.products,
      header: TitleHeader(
        title: 'Product Details',
        fallback: '/products',
        trailing: CircleIconButton(
          icon: Symbols.favorite,
          filled: favorite,
          color: AppColors.orange,
          label: favorite ? 'Remove from favorites' : 'Save product',
          onPressed: () => _toggleFavorite(shop, product),
        ),
      ),
      children: [
        _Gallery(
          images: product.images,
          selected: _image,
          productName: product.name,
          onSelected: (index) => setState(() => _image = index),
        ),
        const SizedBox(height: Gap.xl),
        Row(
          children: [
            Text(
              product.category,
              style: AppText.labelMd.tint(AppColors.orange),
            ),
            const SizedBox(width: Gap.sm),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: StockText(
                  product,
                  suffix: product.shipsToday && !product.isSoldOut
                      ? ' · Ships today'
                      : '',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Semantics(
          header: true,
          child: Text(product.name, style: AppText.headlineLg),
        ),
        const SizedBox(height: Gap.sm),
        Row(
          children: [
            Expanded(child: PriceText(product, style: AppText.monoLg)),
            const SizedBox(width: Gap.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.md,
                vertical: Gap.xs,
              ),
              decoration: const ShapeDecoration(
                color: AppColors.surfaceContainer,
                shape: StadiumBorder(
                  side: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Symbols.star, size: 14, color: AppColors.orange),
                  const SizedBox(width: Gap.xs),
                  if (product.reviewCount > 0) ...[
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: AppText.labelMd,
                    ),
                    const SizedBox(width: Gap.xs),
                  ],
                  Text(
                    product.reviewCount > 0
                        ? '(${countLabel(product.reviewCount, 'review')})'
                        : 'No reviews yet',
                    style: AppText.bodySm.tint(muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        Text('Overview', style: AppText.titleLg),
        const SizedBox(height: Gap.sm),
        Text(product.overview, style: AppText.bodyMd.tint(muted)),
        const SizedBox(height: Gap.xl),
        if (product.specs.isNotEmpty) ...[
          _Specifications(product.specs),
          const SizedBox(height: Gap.xl),
        ],
        Row(
          children: [
            QuantityStepper(
              quantity: _quantity,
              max: product.maxQuantity,
              height: 44,
              onChanged: (value) => setState(() => _quantity = value),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: PillButton(
                label: product.isSoldOut ? 'Sold Out' : 'Add to Cart',
                leading: Symbols.shopping_bag,
                onPressed: product.isSoldOut
                    ? null
                    : () => _addToCart(shop, product),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A large photo with small photos below to choose from.
class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.selected,
    required this.productName,
    required this.onSelected,
  });

  /// Web addresses of the photos.
  final List<String> images;

  /// Index of the large photo.
  final int selected;

  /// Read by screen readers for the large photo.
  final String productName;

  /// Receives the index of the tapped photo.
  final ValueChanged<int> onSelected;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AspectRatio(
            aspectRatio: 1,
            child: SurfaceCard(
              padding: EdgeInsets.zero,
              child: AnimatedSwitcher(
                duration: Motion.surfaceEnter,
                child: ProductImage(
                  images.isEmpty ? '' : images[selected],
                  key: ValueKey(selected),
                  size: 480,
                  semanticLabel: productName,
                ),
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: Gap.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Row(
              spacing: Gap.sm,
              children: [
                for (var i = 0; i < images.length; i++)
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Semantics(
                        button: true,
                        selected: i == selected,
                        label: 'Photo ${i + 1} of ${images.length}',
                        child: GestureDetector(
                          onTap: () => onSelected(i),
                          child: AnimatedContainer(
                            duration: Motion.stateChange,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(Radii.md),
                            ),
                            foregroundDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(Radii.md),
                              border: Border.all(
                                width: i == selected ? 2 : 1,
                                color: i == selected
                                    ? AppColors.orange
                                    : AppColors.outlineVariant,
                              ),
                            ),
                            child: ProductImage(images[i], size: 120),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The product's details in two columns.
class _Specifications extends StatelessWidget {
  const _Specifications(this.specs);

  /// Names and values to show.
  final Map<String, String> specs;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final entries = specs.entries.toList();
    // Draws one name and its value.
    Widget cell(MapEntry<String, String> spec) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            spec.key,
            style: AppText.bodySm.tint(AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: Gap.xs),
          Text(spec.value, style: AppText.monoSm),
        ],
      ),
    );

    return SurfaceCard(
      radius: Radii.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Specifications', style: AppText.titleMd),
          for (var i = 0; i < entries.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  cell(entries[i]),
                  if (i + 1 < entries.length)
                    cell(entries[i + 1])
                  else
                    const Spacer(),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
