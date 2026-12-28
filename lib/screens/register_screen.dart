import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../data/api_client.dart';
import '../data/repositories.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../validators.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';

/// The page for creating an account.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.from});

  /// Page to open after registering.
  final String? from;

  /// Creates the state that holds this widget's changing data.
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

/// Holds what is typed and whether registration is running.
class _RegisterScreenState extends State<RegisterScreen> {
  /// Used to check all fields together.
  final _form = GlobalKey<FormState>();

  /// Typed username.
  final _username = TextEditingController();

  /// Typed email.
  final _email = TextEditingController();

  /// Typed password.
  final _password = TextEditingController();

  /// True while registering; prevents double taps.
  bool _busy = false;

  /// True once the account exists but its email has to be confirmed first.
  bool _confirmEmail = false;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Checks the form, creates the account, then opens the next page.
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
    } on EmailNotVerifiedException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _confirmEmail = true;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(
        context,
        errorMessage(error, 'Couldn’t create the account. Try again.'),
      );
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Goes to the sign-in page.
    void signIn() => context.pushReplacement(authPath('/login', widget.from));

    return Form(
      key: _form,
      child: AuthScaffold(
        eyebrow: 'Join BuySmart',
        title: 'Create Your Account',
        subtitle: 'Get faster checkout, restock alerts, and member pricing.',
        fields: [
          LabeledField(
            label: 'Username',
            controller: _username,
            hint: 'alex_mercer',
            icon: Symbols.alternate_email,
            autofillHints: const [AutofillHints.username],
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
            hint: '8+ letters and numbers',
            onSubmitted: _submit,
          ),
          const SizedBox(height: Gap.lg),
          PillButton(label: 'Create Account', busy: _busy, onPressed: _submit),
        ],
        notice: _confirmEmail
            ? AuthNotice(
                icon: Symbols.mark_email_read,
                title: 'Check Your Inbox',
                message:
                    'Open the link we sent to ${_email.text.trim()} to confirm '
                    'your email. Then sign in.',
                action: PillButton(label: 'Sign In', onPressed: signIn),
              )
            : null,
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
