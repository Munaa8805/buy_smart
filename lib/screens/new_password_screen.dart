import 'package:flutter/material.dart';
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

/// The page for choosing a new password after a reset link.
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, this.from});

  /// Page to open after signing in.
  final String? from;

  /// Creates the state that holds this widget's changing data.
  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

/// Holds what is typed and whether the password was changed.
class _NewPasswordScreenState extends State<NewPasswordScreen> {
  /// Used to check both fields together.
  final _form = GlobalKey<FormState>();

  /// Pasted link or code from the reset email.
  final _code = TextEditingController();

  /// Typed new password.
  final _password = TextEditingController();

  /// The same password, typed again.
  final _confirm = TextEditingController();

  /// True while saving; prevents double taps.
  bool _busy = false;

  /// True once the password was changed.
  bool _done = false;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Checks the form, changes the password, then shows the confirmation.
  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<ShopModel>().resetPassword(_code.text, _password.text);
      if (mounted) setState(() => _done = true);
    } on Exception catch (error) {
      if (mounted) {
        showMessage(
          context,
          errorMessage(error, 'Couldn’t update the password. Try again.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Goes to the sign-in page.
    void signIn() => returnToLogin(context, widget.from);

    return Form(
      key: _form,
      child: AuthScaffold(
        eyebrow: 'Create New Password',
        title: 'Set a New Password',
        subtitle:
            'Paste the link or code from the reset email, then choose a '
            'password with letters and numbers.',
        fields: [
          LabeledField(
            label: 'Reset Code',
            controller: _code,
            hint: 'Link or code from the email',
            icon: Symbols.key,
            validator: (v) =>
                Validators.required(v, 'Paste the code from the email'),
          ),
          const SizedBox(height: Gap.sm),
          PasswordField(
            label: 'New Password',
            controller: _password,
            hint: '8+ letters and numbers',
          ),
          const SizedBox(height: Gap.sm),
          PasswordField(
            label: 'Confirm Password',
            controller: _confirm,
            hint: 'Re-enter your password',
            icon: Symbols.lock_reset,
            validator: (value) => value == _password.text
                ? null
                : 'Passwords do not match. Please check and try again.',
            onSubmitted: _submit,
          ),
          const SizedBox(height: Gap.lg),
          PillButton(label: 'Update Password', busy: _busy, onPressed: _submit),
        ],
        notice: _done
            ? AuthNotice(
                icon: Symbols.check_circle,
                color: AppColors.success,
                title: 'Password Updated',
                message:
                    'Your BuySmart password has been changed. You can now '
                    'sign in with your new credentials.',
                action: PillButton(label: 'Sign In Now', onPressed: signIn),
              )
            : null,
        switchPrompt: 'Remembered your password?',
        switchLabel: 'Sign In',
        onSwitch: signIn,
      ),
    );
  }
}
