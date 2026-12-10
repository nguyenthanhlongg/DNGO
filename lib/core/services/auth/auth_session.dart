import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_config.dart';

const _expiryKey = 'auth_token_expires_at';
final _pendingRefreshes = <String, Future<String?>>{};

Future<void> saveSessionTokens(
  String token, {
  String? refreshToken,
  int? expiresIn,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await _writeTokens(prefs, token, refreshToken, expiresIn);
}

Future<void> _writeTokens(
  SharedPreferences prefs,
  String token,
  String? refreshToken,
  int? expiresIn,
) async {
  if (refreshToken != null && expiresIn != null) {
    await Future.wait([
      prefs.setString(AppConfig.tokenKey, token),
      prefs.setString(AppConfig.refreshTokenKey, refreshToken),
      prefs.setInt(
        _expiryKey,
        DateTime.now().add(Duration(seconds: expiresIn)).millisecondsSinceEpoch,
      ),
    ]);
  } else {
    await Future.wait([
      prefs.setString(AppConfig.tokenKey, token),
      prefs.remove(AppConfig.refreshTokenKey),
      prefs.remove(_expiryKey),
    ]);
  }
}

Future<void> clearSessionTokens() async {
  final prefs = await SharedPreferences.getInstance();
  await _clearTokens(prefs);
}

Future<void> _clearTokens(SharedPreferences prefs) async {
  await Future.wait([
    prefs.remove(AppConfig.tokenKey),
    prefs.remove(AppConfig.refreshTokenKey),
    prefs.remove(_expiryKey),
  ]);
}

Future<String?> readSessionToken({String? rejectedToken}) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString(AppConfig.tokenKey);
  final refreshToken = prefs.getString(AppConfig.refreshTokenKey);
  final expiresAt = prefs.getInt(_expiryKey);
  if (token == null || refreshToken == null || expiresAt == null) {
    return token == rejectedToken ? null : token;
  }
  if (rejectedToken != null && token != rejectedToken) return null;
  final now = DateTime.now().millisecondsSinceEpoch;
  if (rejectedToken == null && expiresAt - now > 60000) return token;

  final refreshed = await _pendingRefreshes.putIfAbsent(
    token,
    () => _refreshSession(
      prefs,
      token,
      refreshToken,
    ).whenComplete(() => _pendingRefreshes.remove(token)),
  );
  if (refreshed != null) return refreshed;

  final currentToken = prefs.getString(AppConfig.tokenKey);
  if (currentToken != token) return null;
  return rejectedToken == null &&
          expiresAt > DateTime.now().millisecondsSinceEpoch
      ? token
      : null;
}

Future<String?> _refreshSession(
  SharedPreferences prefs,
  String token,
  String refreshToken,
) async {
  try {
    final response = await http
        .post(
          Uri.parse(AppConfig.instance.getApiUrl('/auth/refresh')),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refresh_token': refreshToken}),
        )
        .timeout(Duration(milliseconds: AppConfig.connectTimeout));
    if (prefs.getString(AppConfig.tokenKey) != token ||
        prefs.getString(AppConfig.refreshTokenKey) != refreshToken) {
      return null;
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      await _clearTokens(prefs);
      return null;
    }
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) return null;
    final newToken = data['token'];
    final newRefreshToken = data['refresh_token'];
    final expiresIn = data['expires_in'];
    if (newToken is! String ||
        newRefreshToken is! String ||
        expiresIn is! int) {
      return null;
    }
    await _writeTokens(prefs, newToken, newRefreshToken, expiresIn);
    return newToken;
  } on TimeoutException {
    return null;
  } on http.ClientException {
    return null;
  } on FormatException {
    return null;
  }
}
