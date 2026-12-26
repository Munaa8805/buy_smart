import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.from});

  /// Page to open after registering.
  final String? from;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<ShopModel>().register(
        _username.text,
        _email.text,
        _password.text,
      );
      if (mounted) finishAuth(context, widget.from);
    } on Exception {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, 'Couldn’t create the account. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    void signIn() => context.pushReplacement(authPath('/login', widget.from));

    return Form(
      key: _form,
      child: AuthScaffold(
        backLabel: 'Back to Sign In',
        onBack: signIn,
        eyebrow: 'Join BuySmart',
        title: 'Create Your Account',
        subtitle: 'Get faster checkout, restock alerts, and member pricing.',
        fields: [
          LabeledField(
            label: 'Username',
            controller: _username,
            hint: 'alex_mercer',
            icon: Symbols.alternate_email,
            autofillHints: const [AutofillHints.newUsername],
            validator: Validators.username,
          ),
          const SizedBox(height: Gap.md),
          LabeledField(
            label: 'Email',
            controller: _email,
            hint: 'alex@buysmart.app',
            icon: Symbols.mail,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            validator: Validators.email,
          ),
          const SizedBox(height: Gap.md),
          PasswordField(
            controller: _password,
            hint: 'At least 8 characters',
            isNew: true,
            onSubmitted: _submit,
          ),
          const SizedBox(height: Gap.lg),
          PillButton(label: 'Create Account', busy: _busy, onPressed: _submit),
        ],
        switchPrompt: 'Already have an account?',
        switchLabel: 'Sign In',
        onSwitch: signIn,
        footer: TextLink(
          'Continue as Guest',
          color: AppColors.onSurfaceVariant,
          onPressed: () => context.go('/home'),
        ),
      ),
    );
  }
}
