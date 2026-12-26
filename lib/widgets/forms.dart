import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../models/account.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import 'buttons.dart';

class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.suffix,
    this.labelAction,
    this.validator,
    this.keyboardType,
    this.autofillHints,
    this.formatters,
    this.textInputAction = TextInputAction.next,
    this.capitalization = TextCapitalization.none,
    this.obscure = false,
    this.mono = false,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final Widget? suffix;
  final Widget? labelAction;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? formatters;
  final TextInputAction textInputAction;
  final TextCapitalization capitalization;
  final bool obscure;
  final bool mono;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final style = mono
        ? AppText.monoSm.copyWith(fontSize: 14, height: 20 / 14)
        : AppText.bodyMd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ExcludeSemantics(
                  child: Text(label, style: AppText.labelMd),
                ),
              ),
            ),
            ?labelAction,
          ],
        ),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            autofillHints: autofillHints,
            inputFormatters: formatters,
            textInputAction: textInputAction,
            textCapitalization: capitalization,
            obscureText: obscure,
            autocorrect: false,
            enableSuggestions: !obscure,
            style: style,
            onFieldSubmitted: onSubmitted == null
                ? null
                : (_) => onSubmitted!(),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.tint(AppColors.outline),
              prefixIcon: icon == null ? null : Icon(icon, size: 24),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              suffixIcon: suffix,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSubmitted,
    this.isNew = false,
    this.labelAction,
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmitted;
  final bool isNew;
  final Widget? labelAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Password',
      controller: widget.controller,
      hint: widget.hint,
      icon: Symbols.lock,
      obscure: !_visible,
      validator: Validators.password,
      labelAction: widget.labelAction,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      textInputAction: TextInputAction.done,
      onSubmitted: widget.onSubmitted,
      suffix: IconButton(
        onPressed: () => setState(() => _visible = !_visible),
        tooltip: _visible ? 'Hide password' : 'Show password',
        icon: Icon(
          _visible ? Symbols.visibility_off : Symbols.visibility,
          size: 18,
        ),
      ),
    );
  }
}

/// Keeps digits only and inserts separators while typing.
class _GroupedDigitsFormatter extends TextInputFormatter {
  const _GroupedDigitsFormatter(this.maxDigits, this.group, this.separator);

  final int maxDigits;
  final int group;
  final String separator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    var before = Validators.digits(newValue.text.substring(0, cursor)).length;
    var digits = Validators.digits(newValue.text);
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    if (before > digits.length) before = digits.length;

    String join(String value) {
      final out = StringBuffer();
      for (var i = 0; i < value.length; i++) {
        if (i > 0 && i % group == 0 && i ~/ group <= (maxDigits - 1) ~/ group) {
          out.write(separator);
        }
        out.write(value[i]);
      }
      return out.toString();
    }

    return TextEditingValue(
      text: join(digits),
      selection: TextSelection.collapsed(
        offset: join(digits.substring(0, before)).length,
      ),
    );
  }
}

abstract final class CardFormatters {
  static const List<TextInputFormatter> number = [
    _GroupedDigitsFormatter(16, 4, ' '),
  ];
  static const List<TextInputFormatter> expiry = [
    _GroupedDigitsFormatter(4, 2, '/'),
  ];
  static final List<TextInputFormatter> cvv = _digits(3);
  static final List<TextInputFormatter> zip = [
    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 -]')),
    LengthLimitingTextInputFormatter(10),
    TextInputFormatter.withFunction(
      (_, value) => value.copyWith(text: value.text.toUpperCase()),
    ),
  ];

  static List<TextInputFormatter> _digits(int max) => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(max),
  ];
}

/// Opens the address editor and saves the result.
Future<void> editAddress(BuildContext context, ShopModel shop) async {
  final address = await showModalBottomSheet<Address>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AddressSheet(
      initial: shop.address,
      defaultRecipient: shop.user?.name ?? '',
    ),
  );
  if (address != null) shop.saveAddress(address);
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({required this.initial, required this.defaultRecipient});

  final Address? initial;
  final String defaultRecipient;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _form = GlobalKey<FormState>();
  late final _recipient = TextEditingController(
    text: widget.initial?.recipient ?? widget.defaultRecipient,
  );
  late final _street = TextEditingController(text: widget.initial?.street);
  late final _apartment = TextEditingController(
    text: widget.initial?.apartment,
  );
  late final _city = TextEditingController(text: widget.initial?.city);

  @override
  void dispose() {
    _recipient.dispose();
    _street.dispose();
    _apartment.dispose();
    _city.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Address(
        recipient: _recipient.text.trim(),
        street: _street.text.trim(),
        apartment: _apartment.text.trim(),
        city: _city.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Gap.lg,
        0,
        Gap.lg,
        Gap.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Shipping Address', style: AppText.headlineMd),
            const SizedBox(height: Gap.md),
            LabeledField(
              label: 'Full Name',
              controller: _recipient,
              capitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              validator: (v) =>
                  Validators.required(v, 'Enter the recipient’s name'),
            ),
            const SizedBox(height: Gap.md),
            LabeledField(
              label: 'Street Address',
              controller: _street,
              capitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.streetAddressLine1],
              validator: (v) =>
                  Validators.required(v, 'Enter a street address'),
            ),
            const SizedBox(height: Gap.md),
            LabeledField(
              label: 'Apartment, Suite or Unit (Optional)',
              controller: _apartment,
              hint: 'Apt 4B',
              capitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.streetAddressLine2],
            ),
            const SizedBox(height: Gap.md),
            LabeledField(
              label: 'City, State and ZIP',
              controller: _city,
              capitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  Validators.required(v, 'Enter the city, state and ZIP'),
              onSubmitted: _save,
            ),
            const SizedBox(height: Gap.xl),
            PillButton(label: 'Save Address', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
