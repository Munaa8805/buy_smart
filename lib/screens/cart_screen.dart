import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

/// The shopping cart: products, quantities and the bill.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final lines = shop.cartLines;
    final totals = CartTotals.of(lines);

    return ShopPage.column(
      header: TitleHeader(
        title: 'Shopping Cart',
        fallback: '/products',
        trailing: InfoChip(countLabel(shop.cartCount, 'item')),
      ),
      children: [
        if (lines.isEmpty)
          EmptyState(
            icon: Symbols.shopping_bag,
            title: 'Your Cart Is Empty',
            message: 'Items you add will show up here.',
            action: PillButton(
              label: 'Browse Products',
              onPressed: () => context.go('/products'),
            ),
          )
        else ...[
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _CartTile(line),
            ),
          const SizedBox(height: Gap.md),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Order Summary', style: AppText.headlineMd),
                const SizedBox(height: Gap.sm),
                TotalsBreakdown(totals),
                const SizedBox(height: Gap.lg),
                PillButton(
                  label: 'Place Order · ${formatMoney(totals.total)}',
                  trailing: Symbols.arrow_forward,
                  onPressed: () => context.push('/checkout'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One product in the cart.
class _CartTile extends StatelessWidget {
  const _CartTile(this.line);

  /// The cart row to show.
  final CartLine line;

  /// Sets a new quantity. At zero the row is removed, with an Undo button.
  void _change(BuildContext context, int quantity) {
    final shop = context.read<ShopModel>();
    shop.setQuantity(line.product, quantity);
    if (quantity > 0) return;
    showMessage(
      context,
      'Removed ${line.product.name}',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => shop.setQuantity(line.product, line.quantity),
      ),
    );
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final product = line.product;
    // Opens the product's page.
    void open() => context.push('/product/${product.id}');

    return SurfaceCard(
      radius: Radii.lg,
      padding: const EdgeInsets.all(Gap.md),
      child: Row(
        children: [
          InkWell(onTap: open, child: ProductThumb(product.image, size: 80)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: open,
                        child: Text(product.name, style: AppText.titleMd),
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    Text(formatMoney(line.totalCents), style: AppText.monoMd),
                  ],
                ),
                const SizedBox(height: Gap.xs),
                Text(
                  '${formatMoney(product.priceCents)} each',
                  style: AppText.monoSm.tint(AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: Gap.sm),
                Row(
                  children: [
                    QuantityStepper(
                      quantity: line.quantity,
                      min: 0,
                      max: product.maxQuantity,
                      onChanged: (value) => _change(context, value),
                    ),
                    const SizedBox(width: Gap.sm),
                    Expanded(
                      child: Text(
                        product.isLowStock ? product.stockLabel : 'In stock',
                        textAlign: TextAlign.end,
                        style: AppText.monoSm.tint(
                          product.isLowStock
                              ? AppColors.warning
                              : AppColors.success,
                        ),
                      ),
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
