import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'common.dart';

class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key});

  final Product product;

  /// Height of everything below the square photo.
  static double detailsHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return 48 + scaler.scale(20) + scaler.scale(16) + scaler.scale(18);
  }

  @override
  Widget build(BuildContext context) {
    void open() => context.push('/product/${product.id}');
    final deal = product.deal;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      radius: Radii.lg,
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  product.image,
                  fit: BoxFit.cover,
                  cacheWidth: 600,
                  excludeFromSemantics: true,
                ),
                if (deal != null || product.isNew)
                  Positioned(
                    top: Gap.sm,
                    left: Gap.sm,
                    child: deal != null
                        ? SolidTag('-${deal.percentOff}%')
                        : const SolidTag('NEW', white: true),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: detailsHeight(context),
            child: Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMd,
                  ),
                  Row(
                    children: [
                      Expanded(child: StockText(product)),
                      RatingText(product.rating),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: PriceText(product, short: true),
                        ),
                      ),
                      const SizedBox(width: Gap.xs),
                      _BuyPill(onPressed: open),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shorter than [SmallPill]; the whole card is the real tap target.
class _BuyPill extends StatelessWidget {
  const _BuyPill({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.orange,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 4),
          child: Text('Buy', style: AppText.labelSm.tint(AppColors.onOrange)),
        ),
      ),
    );
  }
}

/// Two columns on phones, more on wider screens.
class ProductGrid extends StatelessWidget {
  const ProductGrid(this.products, {super.key});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = (width / 220).ceil().clamp(2, 5);
        final cell = (width - Gap.md * (columns - 1)) / columns;
        return SliverGrid.builder(
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: Gap.md,
            mainAxisSpacing: Gap.md,
            mainAxisExtent: cell + ProductCard.detailsHeight(context),
          ),
          itemBuilder: (_, index) => ProductCard(products[index]),
        );
      },
    );
  }
}
