import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../data/api_client.dart';
import '../models/account.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';
import '../widgets/shop_page.dart';

/// The form for changing account details and the shipping address.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  /// Creates the state that holds this widget's changing data.
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

/// Holds what is typed and whether it has been saved.
class _EditProfileScreenState extends State<EditProfileScreen> {
  /// Used to check all fields together.
  final _form = GlobalKey<FormState>();

  /// Finds the "Profile Updated" banner, to scroll to it.
  final _banner = GlobalKey();

  /// The details before editing. This page is only open while signed in.
  late AppUser _user = context.read<ShopModel>().user!;

  /// Typed full name.
  late final _name = TextEditingController(text: _user.name);

  /// Typed username.
  late final _username = TextEditingController(text: _user.username);

  /// Typed email.
  late final _email = TextEditingController(text: _user.email);

  /// Typed phone number.
  late final _phone = TextEditingController(text: _user.phone);

  /// Typed shipping address.
  late final _address = AddressControllers(context.read<ShopModel>().address);

  /// True while saving; prevents double taps.
  bool _busy = false;

  /// Shows the banner until something is typed again.
  bool _saved = false;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  /// Checks the form, then saves everything.
  Future<void> _save() async {
    if (_busy) return;
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // The form is long, so the first problem may be off the screen.
      await Scrollable.ensureVisible(invalid.first.context, alignment: 0.2);
      return;
    }
    FocusScope.of(context).unfocus();
    final shop = context.read<ShopModel>();
    final name = _name.text.trim();
    // Parcels for someone else keep their recipient.
    final recipient = shop.address?.recipient;
    setState(() => _busy = true);
    try {
      await shop.updateProfile(
        AppUser(
          name: name,
          username: _username.text.trim(),
          email: _user.email,
          phone: _phone.text.trim(),
          isPro: _user.isPro,
        ),
        address: _address.isEmpty
            ? null
            : _address.toAddress(
                recipient == null || recipient == _user.name ? name : recipient,
                phone: _phone.text.trim(),
              ),
      );
      if (!mounted) return;
      _user = shop.user!;
      setState(() => _saved = true);
      scrollIntoView(_banner);
    } on Exception catch (error) {
      if (mounted) {
        showMessage(
          context,
          errorMessage(error, 'Couldn’t save your profile. Try again.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final hasAddress = context.select((ShopModel shop) => shop.address != null);
    return ShopPage.column(
      tab: ShopTab.profile,
      header: TitleHeader(
        title: 'Edit Profile',
        fallback: '/profile',
        trailing: _user.isPro ? const InfoChip('Pro', mono: false) : null,
      ),
      children: [
        Form(
          key: _form,
          onChanged: () {
            if (_saved) setState(() => _saved = false);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_saved) ...[
                SuccessBanner(
                  key: _banner,
                  title: 'Profile Updated',
                  hasAddress
                      ? 'Your account details and shipping address have been '
                            'saved.'
                      : 'Your account details have been saved.',
                ),
                const SizedBox(height: Gap.xl),
              ],
              Text('Personal Information', style: AppText.titleLg),
              const SizedBox(height: Gap.sm),
              SurfaceCard(child: _personalFields()),
              const SizedBox(height: Gap.xl),
              Text('Shipping Address', style: AppText.titleLg),
              const SizedBox(height: Gap.sm),
              SurfaceCard(
                radius: Radii.lg,
                child: AddressFields(
                  _address,
                  optional: !hasAddress,
                  onSubmitted: _save,
                ),
              ),
              const SizedBox(height: Gap.xl),
              PillButton(
                label: 'Save Profile',
                leading: Symbols.save,
                busy: _busy,
                onPressed: _save,
              ),
              const SizedBox(height: Gap.sm),
              PillButton(
                label: 'Back to Profile',
                tonal: true,
                onPressed: () => goBack(context, '/profile'),
              ),
              const SizedBox(height: Gap.md),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the photo row and the account fields.
  Widget _personalFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.sm,
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([_name, _username]),
          builder: (_, _) => _Preview(
            user: _user,
            name: _name.text.trim(),
            username: _username.text.trim(),
          ),
        ),
        const HairLine(space: Gap.xs),
        LabeledField(
          label: 'Full Name',
          controller: _name,
          hint: 'Enter your full name',
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          validator: (v) =>
              (v ?? '').trim().length < 2 ? 'Enter your full name' : null,
        ),
        LabeledField(
          label: 'Username',
          controller: _username,
          hint: 'alex_mercer',
          icon: Symbols.alternate_email,
          mono: true,
          autofillHints: const [AutofillHints.username],
          validator: Validators.username,
        ),
        LabeledField(
          label: 'Email Address',
          controller: _email,
          icon: Symbols.mail,
          // The server has no way to change it.
          readOnly: true,
          suffix: const Icon(
            Symbols.lock,
            size: 18,
            color: AppColors.outline,
            semanticLabel: 'Can’t be changed',
          ),
        ),
        LabeledField(
          label: 'Phone Number',
          controller: _phone,
          hint: '+1 (415) 555-0194',
          icon: Symbols.call,
          mono: true,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          // Deliveries need a phone number.
          validator: (value) => _address.isEmpty
              ? Validators.phone(value)
              : Validators.deliveryPhone(value),
        ),
      ],
    );
  }
}

/// Photo, name and username, updated while typing.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.user,
    required this.name,
    required this.username,
  });

  /// The saved details, shown while a field is empty.
  final AppUser user;

  /// Typed full name.
  final String name;

  /// Typed username.
  final String username;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserAvatar(user, size: 56),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.xs,
            children: [
              Text(name.isEmpty ? user.name : name, style: AppText.titleMd),
              Text(
                '@${username.isEmpty ? user.username : username}',
                style: AppText.monoSm.tint(AppColors.orange),
              ),
            ],
          ),
        ),
        if (user.isPro) ...[
          const SizedBox(width: Gap.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.md,
              vertical: Gap.xs,
            ),
            decoration: const ShapeDecoration(
              color: AppColors.white,
              shape: StadiumBorder(),
            ),
            child: Text(
              'Pro Member',
              style: AppText.labelSm.tint(AppColors.onWhite),
            ),
          ),
        ],
      ],
    );
  }
}
