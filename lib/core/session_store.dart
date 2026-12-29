import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Global navigator key used to redirect to the login screen from anywhere
/// (e.g., when an API call detects that the session/token has expired).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class SessionStore extends ChangeNotifier {
  SessionStore._();
  static final SessionStore instance = SessionStore._();

  static const _kAccessToken = 'mc_access_token';
  static const _kRefreshToken = 'mc_refresh_token';
  static const _kUserJson = 'mc_user_json';
  static const _kCity = 'mc_selected_city';
  static const _kLanguage = 'mc_language';
  static const _kOnboardingDone = 'mc_onboarding_done';

  SharedPreferences? _prefs;
  String? _accessToken;
  String? _refreshToken;
  UserModel? _user;
  String _selectedCity = 'Ghaziabad';
  String _language = 'English';
  bool _onboardingDone = false;
  bool _initialized = false;
  bool _redirectingToLogin = false;

  /// Optional callback invoked when session expires so AuthProvider can reset.
  VoidCallback? onSessionExpired;

  bool get initialized => _initialized;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  UserModel? get user => _user;
  String get selectedCity => _selectedCity;
  String get language => _language;
  bool get onboardingDone => _onboardingDone;

  bool get isLoggedIn =>
      _accessToken != null &&
      _accessToken!.isNotEmpty &&
      _user != null;

  /// Checks whether a JWT access token's `exp` claim is expired (with 15s skew).
  bool isTokenExpired([String? token]) {
    final t = token ?? _accessToken;
    if (t == null || t.isEmpty) return true;
    try {
      final parts = t.split('.');
      if (parts.length != 3) return false;
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (payload is Map && payload['exp'] is num) {
        final expMs = (payload['exp'] as num).toInt() * 1000;
        return DateTime.now().millisecondsSinceEpoch >= expMs - 15000;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _accessToken = _prefs?.getString(_kAccessToken);
    _refreshToken = _prefs?.getString(_kRefreshToken);
    _selectedCity = _prefs?.getString(_kCity) ?? 'Ghaziabad';
    _language = _prefs?.getString(_kLanguage) ?? 'English';
    _onboardingDone = _prefs?.getBool(_kOnboardingDone) ?? false;

    final rawUser = _prefs?.getString(_kUserJson);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        _user = UserModel.fromJson(
          jsonDecode(rawUser) as Map<String, dynamic>,
        );
      } catch (_) {
        _user = null;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    UserModel? user,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    if (user != null) _user = user;
    _redirectingToLogin = false;

    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setString(_kAccessToken, accessToken);
    await p.setString(_kRefreshToken, refreshToken);
    if (_user != null) {
      await p.setString(_kUserJson, jsonEncode(_user!.toJson()));
    }
    await p.setBool(_kOnboardingDone, true);
    _onboardingDone = true;
    notifyListeners();
  }

  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _redirectingToLogin = false;

    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setString(_kAccessToken, accessToken);
    await p.setString(_kRefreshToken, refreshToken);
    notifyListeners();
  }

  Future<void> updateUser(UserModel user) async {
    _user = user;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setString(_kUserJson, jsonEncode(user.toJson()));
    notifyListeners();
  }

  Future<void> setSelectedCity(String city) async {
    _selectedCity = city;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setString(_kCity, city);
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setString(_kLanguage, lang);
    notifyListeners();
  }

  Future<void> setOnboardingDone([bool done = true]) async {
    _onboardingDone = done;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setBool(_kOnboardingDone, done);
    notifyListeners();
  }

  Future<void> clearSession() async {
    _accessToken = null;
    _refreshToken = null;
    _user = null;
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.remove(_kAccessToken);
    await p.remove(_kRefreshToken);
    await p.remove(_kUserJson);
    notifyListeners();
  }

  /// Clears stored tokens and redirects the user straight to the login page.
  Future<void> expireSession({bool showMessage = true}) async {
    final hadSession = _accessToken != null || _user != null;
    await clearSession();
    onSessionExpired?.call();

    if (_redirectingToLogin) return;
    _redirectingToLogin = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = rootNavigatorKey.currentState;
      if (nav != null) {
        nav.pushNamedAndRemoveUntil('/auth', (route) => false);
        if (showMessage && hadSession) {
          final ctx = rootNavigatorKey.currentContext;
          if (ctx != null && ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('Session expired. Please login again.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
      Future.delayed(const Duration(seconds: 2), () {
        _redirectingToLogin = false;
      });
    });
  }
}
