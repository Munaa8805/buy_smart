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

/// The page that asks for an email and sends a password reset link.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.from});

  /// Page to open after signing in.
  final String? from;

  /// Creates the state that holds this widget's changing data.
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

/// Holds what is typed and where the link was sent.
class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  /// Used to check the field.
  final _form = GlobalKey<FormState>();

  /// Typed email.
  final _email = TextEditingController();

  /// Email the link was sent to, or null before sending.
  String? _sentTo;

  /// True while sending; prevents double taps.
  bool _busy = false;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  /// Checks the email, sends the link, then shows the confirmation.
  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final email = _email.text.trim();
    setState(() => _busy = true);
    try {
      await context.read<ShopModel>().sendPasswordReset(email);
      if (mounted) setState(() => _sentTo = email);
    } on Exception catch (error) {
      if (mounted) {
        showMessage(
          context,
          errorMessage(error, 'Couldn’t send the link. Try again.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final sentTo = _sentTo;
    return Form(
      key: _form,
      child: AuthScaffold(
        eyebrow: 'Account Recovery',
        title: 'Reset Your Password',
        subtitle:
            'Enter the email associated with your BuySmart account and we '
            'will send a reset link.',
        fields: [
          LabeledField(
            label: 'Email',
            controller: _email,
            hint: 'alex@buysmart.app',
            icon: Symbols.mail,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onSubmitted: _submit,
          ),
          const SizedBox(height: Gap.lg),
          PillButton(label: 'Send Reset Link', busy: _busy, onPressed: _submit),
        ],
        notice: sentTo == null
            ? null
            : AuthNotice(
                icon: Symbols.mark_email_read,
                title: 'Check Your Inbox',
                message:
                    'If $sentTo has an account, a password reset link is on '
                    'its way.',
                action: PillButton(
                  label: 'Set New Password',
                  onPressed: () => context.pushReplacement(
                    authPath('/new-password', widget.from),
                  ),
                ),
                secondary: TextLink(
                  'Try another email',
                  color: AppColors.onSurfaceVariant,
                  onPressed: () => setState(() => _sentTo = null),
                ),
              ),
        switchPrompt: 'Remembered your password?',
        switchLabel: 'Sign In',
        onSwitch: () => returnToLogin(context, widget.from),
      ),
    );
  }
}
