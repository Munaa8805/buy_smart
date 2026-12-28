import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../format.dart';
import '../models/account.dart';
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

  /// Content of the card.
  final Widget child;

  /// Space around the content.
  final EdgeInsets padding;

  /// Roundness of the corners.
  final double radius;

  /// Background colour.
  final Color color;

  /// The outline.
  final BorderSide border;

  /// Runs on a tap; null means the card isn't tappable.
  final VoidCallback? onTap;

  /// Draws this widget.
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

/// A product photo, from the web or built into the app.
class ProductImage extends StatelessWidget {
  const ProductImage(
    this.source, {
    super.key,
    required this.size,
    this.semanticLabel,
  });

  /// Web address, or path of a built-in photo.
  final String source;

  /// Widest size on screen; decides how large the photo is kept in memory.
  final double size;

  /// Read by screen readers; null when the name is written next to the photo.
  final String? semanticLabel;

  /// Shown when there is no photo or it can't be loaded.
  static const _missing = Center(
    child: Icon(Symbols.image, color: AppColors.outline),
  );

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return _missing;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final ImageProvider photo = source.startsWith('http')
        ? NetworkImage(source)
        : AssetImage(source);
    return Image(
      image: ResizeImage(photo, width: pixels, policy: ResizeImagePolicy.fit),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      errorBuilder: (_, _, _) => _missing,
      frameBuilder: (_, child, frame, wasLoaded) => wasLoaded
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: Motion.surfaceEnter,
              child: child,
            ),
    );
  }
}

/// Square product photo with rounded corners.
class ProductThumb extends StatelessWidget {
  const ProductThumb(
    this.source, {
    super.key,
    required this.size,
    this.radius = Radii.md,
  });

  /// Web address or path of the photo.
  final String source;

  /// Width and height.
  final double size;

  /// Roundness of the corners.
  final double radius;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      // The background shows behind photos with a transparent background.
      child: ColoredBox(
        color: AppColors.surfaceHigh,
        child: SizedBox.square(
          dimension: size,
          child: ProductImage(source, size: size),
        ),
      ),
    );
  }
}

/// Stock text: green normally, yellow when low, red when sold out.
class StockText extends StatelessWidget {
  const StockText(this.product, {super.key, this.suffix = ''});

  /// The product whose stock is shown.
  final Product product;

  /// Extra words added at the end.
  final String suffix;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Text(
      '${product.stockLabel}$suffix',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.monoSm.tint(
        product.isSoldOut
            ? AppColors.error
            : product.isLowStock
            ? AppColors.warning
            : AppColors.success,
      ),
    );
  }
}

/// A star and the score, or nothing before the first review.
class RatingText extends StatelessWidget {
  const RatingText(this.product, {super.key});

  /// The product whose score is shown.
  final Product product;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    if (product.reviewCount == 0) return const SizedBox.shrink();
    final rating = product.rating.toStringAsFixed(1);
    return Semantics(
      label: 'Rated $rating out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.star, size: 14, color: AppColors.orange),
          const SizedBox(width: 2),
          Text(rating, style: AppText.labelSm.tint(AppColors.orange)),
        ],
      ),
    );
  }
}

/// Current price, with the struck-through list price when there is a deal.
class PriceText extends StatelessWidget {
  const PriceText(this.product, {super.key, this.style, this.short = false});

  /// The product whose price is shown.
  final Product product;

  /// Text style of the current price.
  final TextStyle? style;

  /// Drops `.00` during a deal, to save space.
  final bool short;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Whether there is an old price to cross out.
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

  /// Shows an order's status: orange until it arrives, green when delivered
  /// and grey when cancelled.
  InfoChip.status(OrderStatus status, {super.key})
    : label = status.label,
      color = switch (status) {
        OrderStatus.delivered => AppColors.success,
        OrderStatus.cancelled => AppColors.onSurfaceVariant,
        _ => AppColors.orange,
      },
      borderColor = switch (status) {
        OrderStatus.delivered => AppColors.success,
        OrderStatus.cancelled => AppColors.outline,
        _ => AppColors.orange,
      },
      mono = false;

  /// Text on the chip.
  final String label;

  /// Text colour.
  final Color color;

