import '../core/api_client.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';

class PostService {
  final ApiClient _client = ApiClient.instance;

  Future<List<PostModel>> getFeed({
    String? tab,
    String? city,
    String? type,
    String? masjidId,
    String? hashtag,
    int page = 1,
    int limit = 30,
  }) async {
    final data = await _client.get(
      '/app/posts',
      query: {
        if (tab != null && tab.isNotEmpty) 'tab': tab,
        if (city != null && city.isNotEmpty) 'city': city,
        if (type != null && type.isNotEmpty) 'type': type,
        if (masjidId != null && masjidId.isNotEmpty) 'masjidId': masjidId,
        if (hashtag != null && hashtag.isNotEmpty) 'hashtag': hashtag,
        'page': page,
        'limit': limit,
      },
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(PostModel.fromJson)
        .toList();
  }

  Future<PostModel> getPostById(String id) async {
    final data = await _client.get('/app/posts/$id');
    return PostModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<PostModel> createPost(Map<String, dynamic> payload) async {
    final data = await _client.post('/app/posts', body: payload);
    return PostModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<void> likePost(String id) async {
    await _client.post('/app/posts/$id/like');
  }

  Future<void> unlikePost(String id) async {
    await _client.delete('/app/posts/$id/like');
  }

  Future<void> savePost(String id) async {
    await _client.post('/app/posts/$id/save');
  }

  Future<void> unsavePost(String id) async {
    await _client.delete('/app/posts/$id/save');
  }

  Future<List<CommentModel>> getComments(String postId) async {
    final data = await _client.get('/app/posts/$postId/comments');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(CommentModel.fromJson)
        .toList();
  }

  Future<CommentModel> addComment(
    String postId,
    String body, {
    String? parentId,
  }) async {
    final data = await _client.post(
      '/app/posts/$postId/comments',
      body: {'body': body, if (parentId != null) 'parentId': parentId},
    );
    return CommentModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<ReelModel>> getReels({int page = 1, int limit = 20}) async {
    final data = await _client.get(
      '/app/reels',
      query: {'page': page, 'limit': limit},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ReelModel.fromJson)
        .toList();
  }

  Future<List<PollModel>> getPolls({String? masjidId}) async {
    final data = await _client.get(
      '/app/polls',
      query: {if (masjidId != null) 'masjidId': masjidId},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(PollModel.fromJson)
        .toList();
  }

  Future<void> votePoll(String pollId, int optionId) async {
    await _client.post('/app/polls/$pollId/vote', body: {'optionId': optionId});
  }

  Future<List<AnnouncementModel>> getAnnouncements({String? masjidId}) async {
    final data = await _client.get(
      '/app/announcements',
      query: {if (masjidId != null) 'masjidId': masjidId},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AnnouncementModel.fromJson)
        .toList();
  }

  Future<AnnouncementModel> getAnnouncementById(String id) async {
    final data = await _client.get('/app/announcements/$id');
    return AnnouncementModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<void> reportContent({
    required String targetType,
    required String targetId,
    required String reason,
  }) async {
    await _client.post(
      '/app/reports',
      body: {
        'targetType': targetType,
        'targetId': targetId,
        'reason': reason,
      },
    );
  }
}
