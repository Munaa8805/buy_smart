import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/api_client.dart';
import '../models/account.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import 'buttons.dart';

/// Text input with a label above it.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.iconColor,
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
    this.readOnly = false,
    this.onSubmitted,
  });

  /// Text above the input.
  final String label;

  /// Holds the typed text.
  final TextEditingController controller;

  /// Example shown while the input is empty.
  final String? hint;

  /// Icon at the left side.
  final IconData? icon;

  /// Colour of the icon; the softer text colour when null.
  final Color? iconColor;

  /// Widget at the right side.
  final Widget? suffix;

  /// Link beside the label, such as "Forgot password?".
  final Widget? labelAction;

  /// Checks the text and returns an error message or null.
  final FormFieldValidator<String>? validator;

  /// Which keyboard opens.
  final TextInputType? keyboardType;

  /// Lets the phone suggest saved details.
  final Iterable<String>? autofillHints;

  /// Rules that clean the text while typing.
  final List<TextInputFormatter>? formatters;

  /// The keyboard's action button, such as Next or Done.
  final TextInputAction textInputAction;

  /// Automatic capital letters.
  final TextCapitalization capitalization;

  /// Hides the typed text.
  final bool obscure;

  /// Uses the number font.
  final bool mono;

  /// Shows the text without letting it be changed.
  final bool readOnly;

  /// Runs when the keyboard's action button is pressed.
  final VoidCallback? onSubmitted;

  /// Draws this widget.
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
            readOnly: readOnly,
            autocorrect: false,
            enableSuggestions: !obscure,
            style: readOnly ? style.tint(AppColors.onSurfaceVariant) : style,
            onFieldSubmitted: onSubmitted == null
                ? null
                : (_) => onSubmitted!(),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.tint(AppColors.outline),
              prefixIcon: icon == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: Gap.md),
                      child: Icon(icon, size: 24, color: iconColor),
                    ),
              prefixIconConstraints: const BoxConstraints(minHeight: 44),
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

/// Password input with a show/hide button.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    this.onSubmitted,
    this.label = 'Password',
    this.icon = Symbols.lock,
    this.validator = Validators.password,
    this.labelAction,
  });

  /// Holds the typed password.
  final TextEditingController controller;

  /// Example shown while the input is empty.
  final String hint;

  /// Runs when Done is pressed; null when another field follows.
  final VoidCallback? onSubmitted;

  /// Text above the input.
  final String label;

  /// Icon at the left side.
  final IconData icon;

  /// Checks the password and returns an error message or null.
  final FormFieldValidator<String> validator;

  /// Link beside the label.
  final Widget? labelAction;

  /// Creates the state that holds this widget's changing data.
  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

/// Remembers whether the password is visible.
class _PasswordFieldState extends State<PasswordField> {
  /// Whether the password is shown.
  bool _visible = false;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: widget.label,
      controller: widget.controller,
      hint: widget.hint,
      icon: widget.icon,
      obscure: !_visible,
      validator: widget.validator,
      labelAction: widget.labelAction,
      // Not `newPassword`: on iPhone that opens the "Use Strong Password?"
      // panel over the keyboard, and typed letters are lost.
      autofillHints: const [AutofillHints.password],
      textInputAction: widget.onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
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

  /// Most digits allowed.
  final int maxDigits;

  /// Digits between separators.
  final int group;

  /// Text placed between groups.
  final String separator;

  /// Runs on each key press and keeps the cursor in the right place.
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Cursor position in the text as typed.
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    // Digits before the cursor, used to put it back afterwards.
    var before = Validators.digits(newValue.text.substring(0, cursor)).length;
    var digits = Validators.digits(newValue.text);
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    if (before > digits.length) before = digits.length;

    // Adds the separators.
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

/// Typing rules for card details.
abstract final class CardFormatters {
  /// Card number, such as `4532 0000 0000 4829`.
  static const List<TextInputFormatter> number = [
    _GroupedDigitsFormatter(16, 4, ' '),
  ];

