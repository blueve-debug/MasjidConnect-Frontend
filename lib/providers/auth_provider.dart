import 'package:flutter/material.dart';
import '../core/session_store.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();
  final UserService _userService = UserService();
  final SessionStore _session = SessionStore.instance;

  bool _loading = false;
  String? _error;
  List<NotificationItem> _notifications = [];
  List<MasjidModel> _followingMasjids = [];
  List<PostModel> _savedPosts = [];

  AuthProvider() {
    _session.onSessionExpired = _onSessionExpired;
  }

  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _session.isLoggedIn;
  UserModel? get user => _session.user;
  String get selectedCity => _session.selectedCity;
  String get language => _session.language;
  List<NotificationItem> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.read).length;
  List<MasjidModel> get followingMasjids => _followingMasjids;
  List<PostModel> get savedPosts => _savedPosts;

  void _onSessionExpired() {
    _notifications = [];
    _followingMasjids = [];
    _savedPosts = [];
    notifyListeners();
  }

  Future<bool> restoreSession() async {
    await _session.init();
    if (!_session.isLoggedIn) return false;
    try {
      final me = await _userService.getMe();
      await _session.updateUser(me);
      await loadNotifications();
      return true;
    } catch (_) {
      // If token expired and refresh failed, SessionStore.expireSession() already cleared and redirected.
      return false;
    }
  }

  Future<void> refreshProfile() async {
    if (!_session.isLoggedIn) return;
    try {
      final me = await _userService.getMe();
      await _session.updateUser(me);
    } catch (_) {}
  }

  Future<bool> login(String phone, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _auth.login(phone: phone, password: password);
      await _session.saveSession(
        accessToken: res.accessToken,
        refreshToken: res.refreshToken,
        user: res.user,
      );
      if (res.user.city != null && res.user.city!.isNotEmpty) {
        await _session.setSelectedCity(res.user.city!);
      }
      await loadNotifications();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
    String? email,
    String? city,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _auth.register(
        name: name,
        phone: phone,
        password: password,
        email: email,
        city: city,
      );
      await _session.saveSession(
        accessToken: res.accessToken,
        refreshToken: res.refreshToken,
        user: res.user,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> requestLoginOtp(String phone) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      return await _auth.requestLoginOtp(phone);
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyLoginOtp(String phone, String code) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _auth.verifyLoginOtp(phone: phone, code: code);
      await _session.saveSession(
        accessToken: res.accessToken,
        refreshToken: res.refreshToken,
        user: res.user,
      );
      await loadNotifications();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> forgotPassword(String phone) async {
    _error = null;
    try {
      return await _auth.forgotPassword(phone);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  Future<bool> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    _error = null;
    try {
      await _auth.resetPassword(
        phone: phone,
        code: code,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? city,
    bool? anonymousByDefault,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await _userService.updateMe(
        name: name,
        email: email,
        city: city,
        anonymousByDefault: anonymousByDefault,
      );
      await _session.updateUser(updated);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadNotifications() async {
    if (!_session.isLoggedIn) return;
    try {
      _notifications = await _userService.getNotifications();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markAllNotificationsRead() async {
    try {
      await _userService.markAllNotificationsRead();
      for (final n in _notifications) {
        n.read = true;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadFollowing() async {
    if (!_session.isLoggedIn) return;
    try {
      _followingMasjids = await _userService.getFollowingMasjids();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadSavedPosts() async {
    if (!_session.isLoggedIn) return;
    try {
      _savedPosts = await _userService.getSavedPosts();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setLanguage(String lang) async {
    await _session.setLanguage(lang);
    notifyListeners();
  }

  Future<void> setCity(String city) async {
    await _session.setSelectedCity(city);
    notifyListeners();
  }

  Future<void> logout() async {
    final rt = _session.refreshToken;
    if (rt != null && rt.isNotEmpty) {
      try {
        await _auth.logout(rt);
      } catch (_) {}
    }
    await _session.clearSession();
    _onSessionExpired();
  }
}
