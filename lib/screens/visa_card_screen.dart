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

class VisaCardScreen extends StatefulWidget {
  const VisaCardScreen({super.key});

  @override
  State<VisaCardScreen> createState() => _VisaCardScreenState();
}

class _VisaCardScreenState extends State<VisaCardScreen> {
  final _form = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  final _zip = TextEditingController();

  /// The saved card being updated, or null when registering a new one.
  PaymentCard? _editing;
  bool _makeDefault = true;
  String? _saved;

  @override
  void dispose() {
    for (final controller in [_holder, _number, _expiry, _cvv, _zip]) {
      controller.dispose();
    }
    super.dispose();
  }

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
          _SavedCards(cards: cards, editing: editing, onSelected: _setMode),
          const SizedBox(height: Gap.xl),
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
          Semantics(
            liveRegion: true,
            child: SurfaceCard(
              radius: Radii.lg,
              padding: const EdgeInsets.all(Gap.md),
              border: const BorderSide(color: AppColors.success),
              child: Row(
                children: [
                  const Icon(
                    Symbols.check_circle,
                    size: 20,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: Gap.sm),
                  Expanded(child: Text(_saved!, style: AppText.bodyMd)),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.lg),
        ],
        SurfaceCard(
          child: Form(key: _form, child: _fields(editing)),
        ),
      ],
    );
  }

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
          hint: '94107',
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

  final List<PaymentCard> cards;
  final PaymentCard? editing;
  final ValueChanged<PaymentCard> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Saved Cards', style: AppText.titleLg)),
            Text(
              countLabel(cards.length, 'card'),
              style: AppText.monoSm.tint(AppColors.onSurfaceVariant),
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

  Widget _tile(PaymentCard card, {required bool isDefault}) {
    final selected = card.last4 == editing?.last4;
    return Semantics(
      button: true,
      selected: selected,
      child: SurfaceCard(
        radius: Radii.lg,
        padding: const EdgeInsets.all(Gap.md),
        border: BorderSide(
          color: selected ? AppColors.orange : AppColors.outlineVariant,
        ),
        onTap: () => onSelected(card),
        child: Row(
          children: [
            const Icon(Symbols.credit_card, size: 24, color: AppColors.orange),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.label, style: AppText.titleMd),
                  Text(
                    '${card.holder} · Expires ${card.expiry}',
                    style: AppText.bodySm.tint(AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (isDefault) ...[
              const SizedBox(width: Gap.sm),
              const InfoChip(
                'Default',
                mono: false,
                color: AppColors.success,
                borderColor: AppColors.success,
              ),
            ],
            const SizedBox(width: Gap.sm),
            const Icon(
              Symbols.chevron_right,
              size: 24,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({
    required this.updateLabel,
    required this.updating,
    required this.onRegister,
    required this.onUpdate,
  });

  final String updateLabel;
  final bool updating;
  final VoidCallback onRegister;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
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

class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.badge,
    required this.number,
    required this.holder,
    required this.expiry,
  });

  final String badge;
  final String number;
  final String holder;
  final String expiry;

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
