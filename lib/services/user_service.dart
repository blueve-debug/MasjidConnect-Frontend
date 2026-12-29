import '../core/api_client.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class UserService {
  final ApiClient _client = ApiClient.instance;

  Future<UserModel> getMe() async {
    final data = await _client.get('/app/me');
    return UserModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<UserModel> updateMe({
    String? name,
    String? email,
    String? city,
    String? avatarUrl,
    bool? anonymousByDefault,
  }) async {
    final data = await _client.patch(
      '/app/me',
      body: {
        if (name != null) 'name': name,
        if (email != null) 'email': email,
        if (city != null) 'city': city,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (anonymousByDefault != null)
          'anonymousByDefault': anonymousByDefault,
      },
    );
    return UserModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<void> changePhone({
    required String password,
    required String phone,
  }) async {
    await _client.post(
      '/app/me/change-phone',
      body: {'password': password, 'phone': phone},
    );
  }

  Future<void> deleteAccount(String password) async {
    await _client.delete('/app/me', body: {'password': password});
  }

  Future<List<MasjidModel>> getFollowingMasjids() async {
    final data = await _client.get('/app/me/following');
    if (data is Map && data['masjids'] is List) {
      return (data['masjids'] as List)
          .whereType<Map<String, dynamic>>()
          .map(MasjidModel.fromJson)
          .toList();
    }
    return [];
  }

  Future<List<PostModel>> getSavedPosts({String? type}) async {
    final data = await _client.get(
      '/app/me/saved',
      query: {if (type != null) 'type': type},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(PostModel.fromJson)
        .toList();
  }

  Future<List<NotificationItem>> getNotifications() async {
    final data = await _client.get('/app/notifications');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(NotificationItem.fromJson)
        .toList();
  }

  Future<void> markAllNotificationsRead() async {
    await _client.post('/app/notifications/read');
  }

  Future<void> markNotificationRead(int id) async {
    await _client.post('/app/notifications/$id/read');
  }

  Future<List<String>> getMutedNotificationTypes() async {
    final data = await _client.get('/app/notifications/preferences');
    if (data is Map && data['mutedTypes'] is List) {
      return (data['mutedTypes'] as List).map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<void> updateMutedNotificationTypes(List<String> mutedTypes) async {
    await _client.put(
      '/app/notifications/preferences',
      body: {'mutedTypes': mutedTypes},
    );
  }

  Future<Map<String, dynamic>> uploadFile(
    String filePath, {
    bool isPrivate = false,
  }) async {
    final data = await _client.uploadFile(
      '/app/uploads',
      filePath,
      query: {if (isPrivate) 'private': 'true'},
    );
    return (data as Map<String, dynamic>?) ?? {};
  }
}
