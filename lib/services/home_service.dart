import '../core/api_client.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class HomeData {
  final List<MasjidModel> nearbyMasjids;
  final List<MasjidModel> madrasas;
  final List<AnnouncementModel> announcements;
  final List<PostModel> campaigns;
  final List<PostModel> updates;

  HomeData({
    required this.nearbyMasjids,
    required this.madrasas,
    required this.announcements,
    required this.campaigns,
    required this.updates,
  });
}

class AppConfigData {
  final Map<String, dynamic> settings;
  final List<CityModel> cities;
  final List<String> donationCategories;

  AppConfigData({
    required this.settings,
    required this.cities,
    required this.donationCategories,
  });
}

class HomeService {
  final ApiClient _client = ApiClient.instance;

  Future<HomeData> getHome({
    double? lat,
    double? lng,
    double? radius,
    String? city,
  }) async {
    final data = await _client.get(
      '/app/home',
      query: {
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (radius != null) 'radius': radius,
        if (city != null && city.isNotEmpty) 'city': city,
      },
    );
    final map = (data as Map<String, dynamic>?) ?? {};
    List<T> parseList<T>(dynamic raw, T Function(Map<String, dynamic>) fn) {
      if (raw is! List) return [];
      return raw.whereType<Map<String, dynamic>>().map(fn).toList();
    }

    return HomeData(
      nearbyMasjids: parseList(map['nearbyMasjids'], MasjidModel.fromJson),
      madrasas: parseList(map['madrasas'], MasjidModel.fromJson),
      announcements: parseList(
        map['announcements'],
        AnnouncementModel.fromJson,
      ),
      campaigns: parseList(map['campaigns'], PostModel.fromJson),
      updates: parseList(map['updates'], PostModel.fromJson),
    );
  }

  Future<AppConfigData> getConfig() async {
    final data = await _client.get('/app/config', auth: false);
    final map = (data as Map<String, dynamic>?) ?? {};
    final citiesRaw = map['cities'] is List ? map['cities'] as List : const [];
    final catsRaw = map['donationCategories'] is List
        ? map['donationCategories'] as List
        : const [];
    return AppConfigData(
      settings: (map['settings'] as Map<String, dynamic>?) ?? {},
      cities: citiesRaw
          .whereType<Map<String, dynamic>>()
          .map(CityModel.fromJson)
          .toList(),
      donationCategories: catsRaw.map((e) => e.toString()).toList(),
    );
  }
}