  /// Expiry date, such as `09/28`.
  static const List<TextInputFormatter> expiry = [
    _GroupedDigitsFormatter(4, 2, '/'),
  ];

  /// Security code of up to 3 digits.
  static final List<TextInputFormatter> cvv = _digits(3);

  /// Letters, numbers, spaces and hyphens: up to 10, in capitals.
  static final List<TextInputFormatter> zip = [
    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 -]')),
    LengthLimitingTextInputFormatter(10),
    TextInputFormatter.withFunction(
      (_, value) => value.copyWith(text: value.text.toUpperCase()),
    ),
  ];

  /// Two letters, in capitals.
  static final List<TextInputFormatter> country = [
    FilteringTextInputFormatter.allow(RegExp('[A-Za-z]')),
    LengthLimitingTextInputFormatter(2),
    TextInputFormatter.withFunction(
      (_, value) => value.copyWith(text: value.text.toUpperCase()),
    ),
  ];

  /// Allows only numbers, up to [max].
  static List<TextInputFormatter> _digits(int max) => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(max),
  ];
}

/// The typed text of an address form.
class AddressControllers {
  AddressControllers(Address? address)
    : label = TextEditingController(text: address?.label ?? 'Home'),
      street = TextEditingController(text: address?.street),
      apartment = TextEditingController(text: address?.apartment),
      city = TextEditingController(text: address?.city),
      state = TextEditingController(text: address?.state),
      zip = TextEditingController(text: address?.zip),
      country = TextEditingController(
        text: address == null || address.country.isEmpty
            ? PlatformDispatcher.instance.locale.countryCode ?? 'US'
            : address.country,
      );

  /// Name for the address, such as Home.
  final TextEditingController label;

  /// Street and house number.
  final TextEditingController street;

  /// Apartment, suite or unit.
  final TextEditingController apartment;

  /// City or town.
  final TextEditingController city;

  /// State or province.
  final TextEditingController state;

  /// ZIP or postal code.
  final TextEditingController zip;

  /// Two-letter country code; starts as the phone's country.
  final TextEditingController country;

  /// Whether nothing has been typed. The label and country don't count,
  /// because they start filled in.
  bool get isEmpty => [
    street,
    apartment,
    city,
    state,
    zip,
  ].every((field) => field.text.trim().isEmpty);

  /// The typed address, sent to [recipient] with this [phone] number.
  Address toAddress(String recipient, {required String phone}) => Address(
    recipient: recipient,
    phone: phone,
    label: label.text.trim().isEmpty ? 'Home' : label.text.trim(),
    street: street.text.trim(),
    apartment: apartment.text.trim(),
    city: city.text.trim(),
    state: state.text.trim(),
    zip: zip.text.trim(),
    country: country.text.trim().toUpperCase(),
  );

  /// Cleans up when the form closes.
  void dispose() {
    for (final field in [label, street, apartment, city, state, zip, country]) {
      field.dispose();
    }
  }
}

/// The inputs of an address form.
class AddressFields extends StatelessWidget {
  const AddressFields(
    this.controllers, {
    super.key,
    this.optional = false,
    this.onSubmitted,
  });

  /// Holds the typed text.
  final AddressControllers controllers;

  /// Allows leaving the whole address empty.
  final bool optional;

  /// Runs when Done is pressed on the last field.
  final VoidCallback? onSubmitted;

