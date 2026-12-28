import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../data/api_client.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';

/// The sign-in page.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.from});

  /// Page to open after signing in.
  final String? from;

  /// Creates the state that holds this widget's changing data.
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Holds what is typed and whether sign-in is running.
class _LoginScreenState extends State<LoginScreen> {
  /// Used to check all fields together.
  final _form = GlobalKey<FormState>();

  /// Typed email.
  final _email = TextEditingController();

  /// Typed password.
  final _password = TextEditingController();

  /// True while signing in; prevents double taps.
  bool _busy = false;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Checks the form, signs in, then opens the next page.
  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<ShopModel>().signIn(_email.text, _password.text);
      if (mounted) finishAuth(context, widget.from);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, errorMessage(error, 'Couldn’t sign in. Try again.'));
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: AuthScaffold(
        eyebrow: 'Welcome back',
        title: 'Sign In to BuySmart',
        subtitle: 'Track orders, manage addresses, and save favorites.',
        fields: [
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
            hint: 'Enter your password',
            validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
            onSubmitted: _submit,
            labelAction: TextLink(
              'Forgot password?',
              onPressed: () =>
                  context.push(authPath('/forgot-password', widget.from)),
            ),
          ),
          const SizedBox(height: Gap.lg),
          PillButton(label: 'Sign In', busy: _busy, onPressed: _submit),
        ],
        switchPrompt: 'New to BuySmart?',
        switchLabel: 'Create Account',
        onSwitch: () =>
            context.pushReplacement(authPath('/register', widget.from)),
      ),
    );
  }
}
