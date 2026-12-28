import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../data/api_client.dart';
import '../format.dart';
import '../models/account.dart';
import '../models/order.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';
import '../widgets/shop_page.dart';

/// Address, payment method and order details, then the confirmation.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  /// Creates the state that holds this widget's changing data.
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

/// Holds the chosen card, the new-card form and the payment progress.
class _CheckoutScreenState extends State<CheckoutScreen> {
  /// Used to check the new-card fields together.
  final _form = GlobalKey<FormState>();

  /// Typed card number.
  final _number = TextEditingController();

  /// Typed expiry date.
  final _expiry = TextEditingController();

  /// Typed security code.
  final _cvc = TextEditingController();

  /// Index into the saved cards; null means "use another card".
  late int? _selected = context.read<ShopModel>().cards.isEmpty ? null : 0;

  /// True during payment; blocks Back and double taps.
  bool _paying = false;

  /// The finished order; when set, the confirmation is shown.
  (Order, PaymentCard, int)? _confirmed;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvc.dispose();
    super.dispose();
  }

  /// Checks the address and card, then places the order.
  Future<void> _pay(ShopModel shop) async {
    if (_paying) return;
    final address = shop.address;
    if (address == null || !address.isComplete) {
      showMessage(
        context,
        address == null
            ? 'Add a delivery address first'
            : 'Add a phone number and country to your address',
      );
      await editAddress(context, shop);
      return;
    }
    // Either the chosen saved card or the one just typed.
    final PaymentCard card;
    if (_selected case final index?) {
      card = shop.cards[index];
    } else {
      if (!_form.currentState!.validate()) return;
      final digits = Validators.digits(_number.text);
      card = PaymentCard(
        holder: shop.user!.name,
        last4: digits.substring(12),
        expiry: _expiry.text,
        brand: digits.startsWith('4') ? 'Visa' : 'Card',
      );
    }

    FocusScope.of(context).unfocus();
    setState(() => _paying = true);
    // The amount on the button.
    final paidCents = CartTotals.of(shop.cartLines).total;
    try {
      final order = await shop.placeOrder(card);
      if (mounted) setState(() => _confirmed = (order, card, paidCents));
    } on CartChangedException {
      if (mounted) {
        showMessage(context, 'Your cart has changed. Check it and try again.');
      }
    } on OrderUnconfirmedException {
      if (mounted) {
        showMessage(
          context,
          'We couldn’t confirm your order. Check Order History before trying '
          'again.',
        );
      }
    } on Exception catch (error) {
      if (mounted) {
        showMessage(
          context,
          errorMessage(error, 'Payment didn’t go through. Try again.'),
        );
      }
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final confirmed = _confirmed;
    final lines = shop.cartLines;

    return PopScope(
      canPop: !_paying,
      child: ShopPage.column(
        header: TitleHeader(
          title: 'Payment & Order',
          fallback: confirmed == null ? '/cart' : '/home',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Symbols.lock, size: 14, color: AppColors.success),
              const SizedBox(width: Gap.xs),
              Text('SSL', style: AppText.labelSm.tint(AppColors.success)),
            ],
          ),
        ),
        children: [
          if (confirmed != null)
            _Confirmation(
              confirmed.$1,
              card: confirmed.$2,
              paidCents: confirmed.$3,
            )
          else if (lines.isEmpty)
            EmptyState(
              icon: Symbols.shopping_bag,
              title: 'Nothing to Pay For',
              message: 'Add something to your cart to check out.',
              action: PillButton(
                label: 'Browse Products',
                onPressed: () => context.go('/products'),
              ),
            )
          else
            ..._checkout(shop, lines),
        ],
      ),
    );
  }

  /// Builds the address, payment and order sections.
  List<Widget> _checkout(ShopModel shop, List<CartLine> lines) {
    final address = shop.address;
    final totals = CartTotals.of(lines);
    final muted = AppColors.onSurfaceVariant;

    return [
      Row(
        children: [
          Expanded(child: Text('Delivery Address', style: AppText.titleLg)),
          TextLink(
            address == null ? 'Add' : 'Change',
            onPressed: () => editAddress(context, shop),
          ),
        ],
      ),
      const SizedBox(height: Gap.xs),
      SurfaceCard(
        radius: Radii.lg,
        onTap: address == null ? () => editAddress(context, shop) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Symbols.location_on, size: 20, color: AppColors.orange),
            const SizedBox(width: Gap.md),
            Expanded(
              child: address == null
                  ? Text('Add a delivery address', style: AppText.titleMd)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${address.recipient} · ${address.label}',
                          style: AppText.titleMd,
                        ),
                        const SizedBox(height: Gap.xs),
                        Text(
                          address.singleLine,
                          style: AppText.bodySm.tint(muted),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      const SizedBox(height: Gap.xl),
      Text('Payment Method', style: AppText.titleLg),
      const SizedBox(height: Gap.sm),
      for (final (index, card) in shop.cards.indexed)
        _PaymentOption(
          icon: Symbols.credit_card,
          title: card.label,
          subtitle: 'Expires ${card.expiry}',
          monoSubtitle: true,
          selected: _selected == index,
          onTap: () => setState(() => _selected = index),
        ),
      _PaymentOption(
        icon: Symbols.add_card,
        title: 'Use Another Card',
        subtitle: 'Credit or debit card',
        selected: _selected == null,
        onTap: () => setState(() => _selected = null),
      ),
      if (_selected == null) _newCardFields(),
      const SizedBox(height: Gap.lg),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Order Details', style: AppText.headlineMd),
                ),
                Text(
                  countLabel(shop.cartCount, 'item'),
                  style: AppText.monoSm.tint(AppColors.orange),
                ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            for (final line in lines)
              AmountRow(
                label: '${line.product.name} × ${line.quantity}',
                amount: formatMoney(line.totalCents),
                labelStyle: AppText.bodyMd,
              ),
            const HairLine(space: Gap.sm),
            TotalsBreakdown(
              totals,
              compact: true,
              deliveryLabel: 'Express Delivery',
            ),
            const SizedBox(height: Gap.lg),
            PillButton(
              label: _paying
                  ? 'Processing payment'
                  : 'Pay ${formatMoney(totals.total)}',
              leading: Symbols.lock,
              busy: _paying,
              onPressed: () => _pay(shop),
            ),
          ],
        ),
      ),
    ];
  }

  /// Builds the form for a card that is used once and not saved.
  Widget _newCardFields() {
    return Form(
      key: _form,
      child: SurfaceCard(
        radius: Radii.lg,
        child: Column(
          children: [
            LabeledField(
              label: 'Card Number',
              controller: _number,
              hint: '4242 •••• •••• 4242',
              mono: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.creditCardNumber],
              formatters: CardFormatters.number,
              validator: Validators.cardNumber,
            ),
            const SizedBox(height: Gap.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.md,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Expiry',
                    controller: _expiry,
                    hint: 'MM/YY',
                    mono: true,
                    keyboardType: TextInputType.number,
                    formatters: CardFormatters.expiry,
                    validator: Validators.expiry,
                  ),
                ),
                Expanded(
                  child: LabeledField(
                    label: 'CVC',
                    controller: _cvc,
                    hint: '123',
                    mono: true,
                    obscure: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    formatters: CardFormatters.cvv,
                    validator: Validators.cvv,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One payment choice with a radio button.
class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.monoSubtitle = false,
  });

  /// Icon at the left side.
  final IconData icon;

  /// Name of the payment method.
  final String title;

  /// Text below the title.
  final String subtitle;

  /// Whether this is the chosen method.
  final bool selected;

  /// Runs on a tap.
  final VoidCallback onTap;

  /// Uses the number font for the subtitle.
  final bool monoSubtitle;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.orange : AppColors.onSurfaceVariant;
    final subtitleStyle = monoSubtitle ? AppText.monoSm : AppText.bodySm;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.sm),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: SurfaceCard(
          radius: Radii.lg,
          padding: const EdgeInsets.all(Gap.md),
          border: selected
              ? const BorderSide(color: AppColors.orange, width: 2)
              : const BorderSide(color: AppColors.outlineVariant),
          onTap: onTap,
          child: Row(
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.titleMd),
                    Text(
                      subtitle,
                      style: subtitleStyle.tint(AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Symbols.radio_button_checked
                    : Symbols.radio_button_unchecked,
                size: 24,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Order Confirmed" card shown after paying.
class _Confirmation extends StatelessWidget {
  const _Confirmation(
    this.order, {
    required this.card,
    required this.paidCents,
  });

  /// The card that was charged.
  final PaymentCard card;

  /// The amount charged, with delivery and tax.
  final int paidCents;

  /// The order that was just placed.
  final Order order;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.success,
              child: Icon(Symbols.check, size: 28, color: AppColors.onOrange),
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            'ORDER #${order.number}',
            textAlign: TextAlign.center,
            style: AppText.monoSm.tint(AppColors.orange),
          ),
          const SizedBox(height: Gap.xs),
          Text(
            'Order Confirmed',
            textAlign: TextAlign.center,
            style: AppText.headlineLg,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Paid ${formatMoney(paidCents)} with ${card.label}. '
            'Follow its progress in Order History.',
            textAlign: TextAlign.center,
            style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: Gap.xl),
          PillButton(
            label: 'Continue Shopping',
            onPressed: () => context.go('/home'),
          ),
          const SizedBox(height: Gap.md),
          PillButton(
            label: 'View Order History',
            white: true,
            onPressed: () => context.go('/orders'),
          ),
        ],
      ),
    );
  }
}
