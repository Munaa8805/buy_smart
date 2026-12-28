import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import 'repositories.dart';

/// Keeps each account's data on the phone. For the guest and for cards and
/// addresses this is the only copy; the rest is a copy of the server's data,
/// so the app has something to show while it loads.
class LocalAccountRepository implements AccountRepository {
  const LocalAccountRepository(this._prefs);

  /// The phone's small key-value storage.
  final SharedPreferences _prefs;

  /// Storage key for an account's data, or the guest's when [email] is null.
  static String _key(String? email) => 'account:${email ?? 'guest'}';

  /// Returns the saved data, or an empty account.
  @override
  Future<AccountData> load(String? email) async {
    final raw = _prefs.getString(_key(email));
    return raw == null
        ? AccountData()
        : AccountData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Writes [data] to the phone.
  @override
  Future<void> save(String? email, AccountData data) =>
      _prefs.setString(_key(email), jsonEncode(data.toJson()));
}

/// Always succeeds after a short pause. No money moves.
class SimulatedPaymentGateway implements PaymentGateway {
  const SimulatedPaymentGateway({
    this.delay = const Duration(milliseconds: 900),
  });

  /// How long a pretend payment or refund takes.
  final Duration delay;

  /// Waits for [delay], then succeeds.
  @override
  Future<void> charge({required int cents, required PaymentCard card}) =>
      Future<void>.delayed(delay);

  /// Waits for [delay], then succeeds.
  @override
  Future<void> refund({required String orderId}) => Future<void>.delayed(delay);
}
