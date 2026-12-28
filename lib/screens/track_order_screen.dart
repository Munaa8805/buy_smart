import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../models/order.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

/// Delivery progress for one order.
class TrackOrderScreen extends StatelessWidget {
  const TrackOrderScreen({super.key, required this.orderId});

  /// Number of the order to show.
  final String orderId;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final order = shop.orderById(orderId);
    if (order == null) {
      return ShopPage.column(
        tab: ShopTab.profile,
        header: const TitleHeader(title: 'Track Order', fallback: '/orders'),
        children: [
          EmptyState(
            icon: Symbols.local_shipping,
            title: 'Order Not Found',
            message: 'This order isn’t on your account.',
          ),
        ],
      );
    }

    final muted = AppColors.onSurfaceVariant;
    return ShopPage.column(
      tab: ShopTab.profile,
      header: TitleHeader(
        title: 'Track Order',
        fallback: '/orders',
        trailing: InfoChip('#${order.number}'),
      ),
      children: [
        _Summary(order, paidWith: shop.paidWith(order)),
        const SizedBox(height: Gap.lg),
        _Timeline(order),
        const SizedBox(height: Gap.lg),
        SurfaceCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(Radii.base),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: const Icon(
                  Symbols.location_on,
                  size: 20,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery Address', style: AppText.titleMd),
                    const SizedBox(height: Gap.xs),
                    Text(
                      '${order.address.recipient} · ${order.address.singleLine}',
                      style: AppText.bodySm.tint(muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Items in Shipment', style: AppText.titleLg),
                  ),
                  Text(
                    countLabel(order.itemCount, 'item'),
                    style: AppText.monoSm.tint(muted),
                  ),
                ],
              ),
              const HairLine(),
              for (final (index, line) in order.lines.indexed) ...[
                if (index > 0) const SizedBox(height: Gap.md),
                OrderLineTile(
                  line,
                  onTap: () => context.push('/product/${line.productId}'),
                ),
              ],
              const HairLine(),
              AmountRow(
                label: 'Items Total',
                amount: formatMoney(order.totalCents),
                labelStyle: AppText.bodySm.tint(muted),
                amountStyle: AppText.monoLg.copyWith(
                  fontSize: 18,
                  color: AppColors.orange,
                ),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Status, progress bar and order number.
class _Summary extends StatefulWidget {
  const _Summary(this.order, {required this.paidWith});

  /// The order to show.
  final Order order;

  /// Label of the card used, or null when it isn't known.
  final String? paidWith;

  /// Creates the state that holds this widget's changing data.
  @override
  State<_Summary> createState() => _SummaryState();
}

/// Remembers whether the order number was just copied.
class _SummaryState extends State<_Summary> {
  /// True for a moment after copying, to show "Copied".
  bool _copied = false;

  /// Changes the button back to "Copy ID".
  Timer? _reset;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  /// Copies the full order number.
  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.order.id));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1800), () {
      setState(() => _copied = false);
    });
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final cancelled = order.status == OrderStatus.cancelled;
    // How many parts of the progress bar are complete.
    final stage = _path.indexOf(order.status) + 1;
    final muted = AppColors.onSurfaceVariant;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(switch (order.status) {
                      OrderStatus.pending => 'Placed',
                      OrderStatus.confirmed => 'Confirmed',
                      OrderStatus.inTransit => 'Shipped',
                      OrderStatus.delivered => 'Delivered',
                      OrderStatus.cancelled => 'Order Cancelled',
                    }, style: AppText.bodySm.tint(muted)),
                    const SizedBox(height: Gap.xs),
                    Text(
                      cancelled
                          ? 'Refund initiated'
                          : formatDate(order.updatedAt),
                      style: AppText.headlineMd,
                    ),
                  ],
                ),
              ),
              InfoChip.status(order.status),
            ],
          ),
          if (!cancelled) ...[
            const SizedBox(height: Gap.md),
            Semantics(
              label: 'Shipment stage $stage of ${_path.length}',
              child: Row(
                spacing: Gap.xs,
                children: [
                  for (var i = 0; i < _path.length; i++)
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: ShapeDecoration(
                          color: i < stage
                              ? AppColors.orange
                              : AppColors.surfaceHighest,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const HairLine(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.paidWith == null
                          ? 'Order Number'
                          : 'Paid with ${widget.paidWith}',
                      style: AppText.bodySm.tint(muted),
                    ),
                    Text('#${order.number}', style: AppText.monoSm),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _copy,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.onSurface,
                  backgroundColor: AppColors.surfaceHigh,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: Gap.md),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: AppText.labelSm,
                ),
                icon: Icon(
                  _copied ? Symbols.check : Symbols.content_copy,
                  size: 14,
                ),
                label: Text(_copied ? 'Copied' : 'Copy ID'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The steps of an order that isn't cancelled, first to last.
const _path = [
  OrderStatus.pending,
  OrderStatus.confirmed,
  OrderStatus.inTransit,
  OrderStatus.delivered,
];

/// The delivery steps, newest first. The server keeps two times: when the
/// order was placed and when its status last changed.
class _Timeline extends StatelessWidget {
  const _Timeline(this.order);

  /// The order to show.
  final Order order;

  /// The icon, title and explanation of a step.
  static (IconData, String, String) _describe(OrderStatus status) =>
      switch (status) {
        OrderStatus.pending => (
          Symbols.check_circle,
          'Order Placed',
          'We’ve received your order',
        ),
        OrderStatus.confirmed => (
          Symbols.inventory_2,
          'Confirmed',
          'The store is packing your items',
        ),
        OrderStatus.inTransit => (
          Symbols.local_shipping,
          'Shipped',
          'On its way to you',
        ),
        OrderStatus.delivered => (
          Symbols.home,
          'Delivered',
          'At your delivery address',
        ),
        OrderStatus.cancelled => (
          Symbols.close,
          'Order Cancelled',
          'Your payment is being refunded',
        ),
      };

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final cancelled = order.status == OrderStatus.cancelled;
    // A cancelled order only has its start and its end.
    final steps = cancelled
        ? const [OrderStatus.pending, OrderStatus.cancelled]
        : _path;
    final current = steps.indexOf(order.status);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Shipment Progress', style: AppText.titleLg),
          const SizedBox(height: Gap.md),
          for (var i = steps.length - 1; i >= 0; i--)
            if (_describe(steps[i]) case (
              final icon,
              final title,
              final detail,
            ))
              _TimelineStep(
                icon: icon,
                title: title,
                detail: detail,
                time: i == 0
                    ? formatDateTime(order.placedAt)
                    : i == current
                    ? formatDateTime(order.updatedAt)
                    : null,
                style: i > current
                    ? _StepStyle.pending
                    : i == 0 || steps[i] == OrderStatus.delivered
                    ? _StepStyle.confirmed
                    : i < current || cancelled
                    ? _StepStyle.done
                    : _StepStyle.current,
                highlightTime: i > 0 && i == current && order.isActive,
                isLast: i == 0,
              ),
        ],
      ),
    );
  }
}

