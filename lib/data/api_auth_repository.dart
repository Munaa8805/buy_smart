import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import 'api_client.dart';
import 'repositories.dart';

/// Sign-in and account details through the REST API. The API has no username,
/// so that is kept on the phone.
class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._api, this._prefs);

  /// Sends the requests and keeps the tokens.
  final ApiClient _api;

  /// The phone's small key-value storage.
  final SharedPreferences _prefs;

  /// Storage key for the signed-in user.
  static const _userKey = 'api_user';

  /// Storage key for the username, which only the phone knows.
  static String _extrasKey(String email) => 'profile:$email';

  /// Passes the callback on to the API client.
  @override
  set onSessionExpired(VoidCallback callback) =>
      _api.onSessionExpired = callback;

  /// Reads the user saved at the last sign-in.
  @override
  Future<AppUser?> currentUser() async {
    final raw = _prefs.getString(_userKey);
    if (raw == null) {
      // On iPhone the tokens outlive the app, so a new install clears them.
      await _api.endSession();
      return null;
    }
    if (!await _api.restoreSession()) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Checks the email and password with the server.
  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final answer = await _api.send(
      'POST',
      '/auth/login',
      body: {'email': _clean(email), 'password': password},
      signedIn: false,
    );
    return _startSession(answer);
  }

  /// Creates the account on the server.
  @override
  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final handle = username.trim();
    final answer = await _api.send(
      'POST',
      '/auth/register',
      body: {
        'name': _displayName(handle),
        'email': _clean(email),
        'password': password,
      },
      signedIn: false,
    );
    await _saveUsername(_clean(email), handle);
    final data = answer['data'] as Map<String, dynamic>;
    if (data['accessToken'] == null) throw const EmailNotVerifiedException();
    return _startSession(answer);
  }

  /// Downloads the account details.
  @override
  Future<AppUser> fetchUser() async =>
      _userIn(await _api.send('GET', '/auth/me'));

  /// Sends the details to the server and keeps the username on the phone.
  @override
  Future<AppUser> updateUser(AppUser user) async {
    final answer = await _api.send(
      'PATCH',
      '/auth/me',
      body: {
        'name': user.name,
        // Null removes the number.
        'phone': user.phone.isEmpty ? null : user.phone,
        if (user.address case final address?)
          'address': profileAddressToApi(address),
      },
    );
    await _saveUsername(user.email, user.username);
    return _userIn(answer);
  }

  /// Asks the server to send the email. It doesn't say whether the account
  /// exists.
  @override
  Future<void> sendPasswordReset(String email) => _api.send(
    'POST',
    '/auth/forgot-password',
    body: {'email': _clean(email)},
    signedIn: false,
  );

  /// Sends the code and the new password to the server.
  @override
  Future<void> resetPassword({
    required String code,
    required String password,
  }) => _api.send(
    'POST',
    '/auth/reset-password',
    body: {'token': resetToken(code), 'password': password},
    signedIn: false,
  );

  /// Forgets the session, then tells the server without waiting for it.
  @override
  Future<void> signOut() async {
    await _prefs.remove(_userKey);
    final refresh = await _api.endSession();
    if (refresh == null) return;
    unawaited(
      _api
          .send(
            'POST',
            '/auth/logout',
            body: {'refreshToken': refresh},
            signedIn: false,
          )
          .then<void>(
            (_) {},
            onError: (Object error) => debugPrint('Sign-out failed: $error'),
          ),
    );
  }

  /// Saves the tokens and the user from a sign-in [answer].
  Future<AppUser> _startSession(Map<String, dynamic> answer) async {
    final data = answer['data'] as Map<String, dynamic>;
    await _api.startSession(data);
    return _userIn(answer);
  }

  /// Reads and saves the user in an [answer].
  Future<AppUser> _userIn(Map<String, dynamic> answer) {
    final data = answer['data'] as Map<String, dynamic>;
    return _saveUser(data['user'] as Map<String, dynamic>);
  }

  /// Adds the username to the server's details, and saves the result.
  Future<AppUser> _saveUser(Map<String, dynamic> json) async {
    final name = json['name'] as String;
    final email = json['email'] as String;
    final raw = _prefs.getString(_extrasKey(email));
    final extras = raw == null
        ? const <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    final user = AppUser(
      name: name,
      username: extras['username'] as String? ?? _username(name, email),
      email: email,
      // Older versions of the app kept the number on the phone.
      phone: json['phone'] as String? ?? extras['phone'] as String? ?? '',
      address: switch (json['address']) {
        final Map<String, dynamic> address => profileAddressFromApi(
          address,
          recipient: name,
        ),
        _ => null,
      },
    );
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    return user;
  }

  /// Keeps the username, which the server has no place for.
  Future<void> _saveUsername(String email, String username) =>
      _prefs.setString(_extrasKey(email), jsonEncode({'username': username}));

  /// The server stores emails in lower case.
  static String _clean(String email) => email.trim().toLowerCase();

  /// `alex_mercer` becomes `Alex Mercer`.
  static String _displayName(String handle) {
    final name = handle
        .split(RegExp(r'[._+\-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
    // The server needs at least two characters.
    return name.length < 2 ? handle : name;
  }

  /// `Alex Mercer` becomes `alex_mercer`. Names in other alphabets use the
  /// first part of the email.
  static String _username(String name, String email) {
    final handle = name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return handle.length < 3 ? email.split('@').first : handle;
  }
}

/// Turns an [Address] into the API's form for account details.
Map<String, dynamic> profileAddressToApi(Address address) => {
  'streetAddress': address.street,
  if (address.apartment.isNotEmpty) 'aptSuite': address.apartment,
  'city': address.city,
  if (address.state.isNotEmpty) 'state': address.state,
  if (address.zip.isNotEmpty) 'zipCode': address.zip,
  'country': address.country,
};

/// Turns the address in the API's account details into an [Address]. It has
/// no recipient, so that is given separately.
Address profileAddressFromApi(
  Map<String, dynamic> json, {
  required String recipient,
}) => Address(
  recipient: recipient,
  street: json['streetAddress'] as String,
  apartment: json['aptSuite'] as String? ?? '',
  city: json['city'] as String,
  state: json['state'] as String? ?? '',
  zip: json['zipCode'] as String? ?? '',
  country: json['country'] as String,
);

/// Finds the code in [text], which can be the code or the whole link from the
/// reset email.
String resetToken(String text) {
  final value = text.trim();
  final link = Uri.tryParse(value);
  if (link == null || !link.hasScheme) return value;
  return link.queryParameters['token'] ??
      link.pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => value);
}
