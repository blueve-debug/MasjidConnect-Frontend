import '../core/api_client.dart';

class PostModel {
  final String id;
  final String? masjidId;
  final String masjid;
  final String city;
  final String time;
  final String title;
  final String body;
  final String type;
  final String? imageUrl;
  final String? avatarUrl;
  final String? videoUrl;
  final List<String> mediaUrls;
  final List<String> hashtags;
  final int required;
  int collected;
  int likes;
  int comments;
  int shares;
  bool liked;
  bool saved;
  final int supporters;

  bool get campaign => type == 'FUNDRAISING';

  PostModel({
    required this.id,
    this.masjidId,
    required this.masjid,
    required this.city,
    required this.time,
    required this.title,
    required this.body,
    this.type = 'TEXT',
    this.imageUrl,
    this.avatarUrl,
    this.videoUrl,
    this.mediaUrls = const [],
    this.hashtags = const [],
    this.required = 0,
    this.collected = 0,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.liked = false,
    this.saved = false,
    this.supporters = 0,
  });

  static String _relativeTime(String? iso) {
    if (iso == null) return 'Recent';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return 'Recent';
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final masjidMap = json['masjid'] is Map ? json['masjid'] as Map : null;
    final authorMap = json['author'] is Map ? json['author'] as Map : null;
    final rawMedia = json['mediaUrls'] is List
        ? (json['mediaUrls'] as List)
            .map((e) => ApiClient.resolveUrl(e?.toString()))
            .whereType<String>()
            .toList()
        : <String>[];
    final rawTags = json['hashtags'] is List
        ? (json['hashtags'] as List).map((e) => e.toString()).toList()
        : <String>[];

    return PostModel(
      id: (json['id'] ?? '').toString(),
      masjidId: json['masjidId']?.toString(),
      masjid: (masjidMap?['name'] ??
              authorMap?['name'] ??
              json['masjidName'] ??
              'MasjidConnect')
          .toString(),
      city: (masjidMap?['city'] ?? json['city'] ?? '').toString(),
      time: _relativeTime(json['createdAt']?.toString()),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString() ?? 'TEXT',
      imageUrl: ApiClient.resolveUrl(json['imageUrl']?.toString()) ??
          (rawMedia.isNotEmpty ? rawMedia.first : null),
      avatarUrl: ApiClient.resolveUrl(
        (masjidMap?['imageUrl'] ?? authorMap?['avatarUrl'])?.toString(),
      ),
      videoUrl: ApiClient.resolveUrl(json['videoUrl']?.toString()),
      mediaUrls: rawMedia,
      hashtags: rawTags,
      required: (json['required'] as num?)?.toInt() ?? 0,
      collected: (json['collected'] as num?)?.toInt() ?? 0,
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      comments: (json['comments'] as num?)?.toInt() ?? 0,
      shares: (json['shares'] as num?)?.toInt() ?? 0,
      liked: json['liked'] == true,
      saved: json['saved'] == true,
      supporters: (json['supporters'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReelModel {
  final String id;
  final String masjidId;
  final String masjidName;
  final String caption;
  final String imageUrl;
  final String videoUrl;
  int likes;
  bool liked;

  ReelModel({
    required this.id,
    required this.masjidId,
    this.masjidName = '',
    required this.caption,
    required this.imageUrl,
    this.videoUrl = '',
    this.likes = 0,
    this.liked = false,
  });

  factory ReelModel.fromJson(Map<String, dynamic> json) {
    final m = json['masjid'] is Map ? json['masjid'] as Map : null;
    return ReelModel(
      id: (json['id'] ?? '').toString(),
      masjidId: (json['masjidId'] ?? '').toString(),
      masjidName: (m?['name'] ?? json['masjidName'] ?? '').toString(),
      caption: (json['title'] ?? json['body'] ?? '').toString(),
      imageUrl: ApiClient.resolveUrl(json['imageUrl']?.toString()) ?? '',
      videoUrl: ApiClient.resolveUrl(json['videoUrl']?.toString()) ?? '',
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      liked: json['liked'] == true,
    );
  }
}

class CommentModel {
  final String id;
  final String authorName;
  final String? authorAvatar;
  final String body;
  final DateTime? createdAt;
  final List<CommentModel> replies;

  CommentModel({
    required this.id,
    required this.authorName,
    this.authorAvatar,
    required this.body,
    this.createdAt,
    this.replies = const [],
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final u = json['user'] is Map ? json['user'] as Map : null;
    final rawReplies =
        json['replies'] is List ? json['replies'] as List : const [];
    return CommentModel(
      id: (json['id'] ?? '').toString(),
      authorName: (u?['name'] ?? json['authorName'] ?? 'Member').toString(),
      authorAvatar: ApiClient.resolveUrl(u?['avatarUrl']?.toString()),
      body: json['body']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      replies: rawReplies
          .whereType<Map<String, dynamic>>()
          .map(CommentModel.fromJson)
          .toList(),
    );
  }
}

class PollOptionModel {
  final int id;
  final String label;
  int votes;

  PollOptionModel({required this.id, required this.label, this.votes = 0});

  factory PollOptionModel.fromJson(Map<String, dynamic> json) {
    return PollOptionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: (json['label'] ?? json['text'] ?? '').toString(),
      votes: (json['votes'] ?? json['_count']?['votes'] ?? 0) is num
          ? ((json['votes'] ?? json['_count']?['votes'] ?? 0) as num).toInt()
          : 0,
    );
  }
}

class PollModel {
  final String id;
  final String question;
  final List<PollOptionModel> options;
  int? votedOptionId;
  final bool closed;

  PollModel({
    required this.id,
    required this.question,
    required this.options,
    this.votedOptionId,
    this.closed = false,
  });

  int get totalVotes => options.fold(0, (sum, o) => sum + o.votes);

  factory PollModel.fromJson(Map<String, dynamic> json) {
    final opts = json['options'] is List ? json['options'] as List : const [];
    return PollModel(
      id: (json['id'] ?? '').toString(),
      question: json['question']?.toString() ?? '',
      options: opts
          .whereType<Map<String, dynamic>>()
          .map(PollOptionModel.fromJson)
          .toList(),
      votedOptionId: (json['votedOptionId'] as num?)?.toInt(),
      closed: json['closed'] == true,
    );
  }
}