/// How a step looks: still to come, happening now, finished, or confirmed.
enum _StepStyle { pending, current, done, confirmed }

/// One delivery step with its icon and connecting line.
class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.icon,
    required this.title,
    required this.detail,
    required this.style,
    required this.isLast,
    this.time,
    this.highlightTime = false,
  });

  /// The step's icon.
  final IconData icon;

  /// What happened.
  final String title;

  /// Where it happened, or other details.
  final String detail;

  /// When it happened, or null for a future step.
  final String? time;

  /// How the step looks.
  final _StepStyle style;

  /// Whether this is the bottom step, which has no line below it.
  final bool isLast;

  /// Shows the time in orange.
  final bool highlightTime;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final muted = AppColors.onSurfaceVariant;
    // Colours of the circle, its outline and the icon.
    final (fill, line, iconColor) = switch (style) {
      _StepStyle.pending => (
        AppColors.surfaceHigh,
        AppColors.outlineVariant,
        muted,
      ),
      _StepStyle.current => (
        AppColors.orange,
        AppColors.orange,
        AppColors.onOrange,
      ),
      _StepStyle.done => (
        AppColors.surfaceHigh,
        AppColors.orange,
        AppColors.orange,
      ),
      _StepStyle.confirmed => (
        AppColors.surfaceHigh,
        AppColors.success,
        AppColors.success,
      ),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: line),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: Gap.xs),
                    color: style == _StepStyle.pending
                        ? AppColors.outlineVariant
                        : AppColors.outline,
                  ),
                ),
            ],
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : Gap.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.titleMd.tint(
                      style == _StepStyle.pending ? muted : AppColors.white,
                    ),
                  ),
                  const SizedBox(height: Gap.xs),
                  Text(detail, style: AppText.bodySm.tint(muted)),
                  if (time != null) ...[
                    const SizedBox(height: Gap.xs),
                    Text(
                      time!,
                      style: AppText.monoSm.tint(
                        highlightTime ? AppColors.orange : muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
