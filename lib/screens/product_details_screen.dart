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

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _image = 0;
  int _quantity = 1;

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
          images: product.gallery,
          selected: _image,
          productName: product.name,
          onSelected: (index) => setState(() => _image = index),
        ),
        const SizedBox(height: Gap.xl),
        Row(
          children: [
            Text(
              product.category.label,
              style: AppText.labelMd.tint(AppColors.orange),
            ),
            const SizedBox(width: Gap.sm),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: StockText(product, suffix: ' · Ships today'),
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
                  Text('${product.rating}', style: AppText.labelMd),
                  const SizedBox(width: Gap.xs),
                  Text(
                    '(${product.reviewCount} reviews)',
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
        _Specifications(product.specs),
        const SizedBox(height: Gap.xl),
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
                label: 'Add to Cart',
                leading: Symbols.shopping_bag,
                onPressed: () => _addToCart(shop, product),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.selected,
    required this.productName,
    required this.onSelected,
  });

  final List<String> images;
  final int selected;
  final String productName;
  final ValueChanged<int> onSelected;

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
                child: Image.asset(
                  images[selected],
                  key: ValueKey(selected),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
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
                            child: Image.asset(
                              images[i],
                              fit: BoxFit.cover,
                              cacheWidth: 300,
                              excludeFromSemantics: true,
                            ),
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

class _Specifications extends StatelessWidget {
  const _Specifications(this.specs);

  final Map<String, String> specs;

  @override
  Widget build(BuildContext context) {
    final entries = specs.entries.toList();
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
