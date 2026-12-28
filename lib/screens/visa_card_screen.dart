import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../models/account.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';
import '../widgets/shop_page.dart';

/// Saved cards, and the form to register or update one.
class VisaCardScreen extends StatefulWidget {
  const VisaCardScreen({super.key});

  /// Creates the state that holds this widget's changing data.
  @override
  State<VisaCardScreen> createState() => _VisaCardScreenState();
}

/// Holds the card form and which card is being updated.
class _VisaCardScreenState extends State<VisaCardScreen> {
  /// Used to check all fields together.
  final _form = GlobalKey<FormState>();

  /// Finds the form's box, to scroll to it.
  final _formCard = GlobalKey();

  /// Typed name on the card.
  final _holder = TextEditingController();

  /// Typed card number.
  final _number = TextEditingController();

  /// Typed expiry date.
  final _expiry = TextEditingController();

  /// Typed security code.
  final _cvv = TextEditingController();

  /// Typed billing ZIP; checked but not saved.
  final _zip = TextEditingController();

  /// The saved card being updated, or null when registering a new one.
  PaymentCard? _editing;

  /// Whether the card becomes the default when saved.
  bool _makeDefault = true;

  /// Success message, or null.
  String? _saved;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    for (final controller in [_holder, _number, _expiry, _cvv, _zip]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Switches to updating [card], or to a new card when null.
  void _setMode(PaymentCard? card) {
    _form.currentState?.reset();
    setState(() {
      _editing = card;
      _saved = null;
      // Updating another card shouldn't quietly make it the default.
      _makeDefault =
          card == null ||
          card.last4 == context.read<ShopModel>().defaultCard?.last4;
      _holder.text = card?.holder ?? '';
      _expiry.text = card?.expiry ?? '';
      // Never stored, so these are always entered again.
      _number.clear();
      _cvv.clear();
      _zip.clear();
    });
  }

  /// Opens [card] in the form and scrolls down to it.
  void _edit(PaymentCard card) {
    _setMode(card);
    scrollIntoView(_formCard);
  }

  /// Checks the form, saves the card and shows the success message.
  void _save() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final card = PaymentCard(
      holder: _holder.text.trim(),
      last4: Validators.digits(_number.text).substring(12),
      expiry: _expiry.text,
    );
    final updating = _editing;
    context.read<ShopModel>().saveCard(
      card,
      makeDefault: _makeDefault,
      replacing: updating,
    );
    _setMode(updating == null ? null : card);
    setState(() {
      _saved = updating == null
          ? '${card.label} registered to your account.'
          : '${card.label} details updated.';
    });
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final cards = context.watch<ShopModel>().cards;
    final saved = cards.firstOrNull;
    final editing = _editing;

    return ShopPage.column(
      tab: ShopTab.profile,
      header: const TitleHeader(
        title: 'Visa Card',
        fallback: '/profile',
        trailing: InfoChip('VISA'),
      ),
      children: [
        if (saved != null) ...[
          _SavedCards(cards: cards, editing: editing, onSelected: _edit),
          const SizedBox(height: Gap.lg),
          _ModeTabs(
            updateLabel: 'Update •••• ${(editing ?? saved).last4}',
            updating: editing != null,
            onRegister: () => _setMode(null),
            onUpdate: () => _setMode(editing ?? saved),
          ),
          const SizedBox(height: Gap.lg),
        ],
        ListenableBuilder(
          listenable: Listenable.merge([_holder, _number, _expiry]),
          builder: (_, _) => _CardPreview(
            badge: editing == null ? 'New Card' : 'Saved Card',
            number: _number.text.isNotEmpty
                ? _number.text
                : '${editing == null ? '4532 ••••' : '•••• ••••'} •••• '
                      '${editing?.last4 ?? '••••'}',
            holder: _holder.text.trim().isEmpty
                ? 'Your name'
                : _holder.text.trim(),
            expiry: _expiry.text.isEmpty ? 'MM/YY' : _expiry.text,
          ),
        ),
        const SizedBox(height: Gap.lg),
        if (_saved != null) ...[
          SuccessBanner(_saved!),
          const SizedBox(height: Gap.lg),
        ],
        SurfaceCard(
          key: _formCard,
          child: Form(key: _form, child: _fields(editing)),
        ),
      ],
    );
  }

