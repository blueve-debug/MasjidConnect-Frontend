import '../core/api_client.dart';
import '../models/donation_model.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';

class AdminService {
  final ApiClient _client = ApiClient.instance;

  Future<Map<String, dynamic>> getAdminMe() async {
    final data = await _client.get('/admin/me');
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<List<MasjidModel>> getMyManagedMasjids() async {
    final data = await _client.get('/admin/masjids/mine');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MasjidModel.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> getDashboard(String masjidId) async {
    final data = await _client.get('/admin/masjids/$masjidId/dashboard');
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> getFinanceSummary(String masjidId) async {
    final data = await _client.get('/admin/masjids/$masjidId/finance/summary');
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<List<FridayCollectionModel>> getFridayReport(
    String masjidId, {
    String? month,
  }) async {
    final data = await _client.get(
      '/admin/masjids/$masjidId/finance/friday-report',
      query: {
        if (month != null && month.isNotEmpty) 'month': month,
        'includeAllFridays': 'true',
      },
    );
    if (data is Map && data['fridays'] is List) {
      return (data['fridays'] as List)
          .whereType<Map<String, dynamic>>()
          .map(FridayCollectionModel.fromJson)
          .toList();
    }
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(FridayCollectionModel.fromJson)
          .toList();
    }
    return [];
  }

  Future<List<DonationRecordModel>> getFinanceDonations(String masjidId) async {
    final data =
        await _client.get('/admin/masjids/$masjidId/finance/donations');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(DonationRecordModel.fromJson)
        .toList();
  }

  Future<DonationRecordModel> recordOfflineDonation(
    String masjidId, {
    required String method,
    required int amount,
    required String category,
    String? donorName,
    String? utr,
    bool anonymous = false,
  }) async {
    final data = await _client.post(
      '/admin/masjids/$masjidId/finance/offline',
      body: {
        'method': method,
        'amount': amount,
        'category': category,
        if (donorName != null && donorName.isNotEmpty) 'donorName': donorName,
        if (utr != null && utr.isNotEmpty) 'utr': utr,
        'anonymous': anonymous,
      },
    );
    return DonationRecordModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<void> updateMasjidProfile(
    String masjidId,
    Map<String, dynamic> payload,
  ) async {
    await _client.patch('/admin/masjids/$masjidId', body: payload);
  }

  Future<void> updatePrayerTimes(
    String masjidId, {
    required String fajr,
    required String zuhr,
    required String asr,
    required String maghrib,
    required String isha,
    bool whatsapp = false,
  }) async {
    await _client.put(
      '/admin/masjids/$masjidId/prayer-times',
      body: {
        'fajr': fajr,
        'zuhr': zuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
        'whatsapp': whatsapp,
      },
    );
  }

  Future<JummaUpdateModel> addJummaUpdate(
    String masjidId, {
    required String khutbah,
    required String jamaat,
    required String topic,
    required String speaker,
    bool whatsapp = false,
  }) async {
    final data = await _client.post(
      '/admin/masjids/$masjidId/jumma',
      body: {
        'khutbah': khutbah,
        'jamaat': jamaat,
        'topic': topic,
        'speaker': speaker,
        'whatsapp': whatsapp,
      },
    );
    return JummaUpdateModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<AnnouncementModel> publishAnnouncement(
    String masjidId, {
    required String title,
    required String body,
    bool important = false,
    bool whatsapp = false,
  }) async {
    final data = await _client.post(
      '/admin/masjids/$masjidId/announcements',
      body: {
        'title': title,
        'body': body,
        'important': important,
        'whatsapp': whatsapp,
      },
    );
    return AnnouncementModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<AnnouncementModel>> getAdminAnnouncements(String masjidId) async {
    final data = await _client.get('/admin/masjids/$masjidId/announcements');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AnnouncementModel.fromJson)
        .toList();
  }

  Future<void> deleteAnnouncement(String masjidId, String itemId) async {
    await _client.delete('/admin/masjids/$masjidId/announcements/$itemId');
  }

  Future<PostModel> createMasjidPost(
    String masjidId,
    Map<String, dynamic> payload,
  ) async {
    final data = await _client.post(
      '/admin/masjids/$masjidId/posts',
      body: payload,
    );
    return PostModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<PollModel> createPoll(
    String masjidId, {
    required String question,
    required List<String> options,
  }) async {
    final data = await _client.post(
      '/admin/masjids/$masjidId/polls',
      body: {'question': question, 'options': options},
    );
    return PollModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<Map<String, dynamic>>> getMembers(String masjidId) async {
    final data = await _client.get('/admin/masjids/$masjidId/members');
    if (data is! List) return [];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> addMember(
    String masjidId, {
    required String phone,
    required List<String> permissions,
  }) async {
    await _client.put(
      '/admin/masjids/$masjidId/members',
      body: {'phone': phone, 'permissions': permissions},
    );
  }

  Future<void> removeMember(String masjidId, String userId) async {
    await _client.delete('/admin/masjids/$masjidId/members/$userId');
  }

  Future<void> sendFridayReminder(
    String masjidId, {
    required String title,
    required String message,
    required String khutbah,
    required String jamaat,
    bool whatsapp = false,
  }) async {
    await _client.post(
      '/admin/masjids/$masjidId/friday-reminder',
      body: {
        'title': title,
        'message': message,
        'khutbah': khutbah,
        'jamaat': jamaat,
        'whatsapp': whatsapp,
      },
    );
  }

  Future<void> sendWhatsappBroadcast(
    String masjidId, {
    required String category,
    required String title,
    required String message,
    String? link,
  }) async {
    await _client.post(
      '/admin/masjids/$masjidId/whatsapp/broadcasts',
      body: {
        'category': category,
        'title': title,
        'message': message,
        if (link != null && link.isNotEmpty) 'link': link,
      },
    );
  }
}