  /// Runs [check], unless the whole address may be left empty and is.
  FormFieldValidator<String> _check(FormFieldValidator<String> check) =>
      (value) => optional && controllers.isEmpty ? null : check(value);

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.sm,
      children: [
        LabeledField(
          label: 'Address Label',
          controller: controllers.label,
          hint: 'Home, Office, etc.',
          icon: Symbols.location_on,
          iconColor: AppColors.orange,
          capitalization: TextCapitalization.words,
        ),
        LabeledField(
          label: 'Street Address',
          controller: controllers.street,
          hint: 'Street number and name',
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.streetAddressLine1],
          validator: _check(Validators.street),
        ),
        LabeledField(
          label: 'Apt / Suite',
          controller: controllers.apartment,
          hint: 'Apartment, suite, unit',
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.streetAddressLine2],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.md,
          children: [
            Expanded(
              flex: 2,
              child: LabeledField(
                label: 'City',
                controller: controllers.city,
                hint: 'City',
                capitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.addressCity],
                validator: _check(
                  (v) => Validators.required(v, 'Enter a city'),
                ),
              ),
            ),
            Expanded(
              child: LabeledField(
                label: 'State',
                controller: controllers.state,
                hint: 'CA',
                capitalization: TextCapitalization.characters,
                autofillHints: const [AutofillHints.addressState],
                validator: _check(
                  (v) => Validators.required(v, 'Enter a state'),
                ),
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.md,
          children: [
            Expanded(
              flex: 2,
              child: LabeledField(
                label: 'ZIP Code',
                controller: controllers.zip,
                hint: 'T2N3L3',
                mono: true,
                capitalization: TextCapitalization.characters,
                autofillHints: const [AutofillHints.postalCode],
                formatters: CardFormatters.zip,
                validator: _check(Validators.zip),
              ),
            ),
            Expanded(
              child: LabeledField(
                label: 'Country',
                controller: controllers.country,
                hint: 'US',
                mono: true,
                capitalization: TextCapitalization.characters,
                autofillHints: const [AutofillHints.countryCode],
                formatters: CardFormatters.country,
                textInputAction: TextInputAction.done,
                validator: _check(Validators.country),
                onSubmitted: onSubmitted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Opens the address editor, which saves the result.
Future<void> editAddress(BuildContext context, ShopModel shop) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddressSheet(
        initial: shop.address,
        defaultRecipient: shop.user?.name ?? '',
        defaultPhone: shop.user?.phone ?? '',
        onSave: shop.saveAddress,
      ),
    );

/// The form for adding or editing the shipping address.
class _AddressSheet extends StatefulWidget {
  const _AddressSheet({
    required this.initial,
    required this.defaultRecipient,
    required this.defaultPhone,
    required this.onSave,
  });

  /// Saves the address; throws if it fails.
  final Future<void> Function(Address) onSave;

  /// The current address, or null when adding the first one.
  final Address? initial;

  /// Name to fill in when there is no address yet.
  final String defaultRecipient;

  /// Phone number to fill in when the address has none yet.
  final String defaultPhone;

  /// Creates the state that holds this widget's changing data.
  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

/// Holds what is typed in the address form.
class _AddressSheetState extends State<_AddressSheet> {
  /// Used to check all fields together.
  final _form = GlobalKey<FormState>();

  /// Typed full name.
  late final _recipient = TextEditingController(
    text: widget.initial?.recipient ?? widget.defaultRecipient,
  );

  /// Typed phone number.
  late final _phone = TextEditingController(
    text: switch (widget.initial?.phone) {
      final phone? when phone.isNotEmpty => phone,
      _ => widget.defaultPhone,
    },
  );

  /// Typed address.
  late final _address = AddressControllers(widget.initial);

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _recipient.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  /// True while saving; prevents double taps.
  bool _busy = false;

  /// Why saving failed, or null.
  String? _error;

  /// Checks the fields, saves the address, then closes the sheet.
  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSave(
        _address.toAddress(_recipient.text.trim(), phone: _phone.text.trim()),
      );
      if (mounted) Navigator.pop(context);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = errorMessage(error, 'Couldn’t save the address. Try again.');
      });
    }
  }

  /// Draws this widget.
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
            const SizedBox(height: Gap.sm),
            LabeledField(
              label: 'Phone Number',
              controller: _phone,
              hint: '+1 (415) 555-0194',
              mono: true,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: Validators.deliveryPhone,
            ),
            const SizedBox(height: Gap.sm),
            AddressFields(_address, onSubmitted: _save),
            const SizedBox(height: Gap.xl),
            if (_error case final error?) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  textAlign: TextAlign.center,
                  style: AppText.bodySm.tint(AppColors.error),
                ),
              ),
              const SizedBox(height: Gap.sm),
            ],
            PillButton(label: 'Save Address', busy: _busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
