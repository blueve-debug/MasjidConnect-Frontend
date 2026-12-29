import '../core/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient _client = ApiClient.instance;

  Future<AuthSession> register({
    required String name,
    required String phone,
    required String password,
    String? email,
    String? city,
  }) async {
    final data = await _client.post(
      '/app/auth/register',
      auth: false,
      body: {
        'name': name,
        'phone': phone,
        'password': password,
        if (email != null && email.isNotEmpty) 'email': email,
        if (city != null && city.isNotEmpty) 'city': city,
      },
    );
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    final data = await _client.post(
      '/app/auth/login',
      auth: false,
      body: {'phone': phone, 'password': password},
    );
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  Future<String?> requestLoginOtp(String phone) async {
    final data = await _client.post(
      '/app/auth/otp/request',
      auth: false,
      body: {'phone': phone},
    );
    return data is Map ? data['devOtp']?.toString() : null;
  }

  Future<AuthSession> verifyLoginOtp({
    required String phone,
    required String code,
  }) async {
    final data = await _client.post(
      '/app/auth/otp/verify',
      auth: false,
      body: {'phone': phone, 'code': code},
    );
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  Future<String?> forgotPassword(String phone) async {
    final data = await _client.post(
      '/app/auth/password/forgot',
      auth: false,
      body: {'phone': phone},
    );
    return data is Map ? data['devOtp']?.toString() : null;
  }

  Future<void> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    await _client.post(
      '/app/auth/password/reset',
      auth: false,
      body: {'phone': phone, 'code': code, 'newPassword': newPassword},
    );
  }

  Future<void> logout(String refreshToken) async {
    await _client.post(
      '/app/auth/logout',
      auth: false,
      body: {'refreshToken': refreshToken},
    );
  }

  Future<void> logoutAll() async {
    await _client.post('/app/auth/logout-all');
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await _client.post(
      '/app/auth/change-password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    return (data as Map<String, dynamic>?) ?? {};
  }
}
