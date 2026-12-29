import '../core/api_client.dart';
import '../models/masjid_model.dart';

class MasjidService {
  final ApiClient _client = ApiClient.instance;

  Future<List<MasjidModel>> searchMasjids({
    String? q,
    String? city,
    String? area,
    String? entityType,
    int page = 1,
    int limit = 30,
  }) async {
    final data = await _client.get(
      '/app/masjids',
      query: {
        if (q != null && q.isNotEmpty) 'q': q,
        if (city != null && city.isNotEmpty) 'city': city,
        if (area != null && area.isNotEmpty) 'area': area,
        if (entityType != null && entityType.isNotEmpty)
          'entityType': entityType,
        'page': page,
        'limit': limit,
      },
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MasjidModel.fromJson)
        .toList();
  }

  Future<List<MasjidModel>> nearbyMasjids({
    required double lat,
    required double lng,
    double radius = 25,
  }) async {
    final data = await _client.get(
      '/app/masjids/nearby',
      query: {'lat': lat, 'lng': lng, 'radius': radius},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MasjidModel.fromJson)
        .toList();
  }

  Future<List<MasjidModel>> searchMadrasas({
    String? q,
    String? city,
    String? area,
    double? lat,
    double? lng,
  }) async {
    final data = await _client.get(
      '/app/madrasas',
      query: {
        if (q != null && q.isNotEmpty) 'q': q,
        if (city != null && city.isNotEmpty) 'city': city,
        if (area != null && area.isNotEmpty) 'area': area,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      },
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MasjidModel.fromJson)
        .toList();
  }

  Future<MasjidModel> getMasjidDetail(String id) async {
    final data = await _client.get('/app/masjids/$id');
    return MasjidModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<MasjidModel> registerMasjid(Map<String, dynamic> payload) async {
    final data = await _client.post('/app/masjids', body: payload);
    return MasjidModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<MasjidModel>> getMyApplications() async {
    final data = await _client.get('/app/masjids/mine');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MasjidModel.fromJson)
        .toList();
  }

  Future<void> followMasjid(String id, {bool muted = false}) async {
    await _client.post('/app/masjids/$id/follow', body: {'muted': muted});
  }

  Future<void> unfollowMasjid(String id) async {
    await _client.delete('/app/masjids/$id/follow');
  }

  Future<List<Map<String, dynamic>>> getSupporters(String id) async {
    final data = await _client.get('/app/masjids/$id/supporters');
    if (data is! List) return [];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<PrayerTimeItem>> getPrayerTimes(String masjidId) async {
    final data = await _client.get('/app/masjids/$masjidId/prayer-times');
    final map = data is Map<String, dynamic> ? data : null;
    final pt = map?['prayerTimes'] is Map<String, dynamic>
        ? map!['prayerTimes'] as Map<String, dynamic>
        : map;
    return PrayerTimeItem.fromApiMap(pt);
  }

  Future<List<JummaUpdateModel>> getJummaUpdates({String? masjidId}) async {
    final data = await _client.get(
      '/app/jumma',
      query: {if (masjidId != null) 'masjidId': masjidId},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(JummaUpdateModel.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> getMasjidQr(String masjidId) async {
    final data = await _client.get('/app/masjids/$masjidId/qr');
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> getWhatsappOptions(String masjidId) async {
    final data = await _client.get('/app/masjids/$masjidId/whatsapp');
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<void> optInWhatsapp(
    String masjidId, {
    required String phone,
    required List<String> categories,
    bool consent = true,
  }) async {
    await _client.put(
      '/app/masjids/$masjidId/whatsapp',
      body: {'phone': phone, 'categories': categories, 'consent': consent},
    );
  }

  Future<void> optOutWhatsapp(String masjidId) async {
    await _client.delete('/app/masjids/$masjidId/whatsapp');
  }
}
