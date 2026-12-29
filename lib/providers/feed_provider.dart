import 'package:flutter/material.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

class FeedProvider extends ChangeNotifier {
  final PostService _service = PostService();

  bool _loading = false;
  String? _error;
  List<PostModel> _posts = [];
  List<ReelModel> _reels = [];
  List<PollModel> _polls = [];
  List<AnnouncementModel> _announcements = [];

  bool get loading => _loading;
  String? get error => _error;
  List<PostModel> get posts => _posts;
  List<ReelModel> get reels => _reels;
  List<PollModel> get polls => _polls;
  List<AnnouncementModel> get announcements => _announcements;

  PostModel? postById(String? id) {
    if (id == null) return null;
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  AnnouncementModel? announcementById(String? id) {
    if (id == null) return null;
    for (final a in _announcements) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> loadFeed({
    String? tab,
    String? city,
    String? type,
    String? masjidId,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _posts = await _service.getFeed(
        tab: tab,
        city: city,
        type: type,
        masjidId: masjidId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadReels() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _reels = await _service.getReels();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadAnnouncements({String? masjidId}) async {
    try {
      _announcements = await _service.getAnnouncements(masjidId: masjidId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadPolls({String? masjidId}) async {
    try {
      _polls = await _service.getPolls(masjidId: masjidId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleLike(PostModel p) async {
    final prev = p.liked;
    p.liked = !prev;
    p.likes += p.liked ? 1 : -1;
    notifyListeners();
    try {
      if (p.liked) {
        await _service.likePost(p.id);
      } else {
        await _service.unlikePost(p.id);
      }
    } catch (_) {
      p.liked = prev;
      p.likes += p.liked ? 1 : -1;
      notifyListeners();
    }
  }

  Future<void> toggleReelLike(ReelModel r) async {
    final prev = r.liked;
    r.liked = !prev;
    r.likes += r.liked ? 1 : -1;
    notifyListeners();
    try {
      if (r.liked) {
        await _service.likePost(r.id);
      } else {
        await _service.unlikePost(r.id);
      }
    } catch (_) {
      r.liked = prev;
      r.likes += r.liked ? 1 : -1;
      notifyListeners();
    }
  }

  Future<void> toggleSave(PostModel p) async {
    final prev = p.saved;
    p.saved = !prev;
    notifyListeners();
    try {
      if (p.saved) {
        await _service.savePost(p.id);
      } else {
        await _service.unsavePost(p.id);
      }
    } catch (_) {
      p.saved = prev;
      notifyListeners();
    }
  }

  Future<bool> votePoll(PollModel poll, int optionId) async {
    try {
      await _service.votePoll(poll.id, optionId);
      poll.votedOptionId = optionId;
      for (final o in poll.options) {
        if (o.id == optionId) o.votes += 1;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<List<CommentModel>> fetchComments(String postId) =>
      _service.getComments(postId);

  Future<CommentModel?> addComment(String postId, String body) async {
    try {
      final c = await _service.addComment(postId, body);
      final p = postById(postId);
      if (p != null) {
        p.comments += 1;
        notifyListeners();
      }
      return c;
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  Future<bool> createPost(Map<String, dynamic> payload) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final created = await _service.createPost(payload);
      _posts.insert(0, created);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
