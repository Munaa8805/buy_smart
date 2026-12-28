import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../data/api_client.dart';
import '../format.dart';
import '../models/order.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

/// Every order, with filters by status.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  /// Creates the state that holds this widget's changing data.
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

/// Remembers the chosen filter.
class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  /// The status to show; null shows every order.
  OrderStatus? _filter;

  /// Gets the newest status of each order.
  @override
  void initState() {
    super.initState();
    unawaited(context.read<ShopModel>().refreshAccount());
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final orders = shop.orders;
    // Orders left after filtering.
    final visible = [
      for (final order in orders)
        if (_filter == null || order.status == _filter) order,
    ];

    return ShopPage(
      tab: ShopTab.profile,
      header: TitleHeader(
        title: 'Order History',
        fallback: '/profile',
        trailing: InfoChip(countLabel(orders.length, 'order')),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(Gap.lg),
            child: Row(
              spacing: Gap.sm,
              children: [
                for (final status in [
                  null,
                  // The others only take up space once they have orders.
                  for (final status in OrderStatus.values)
                    if (status == OrderStatus.inTransit ||
                        status == OrderStatus.delivered ||
                        shop.countOrders(status) > 0)
                      status,
                ])
                  FilterPill(
                    label: status == null
                        ? 'All (${orders.length})'
                        : '${status.label} (${shop.countOrders(status)})',
                    selected: status == _filter,
                    onPressed: () => setState(() => _filter = status),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
          sliver: visible.isEmpty
              ? SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Symbols.receipt_long,
                    title: 'No Orders Here',
                    message: 'Orders you place will show up on this page.',
                    action: PillButton(
                      label: 'Browse Products',
                      onPressed: () => context.go('/products'),
                    ),
                  ),
                )
              : SliverList.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
                  itemBuilder: (_, index) => _OrderCard(visible[index]),
                ),
        ),
      ],
    );
  }
}

/// One order: products, total, and buttons to cancel, track or buy again.
class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  /// The order to show.
  final Order order;

  /// Puts the order's products back in the cart and opens it.
  void _buyAgain(BuildContext context) {
    final added = context.read<ShopModel>().buyAgain(order);
    if (added < order.itemCount) {
      showMessage(
        context,
        'Some items are sold out, unavailable or at their limit',
      );
    }
    context.push('/cart');
  }

  /// Opens the sheet that confirms the cancellation.
  void _cancel(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Dragging would close the sheet even while the refund is running.
    enableDrag: false,
    showDragHandle: false,
    builder: (_) => _CancelSheet(order),
  );

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final delivered = order.status == OrderStatus.delivered;
    final cancelled = order.status == OrderStatus.cancelled;
    final muted = AppColors.onSurfaceVariant;
    final totalStyle = AppText.monoLg.copyWith(fontSize: 18);
    final items = countLabel(order.itemCount, 'item');
    final summary = switch (order.status) {
      OrderStatus.delivered =>
        'Delivered ${formatDate(order.updatedAt)} · $items',
      OrderStatus.cancelled => 'Cancelled · Refund initiated',
      _ => 'Placed ${formatDate(order.placedAt)} · $items',
    };

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ORDER #${order.number}', style: AppText.monoSm),
                    Text(summary, style: AppText.bodySm.tint(muted)),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              InfoChip.status(order.status),
            ],
          ),
          const HairLine(),
          for (final line in order.lines) ...[
            OrderLineTile(
              line,
              onTap: () => context.push('/product/${line.productId}'),
            ),
            const HairLine(),
          ],
          if (delivered)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Items Total', style: AppText.bodySm.tint(muted)),
                      Text(formatMoney(order.totalCents), style: totalStyle),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.sm),
                SmallPill(
                  label: 'Buy Again',
                  style: SmallPillStyle.white,
                  onPressed: () => _buyAgain(context),
                ),
              ],
            )
          else ...[
            AmountRow(
              label: 'Items Total',
              amount: formatMoney(order.totalCents),
              labelStyle: AppText.bodySm.tint(muted),
              amountStyle: totalStyle.tint(AppColors.orange),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.sm,
              children: [
                // Orders on their way can't be stopped any more.
                if (order.canCancel)
                  Expanded(
                    child: SmallPill(
                      label: 'Cancel Order',
                      leading: Symbols.close,
                      style: SmallPillStyle.quiet,
                      onPressed: () => _cancel(context),
                    ),
                  )
                else if (cancelled)
                  const Expanded(
                    child: SmallPill(label: 'Cancelled', onPressed: null),
                  ),
                Expanded(
                  child: SmallPill(
                    label: 'Track Order',
                    style: SmallPillStyle.outlined,
                    onPressed: () => context.push('/track/${order.id}'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Asks before cancelling an order, because it can't be undone.
class _CancelSheet extends StatefulWidget {
  const _CancelSheet(this.order);

  /// The order to cancel.
  final Order order;

  /// Creates the state that holds this widget's changing data.
  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

/// Remembers whether the refund is running.
class _CancelSheetState extends State<_CancelSheet> {
  /// True while cancelling; prevents double taps and closing the sheet.
  bool _busy = false;

  /// Cancels the order, then closes the sheet.
  Future<void> _confirm() async {
    setState(() => _busy = true);
    var message = 'Order #${widget.order.number} cancelled. Refund initiated.';
    try {
      await context.read<ShopModel>().cancelOrder(widget.order);
    } on Exception catch (error) {
      message = errorMessage(error, 'Couldn’t cancel the order. Try again.');
    }
    if (!mounted) return;
    showMessage(context, message);
    Navigator.pop(context);
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return PopScope(
      canPop: !_busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.xl, Gap.lg, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Cancel This Order?', style: AppText.headlineMd),
            const SizedBox(height: Gap.xs),
            Text(
              'Order #${order.number} won’t be shipped and your payment will '
              'be refunded. This can’t be undone.',
              style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: Gap.xl),
            PillButton(
              label: 'Yes, Cancel Order',
              busy: _busy,
              onPressed: _confirm,
            ),
            const SizedBox(height: Gap.sm),
            PillButton(
              label: 'Keep Order',
              tonal: true,
              onPressed: _busy ? null : () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
