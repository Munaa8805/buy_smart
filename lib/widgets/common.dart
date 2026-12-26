import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../format.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';

/// Tonal card with the standard hairline border.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.lg),
    this.radius = Radii.xl,
    this.color = AppColors.surfaceContainer,
    this.border = const BorderSide(color: AppColors.outlineVariant),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final BorderSide border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: border,
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

class ProductThumb extends StatelessWidget {
  const ProductThumb(
    this.asset, {
    super.key,
    required this.size,
    this.radius = Radii.md,
  });

  /// Uses the product id to find the bundled photo.
  // The path is interpolated, so this can't be const.
  // ignore: prefer_const_constructors_in_immutables
  ProductThumb.forId(
    String id, {
    super.key,
    required this.size,
    this.radius = Radii.md,
  }) : asset = 'assets/images/$id.jpg';

  final String asset;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
      ),
    );
  }
}

class StockText extends StatelessWidget {
  const StockText(this.product, {super.key, this.suffix = ''});

  final Product product;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${product.stockLabel}$suffix',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.monoSm.tint(
        product.isLowStock ? AppColors.warning : AppColors.success,
      ),
    );
  }
}

class RatingText extends StatelessWidget {
  const RatingText(this.rating, {super.key});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rated $rating out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.star, size: 14, color: AppColors.orange),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: AppText.labelSm.tint(AppColors.orange),
          ),
        ],
      ),
    );
  }
}

/// Current price, with the struck-through list price when there is a deal.
class PriceText extends StatelessWidget {
  const PriceText(this.product, {super.key, this.style, this.short = false});

  final Product product;
  final TextStyle? style;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final onSale = product.deal != null;
    final format = short && onSale ? formatMoneyShort : formatMoney;
    final base = style ?? AppText.monoMd;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: format(product.priceCents),
            style: onSale ? base.tint(AppColors.orange) : base,
          ),
          if (onSale) ...[
            TextSpan(text: short ? ' ' : '  ', style: AppText.bodySm),
            TextSpan(
              text: format(product.listPriceCents),
              semanticsLabel: 'was ${format(product.listPriceCents)}',
              style: AppText.monoSm.copyWith(
                color: AppColors.outline,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppColors.outline,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Outlined capsule for header counts and order states.
class InfoChip extends StatelessWidget {
  const InfoChip(
    this.label, {
    super.key,
    this.color = AppColors.orange,
    this.borderColor = AppColors.outlineVariant,
    this.mono = true,
  });

  InfoChip.status(OrderStatus status, {super.key})
    : label = status.label,
      color = status == OrderStatus.delivered
          ? AppColors.success
          : AppColors.orange,
      borderColor = status == OrderStatus.delivered
          ? AppColors.success
          : AppColors.orange,
      mono = false;

  final String label;
  final Color color;
  final Color borderColor;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: Gap.xs),
      decoration: ShapeDecoration(
        color: AppColors.surfaceHigh,
        shape: StadiumBorder(side: BorderSide(color: borderColor)),
      ),
      child: Text(
        label,
        style: (mono ? AppText.monoSm : AppText.labelSm).tint(color),
      ),
    );
  }
}

class SolidTag extends StatelessWidget {
  const SolidTag(this.label, {super.key, this.white = false});

  final String label;
  final bool white;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: Gap.xs),
      decoration: ShapeDecoration(
        color: white ? AppColors.white : AppColors.orange,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: AppText.monoSm.tint(
          white ? AppColors.onWhite : AppColors.onOrange,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.badge, this.action});

  final String title;
  final Widget? badge;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: Gap.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: AppText.headlineMd),
              ),
              ?badge,
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

/// Label on the left, amount on the right.
class AmountRow extends StatelessWidget {
  const AmountRow({
    super.key,
    required this.label,
    required this.amount,
    this.labelStyle,
    this.amountStyle,
    this.padding = const EdgeInsets.symmetric(vertical: Gap.xs),
  });

  final String label;
  final String amount;
  final TextStyle? labelStyle;
  final TextStyle? amountStyle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style:
                  labelStyle ?? AppText.bodyMd.tint(AppColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: Gap.sm),
          Text(
            amount,
            style: amountStyle ?? AppText.monoMd.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}

/// Subtotal, delivery, tax and total for the cart and checkout.
class TotalsBreakdown extends StatelessWidget {
  const TotalsBreakdown(
    this.totals, {
    super.key,
    this.compact = false,
    this.deliveryLabel = 'Delivery',
  });

  final CartTotals totals;
  final bool compact;
  final String deliveryLabel;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, int cents) => AmountRow(
      label: label,
      amount: formatMoney(cents),
      labelStyle: compact
          ? AppText.bodySm.tint(AppColors.onSurfaceVariant)
          : null,
      amountStyle: compact ? AppText.monoSm : null,
      padding: EdgeInsets.symmetric(vertical: compact ? 2 : Gap.xs),
    );

    return Column(
      children: [
        row('Subtotal', totals.subtotal),
        row(deliveryLabel, totals.delivery),
        row('Estimated Tax (${CartTotals.taxPercent}%)', totals.tax),
        const HairLine(),
        AmountRow(
          label: 'Total',
          amount: formatMoney(totals.total),
          labelStyle: AppText.titleLg,
          amountStyle: AppText.monoLg.tint(AppColors.orange),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

class HairLine extends StatelessWidget {
  const HairLine({super.key, this.space = Gap.md});

  final double space;

  @override
  Widget build(BuildContext context) => Divider(
    height: space * 2 + 1,
    thickness: 1,
    color: AppColors.outlineVariant,
  );
}

/// A product row in order history and shipment lists.
class OrderLineTile extends StatelessWidget {
  const OrderLineTile(this.line, {super.key, this.onTap});

  final OrderLine line;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final each = line.quantity > 1
        ? ' (${formatMoney(line.unitCents)} ea)'
        : '';
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          ProductThumb.forId(line.productId, size: 56),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: AppText.titleMd),
                const SizedBox(height: Gap.xs),
                Text(
                  '${line.variant} · Qty ${line.quantity}$each',
                  style: AppText.bodySm.tint(AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          Text(formatMoney(line.totalCents), style: AppText.monoMd),
        ],
      ),
    );
  }
}

/// Icon, message and one action for screens with nothing to list.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, size: 36, color: AppColors.orange),
          const SizedBox(height: Gap.md),
          Text(title, textAlign: TextAlign.center, style: AppText.headlineMd),
          const SizedBox(height: Gap.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
          ),
          if (action != null) ...[const SizedBox(height: Gap.lg), action!],
        ],
      ),
    );
  }
}

void showMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        persist: false,
        duration: const Duration(seconds: 3),
      ),
    );
}