  /// Outline colour.
  final Color borderColor;

  /// Whether to use the number font.
  final bool mono;

  /// Draws this widget.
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

/// Small filled label, such as `NEW` or `-20%`.
class SolidTag extends StatelessWidget {
  const SolidTag(this.label, {super.key, this.white = false});

  /// Text on the tag.
  final String label;

  /// White instead of orange.
  final bool white;

  /// Draws this widget.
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

/// Section title with an optional badge and link.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.badge, this.action});

  /// The section's title.
  final String title;

  /// Small widget after the title.
  final Widget? badge;

  /// Link at the right side.
  final Widget? action;

  /// Draws this widget.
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

  /// Text on the left.
  final String label;

  /// Text on the right.
  final String amount;

  /// Replaces the normal label style.
  final TextStyle? labelStyle;

  /// Replaces the normal amount style.
  final TextStyle? amountStyle;

  /// Space around the row.
  final EdgeInsets padding;

  /// Draws this widget.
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

  /// The bill to show.
  final CartTotals totals;

  /// Uses smaller text.
  final bool compact;

  /// Name of the delivery row.
  final String deliveryLabel;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Draws one line of the bill.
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

/// Thin divider line.
class HairLine extends StatelessWidget {
  const HairLine({super.key, this.space = Gap.md});

  /// Gap above and below the line.
  final double space;

  /// Draws this widget.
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

  /// The purchased product to show.
  final OrderLine line;

  /// Runs on a tap.
  final VoidCallback? onTap;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Unit price, shown only when there is more than one.
    final each = line.quantity > 1
        ? ' (${formatMoney(line.unitCents)} ea)'
        : '';
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          ProductThumb(line.image, size: 56),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: AppText.titleMd),
                const SizedBox(height: Gap.xs),
                Text(
                  'Qty ${line.quantity}$each',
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

/// Round profile photo, or the first letter of the name.
class UserAvatar extends StatelessWidget {
  const UserAvatar(this.user, {super.key, required this.size});

  /// The shopper to show.
  final AppUser user;

  /// Width and height.
  final double size;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.surfaceHigh,
        shape: BoxShape.circle,
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.orange, width: 2),
      ),
      // The only photo is the sample one, which belongs to the Pro demo user.
      child: user.isPro
          ? Image.asset(
              'assets/images/avatar.jpg',
              fit: BoxFit.cover,
              cacheWidth: 200,
              excludeFromSemantics: true,
            )
          : Text(
              user.name.characters.firstOrNull ?? '?',
              style: AppText.headlineLg.tint(AppColors.orange),
            ),
    );
  }
}

/// Green box saying that something was saved.
class SuccessBanner extends StatelessWidget {
  const SuccessBanner(this.message, {super.key, this.title});

  /// Bold first line, if any.
  final String? title;

  /// What was saved.
  final String message;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: SurfaceCard(
        radius: Radii.lg,
        padding: const EdgeInsets.all(Gap.md),
        color: AppColors.surfaceHigh,
        border: const BorderSide(color: AppColors.success),
        child: Row(
          children: [
            const Icon(
              Symbols.check_circle,
              size: 20,
              color: AppColors.success,
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) Text(title!, style: AppText.titleMd),
                  Text(
                    message,
                    style: title == null
                        ? AppText.bodyMd
                        : AppText.bodySm.tint(AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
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

  /// Icon at the top.
  final IconData icon;

  /// Short heading.
  final String title;

  /// What to do next.
  final String message;

  /// Button below the message.
  final Widget? action;

  /// Draws this widget.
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

/// Scrolls until the widget at [target] is visible, once it has been drawn.
void scrollIntoView(GlobalKey target) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = target.currentContext;
    if (context == null || !context.mounted) return;
    Scrollable.ensureVisible(
      context,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Motion.surfaceEnter,
      curve: Motion.enterCurve,
    );
  });
}

/// Shows [message] at the bottom of the screen for 3 seconds.
void showMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(messageBar(message, action: action));
}

/// The bar used for all short messages.
SnackBar messageBar(String message, {SnackBarAction? action}) => SnackBar(
  content: Text(message),
  action: action,
  persist: false,
  duration: const Duration(seconds: 3),
);
