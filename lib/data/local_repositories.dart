import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/product.dart';
import 'repositories.dart';
import 'sample_data.dart';

class LocalProductRepository implements ProductRepository {
  const LocalProductRepository();

  @override
  Future<List<Product>> fetchProducts() async => sampleProducts;
}

/// Simulated sign-in: any well-formed email and password is accepted, and the
/// password is never stored.
class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _sessionKey = 'session';

  String _userKey(String email) => 'user:$email';

  @override
  Future<AppUser?> currentUser() async {
    final raw = _prefs.getString(_sessionKey);
    return raw == null ? null : _decode(raw);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    final saved = _prefs.getString(_userKey(key));
    final AppUser user;
    if (saved != null) {
      user = _decode(saved);
    } else if (key == demoUser.email) {
      user = demoUser;
    } else {
      final handle = key.split('@').first;
      user = AppUser(name: _displayName(handle), username: handle, email: key);
    }
    await _startSession(user);
    return user;
  }

  @override
  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final handle = username.trim();
    final user = AppUser(
      name: _displayName(handle),
      username: handle,
      email: email.trim().toLowerCase(),
    );
    await _prefs.setString(_userKey(user.email), jsonEncode(user.toJson()));
    await _startSession(user);
    return user;
  }

  @override
  Future<void> signOut() => _prefs.remove(_sessionKey);

  Future<void> _startSession(AppUser user) =>
      _prefs.setString(_sessionKey, jsonEncode(user.toJson()));

  AppUser _decode(String raw) =>
      AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  /// `alex_mercer` becomes `Alex Mercer`.
  String _displayName(String handle) => handle
      .split(RegExp(r'[._+\-]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

class LocalAccountRepository implements AccountRepository {
  const LocalAccountRepository(this._prefs);

  final SharedPreferences _prefs;

  String _key(String? email) => 'account:${email ?? 'guest'}';

  @override
  Future<AccountData> load(String? email) async {
    final raw = _prefs.getString(_key(email));
    if (raw != null) {
      return AccountData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    return email == demoUser.email ? demoAccount() : AccountData();
  }

  @override
  Future<void> save(String? email, AccountData data) =>
      _prefs.setString(_key(email), jsonEncode(data.toJson()));
}

/// Always succeeds after a short pause. No money moves.
class SimulatedPaymentGateway implements PaymentGateway {
  const SimulatedPaymentGateway({
    this.delay = const Duration(milliseconds: 900),
  });

  final Duration delay;

  @override
  Future<void> charge({required int cents, required PaymentCard card}) =>
      Future<void>.delayed(delay);
}
