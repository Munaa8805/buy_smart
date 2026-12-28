import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// An answer from the server saying that a request failed.
class ApiException implements Exception {
  const ApiException(this.status, this.message);

  /// The HTTP status code, such as 404.
  final int status;

  /// The server's explanation, written for people.
  final String message;

  /// Text for the debug log.
  @override
  String toString() => 'ApiException($status): $message';
}

/// Thrown when the shopper was signed out while a request was running.
class SessionEndedException extends ApiException {
  const SessionEndedException()
    : super(401, 'Your session has expired. Sign in again.');
}

/// The text to show for [error]; [fallback] when there is nothing better.
String errorMessage(Object error, String fallback) => switch (error) {
  ApiException(:final status, :final message) when status < 500 => message,
  http.ClientException() ||
  TimeoutException() => 'No connection. Check your internet and try again.',
  _ => fallback,
};

/// Sends requests to the BuySmart REST API and keeps the shopper signed in.
///
/// The API gives out two keys. The access token goes with each request and
/// lasts 15 minutes. The refresh token gets a new pair, and works only once.
class ApiClient {
  ApiClient(this._http);

  /// Sends the requests.
  final http.Client _http;

  /// The phone's encrypted storage (Keychain or Keystore).
  static const _storage = FlutterSecureStorage();

  /// Storage key for the tokens.
  static const _tokensKey = 'api_tokens';

  /// Start of every address.
  static const _baseUrl = 'https://countries-restapi.munaa.dev/api/v1';

  /// How long to wait for an answer.
  static const _timeout = Duration(seconds: 15);

  /// The keys of the signed-in shopper, or null for a guest.
  ({String access, String refresh})? _tokens;

  /// Goes up at each sign-in and sign-out, so that an old request never
  /// continues with another shopper's keys.
  int _session = 0;

  /// The refresh that is running, shared by every request that needs it.
  Future<void>? _refreshing;

  /// Runs when the server no longer accepts the session.
  VoidCallback? onSessionExpired;

  /// Reads the saved tokens. Returns whether there were any.
  Future<bool> restoreSession() async {
    try {
      final raw = await _storage.read(key: _tokensKey);
      if (raw == null) return false;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _tokens = (
        access: json['access'] as String,
        refresh: json['refresh'] as String,
      );
      return true;
    } on Exception catch (error) {
      // Unreadable, for example after moving to a new phone.
      debugPrint('Reading the session failed: $error');
      return false;
    }
  }

  /// Uses and saves the tokens in [data], the answer to a sign-in.
  Future<void> startSession(Map<String, dynamic> data) {
    _session++;
    return _saveTokens(data);
  }

  /// Forgets the tokens and returns the old refresh token.
  Future<String?> endSession() async {
    final refresh = _tokens?.refresh;
    _session++;
    _tokens = null;
    await _storage.delete(key: _tokensKey);
    return refresh;
  }

  /// Sends a request and returns the whole answer. Throws [ApiException] when
  /// the server refuses it. [signedIn] adds the shopper's access token.
  Future<Map<String, dynamic>> send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool signedIn = true,
  }) async {
    final session = _session;
    final token = signedIn ? _tokens?.access : null;
    var response = await _request(method, path, query, body, token);
    if (response.statusCode == 401 && token != null) {
      // Another request may already have fetched new tokens.
      if (session == _session && _tokens?.access == token) {
        await (_refreshing ??= _refresh());
      }
      if (session != _session) throw const SessionEndedException();
      response = await _request(method, path, query, body, _tokens?.access);
    }
    return _decode(response);
  }

  /// Gets every page of a list.
  Future<List<Map<String, dynamic>>> getAll(
    String path, {
    bool signedIn = true,
  }) async {
    final items = <Map<String, dynamic>>[];
    var hasNextPage = true;
    for (var page = 1; hasNextPage; page++) {
      final answer = await send(
        'GET',
        path,
        // 100 is the most the API returns at once.
        query: {'page': '$page', 'limit': '100'},
        signedIn: signedIn,
      );
      final batch = (answer['data'] as List).cast<Map<String, dynamic>>();
      items.addAll(batch);
      final pagination = answer['pagination'] as Map<String, dynamic>?;
      hasNextPage = batch.isNotEmpty && pagination?['hasNextPage'] == true;
    }
    return items;
  }

  /// Sends one request without looking at the answer.
  Future<http.Response> _request(
    String method,
    String path,
    Map<String, String>? query,
    Object? body,
    String? token,
  ) async {
    final request = http.Request(
      method,
      Uri.parse('$_baseUrl$path').replace(queryParameters: query),
    );
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    // Covers both connecting and downloading.
    return _http.send(request).then(http.Response.fromStream).timeout(_timeout);
  }

  /// Reads the answer, or throws the server's error.
  Map<String, dynamic> _decode(http.Response response) {
    final ok = response.statusCode >= 200 && response.statusCode < 300;
    if (ok && response.bodyBytes.isEmpty) return const {};
    final Map<String, dynamic> json;
    try {
      // Decoded as UTF-8, whatever the response headers say.
      json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } on Object {
      // Not from the API itself, such as a web page from a proxy.
      throw ApiException(response.statusCode, 'The server didn’t answer.');
    }
    if (ok && json['success'] != false) return json;
    // The first field problem says more than "Validation failed".
    final errors = json['errors'] as List? ?? const [];
    final first = errors.isEmpty ? null : errors.first;
    throw ApiException(
      response.statusCode,
      '${(first is Map ? first['message'] : null) ?? json['message']}',
    );
  }

  /// Swaps the refresh token for new tokens, or ends the session.
  Future<void> _refresh() async {
    final session = _session;
    try {
      final response = await _request('POST', '/auth/refresh-token', null, {
        'refreshToken': _tokens?.refresh,
      }, null);
      if (session != _session) return;
      if (response.statusCode == 401 || response.statusCode == 403) {
        await endSession();
        onSessionExpired?.call();
        return;
      }
      await _saveTokens(_decode(response)['data'] as Map<String, dynamic>);
    } finally {
      _refreshing = null;
    }
  }

  /// Uses the tokens in [data] and writes them to encrypted storage.
  Future<void> _saveTokens(Map<String, dynamic> data) {
    final access = data['accessToken'] as String;
    final refresh = data['refreshToken'] as String;
    _tokens = (access: access, refresh: refresh);
    return _storage.write(
      key: _tokensKey,
      value: jsonEncode({'access': access, 'refresh': refresh}),
    );
  }
}