  /// Builds the card form.
  Widget _fields(PaymentCard? editing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                editing == null
                    ? 'Register Visa Details'
                    : 'Update Visa •••• ${editing.last4}',
                style: AppText.titleLg,
              ),
            ),
            const Icon(Symbols.lock, color: AppColors.onSurfaceVariant),
          ],
        ),
        const SizedBox(height: Gap.sm),
        LabeledField(
          label: 'Cardholder Name',
          controller: _holder,
          hint: 'Alex Mercer',
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.creditCardName],
          validator: (v) =>
              Validators.required(v, 'Enter the name on the card'),
        ),
        const SizedBox(height: Gap.md),
        LabeledField(
          label: 'Visa Card Number',
          controller: _number,
          hint: '4532 0000 0000 4829',
          icon: Symbols.credit_card,
          mono: true,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.creditCardNumber],
          formatters: CardFormatters.number,
          validator: Validators.visaNumber,
        ),
        const SizedBox(height: Gap.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.md,
          children: [
            Expanded(
              child: LabeledField(
                label: 'Expiry Date',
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
                label: 'CVV',
                controller: _cvv,
                hint: '•••',
                mono: true,
                obscure: true,
                keyboardType: TextInputType.number,
                formatters: CardFormatters.cvv,
                validator: Validators.cvv,
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        LabeledField(
          label: 'Billing ZIP Code',
          controller: _zip,
          hint: 'T2N3L3',
          mono: true,
          keyboardType: TextInputType.text,
          capitalization: TextCapitalization.characters,
          autofillHints: const [AutofillHints.postalCode],
          textInputAction: TextInputAction.done,
          formatters: CardFormatters.zip,
          validator: Validators.zip,
        ),
        const SizedBox(height: Gap.sm),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set as Default Card', style: AppText.titleMd),
                  Text(
                    'Use automatically at checkout',
                    style: AppText.bodySm.tint(AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            BrandSwitch(
              label: 'Set as default card',
              value: _makeDefault,
              onChanged: (value) => setState(() => _makeDefault = value),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        PillButton(
          label: editing == null ? 'Register Visa Card' : 'Update Visa Card',
          leading: Symbols.verified_user,
          onPressed: _save,
        ),
      ],
    );
  }
}

/// Every saved card, default first. Tapping one opens it for updating.
class _SavedCards extends StatelessWidget {
  const _SavedCards({
    required this.cards,
    required this.editing,
    required this.onSelected,
  });

  /// The cards to list, default first.
  final List<PaymentCard> cards;

  /// The card being updated, which is highlighted.
  final PaymentCard? editing;

  /// Receives the tapped card.
  final ValueChanged<PaymentCard> onSelected;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Saved Visa Cards', style: AppText.titleLg)),
            Text(
              countLabel(cards.length, 'card'),
              style: AppText.monoSm.tint(AppColors.orange),
            ),
          ],
        ),
        for (final (index, card) in cards.indexed)
          Padding(
            padding: const EdgeInsets.only(top: Gap.sm),
            child: _tile(card, isDefault: index == 0),
          ),
      ],
    );
  }

  /// Draws one card.
  Widget _tile(PaymentCard card, {required bool isDefault}) {
    final accent = isDefault ? AppColors.orange : AppColors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: card.last4 == editing?.last4,
      child: SurfaceCard(
        padding: const EdgeInsets.all(Gap.md),
        border: BorderSide(
          color: isDefault ? AppColors.orange : AppColors.outlineVariant,
        ),
        onTap: () => onSelected(card),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(Radii.base),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Icon(Symbols.credit_card, size: 18, color: accent),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Gap.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(card.label, style: AppText.monoMd),
                      if (isDefault) const _DefaultPill(),
                    ],
                  ),
                  Text(
                    '${card.holder} · Exp ${card.expiry}',
                    style: AppText.bodySm.tint(AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            // The whole card is the button; this shows what a tap does.
            const InfoChip('Edit', mono: false, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}

/// Small orange label on the default card.
class _DefaultPill extends StatelessWidget {
  const _DefaultPill();

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: 2),
      decoration: const ShapeDecoration(
        color: AppColors.surfaceHigh,
        shape: StadiumBorder(side: BorderSide(color: AppColors.orange)),
      ),
      child: Text('Default', style: AppText.labelSm.tint(AppColors.orange)),
    );
  }
}

/// The Register and Update tabs.
class _ModeTabs extends StatelessWidget {
  const _ModeTabs({
    required this.updateLabel,
    required this.updating,
    required this.onRegister,
    required this.onUpdate,
  });

  /// Text on the Update tab.
  final String updateLabel;

  /// Whether the Update tab is selected.
  final bool updating;

  /// Runs when Register is tapped.
  final VoidCallback onRegister;

  /// Runs when Update is tapped.
  final VoidCallback onUpdate;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Draws one tab.
    Widget tab(String label, bool selected, VoidCallback onTap) => Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.orange : Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: Gap.sm,
                horizontal: Gap.md,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.labelMd.tint(
                  selected ? AppColors.onOrange : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return SurfaceCard(
      padding: const EdgeInsets.all(Gap.xs),
      child: Row(
        children: [
          tab('Register Card', !updating, onRegister),
          tab(updateLabel, updating, onUpdate),
        ],
      ),
    );
  }
}

/// Picture of the card, updated while typing.
class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.badge,
    required this.number,
    required this.holder,
    required this.expiry,
  });

  /// Says whether the card is new or saved.
  final String badge;

  /// Card number to show.
  final String number;

  /// Name to show.
  final String holder;

  /// Expiry date to show.
  final String expiry;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final caption = AppText.bodySm.tint(AppColors.onSurfaceVariant);
    return SurfaceCard(
      color: AppColors.surfaceHigh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Symbols.credit_card,
                size: 20,
                color: AppColors.orange,
              ),
              const SizedBox(width: Gap.sm),
              Expanded(child: Text('VISA', style: AppText.headlineMd)),
              InfoChip(badge, mono: false, color: AppColors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: Gap.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(number, style: AppText.monoLg.copyWith(fontSize: 18)),
          ),
          const SizedBox(height: Gap.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cardholder', style: caption),
                    Text(
                      holder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.titleMd,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Expires', style: caption),
                  Text(expiry, style: AppText.monoMd),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
