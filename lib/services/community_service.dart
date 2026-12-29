import '../core/api_client.dart';
import '../models/community_model.dart';

class CommunityService {
  final ApiClient _client = ApiClient.instance;

  Future<List<CommunityItemModel>> getCommunityItems({
    String? type,
    String? city,
  }) async {
    final data = await _client.get(
      '/app/community',
      query: {
        if (type != null && type.isNotEmpty) 'type': type,
        if (city != null && city.isNotEmpty) 'city': city,
      },
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(CommunityItemModel.fromJson)
        .toList();
  }

  Future<CommunityItemModel> createCommunityItem({
    required String type,
    required String title,
    required String body,
    required String city,
    String? contact,
    DateTime? eventAt,
    String? masjidId,
  }) async {
    final data = await _client.post(
      '/app/community',
      body: {
        'type': type,
        'title': title,
        'body': body,
        'city': city,
        if (contact != null && contact.isNotEmpty) 'contact': contact,
        if (eventAt != null) 'eventAt': eventAt.toIso8601String(),
        if (masjidId != null && masjidId.isNotEmpty) 'masjidId': masjidId,
      },
    );
    return CommunityItemModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<CommunityItemModel>> getMyCommunityItems() async {
    final data = await _client.get('/app/community/mine');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(CommunityItemModel.fromJson)
        .toList();
  }

  Future<void> expressInterest(String id) async {
    await _client.post('/app/community/$id/interest');
  }

  Future<void> closeItem(String id) async {
    await _client.post('/app/community/$id/close');
  }

  Future<List<GroupModel>> getGroups({String? city}) async {
    final data = await _client.get(
      '/app/groups',
      query: {if (city != null && city.isNotEmpty) 'city': city},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(GroupModel.fromJson)
        .toList();
  }

  Future<GroupModel> createGroup({
    required String name,
    String? about,
    required String city,
    String? masjidId,
    bool isPrivate = false,
  }) async {
    final data = await _client.post(
      '/app/groups',
      body: {
        'name': name,
        if (about != null && about.isNotEmpty) 'about': about,
        'city': city,
        if (masjidId != null && masjidId.isNotEmpty) 'masjidId': masjidId,
        'isPrivate': isPrivate,
      },
    );
    return GroupModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<void> joinGroup(String id) async {
    await _client.post('/app/groups/$id/join');
  }

  Future<void> leaveGroup(String id) async {
    await _client.delete('/app/groups/$id/join');
  }

  Future<List<GroupMessageModel>> getGroupMessages(String groupId) async {
    final data = await _client.get('/app/groups/$groupId/messages');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(GroupMessageModel.fromJson)
        .toList();
  }

  Future<GroupMessageModel> sendGroupMessage(String groupId, String body) async {
    final data = await _client.post(
      '/app/groups/$groupId/messages',
      body: {'body': body},
    );
    return GroupMessageModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }
}
