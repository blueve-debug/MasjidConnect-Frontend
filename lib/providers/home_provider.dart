import 'package:flutter/material.dart';
import '../core/session_store.dart';
import '../models/masjid_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/home_service.dart';
import '../services/masjid_service.dart';
import '../services/prayer_notification_service.dart';

class HomeProvider extends ChangeNotifier {
  final HomeService _homeService = HomeService();
  final MasjidService _masjidService = MasjidService();

  bool _loading = false;
  String? _error;
  List<MasjidModel> _nearbyMasjids = [];
  List<MasjidModel> _madrasas = [];
  List<AnnouncementModel> _announcements = [];
  List<PostModel> _campaigns = [];
  List<PostModel> _updates = [];
  List<CityModel> _cities = [];
  List<PrayerTimeItem> _prayerTimes = PrayerTimeItem.fromApiMap(null);

  bool get loading => _loading;
  String? get error => _error;
  List<MasjidModel> get nearbyMasjids => _nearbyMasjids;
  List<MasjidModel> get madrasas => _madrasas;
  List<AnnouncementModel> get announcements => _announcements;
  List<PostModel> get campaigns => _campaigns;
  List<PostModel> get updates => _updates;
  List<CityModel> get cities => _cities;
  List<PrayerTimeItem> get prayerTimes => _prayerTimes;

  MasjidModel? get primaryMasjid =>
      _nearbyMasjids.isNotEmpty ? _nearbyMasjids.first : null;

  int nextPrayerIndex() {
    final now = TimeOfDay.now();
    final n = now.hour * 60 + now.minute;
    for (int i = 0; i < _prayerTimes.length; i++) {
      if (_prayerTimes[i].h * 60 + _prayerTimes[i].m > n) return i;
    }
    return 0;
  }

  Future<void> load({String? city}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final place = city ?? SessionStore.instance.selectedCity;
      final results = await Future.wait([
        _homeService.getHome(city: place),
        _homeService.getConfig(),
      ]);
      final home = results[0] as HomeData;
      final cfg = results[1] as AppConfigData;

      _nearbyMasjids = home.nearbyMasjids;
      _madrasas = home.madrasas;
      _announcements = home.announcements;
      _campaigns = home.campaigns;
      _updates = home.updates;
      _cities = cfg.cities;

      if (_nearbyMasjids.isNotEmpty) {
        try {
          _prayerTimes = await _masjidService.getPrayerTimes(
            _nearbyMasjids.first.id,
          );
        } catch (_) {}
      }
      await PrayerNotificationService.instance.scheduleDailyPrayerNotifications(
        _prayerTimes,
        masjidName: primaryMasjid?.name,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
