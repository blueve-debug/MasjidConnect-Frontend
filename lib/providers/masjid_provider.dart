import 'package:flutter/material.dart';
import '../models/masjid_model.dart';
import '../services/masjid_service.dart';

class MasjidProvider extends ChangeNotifier {
  final MasjidService _service = MasjidService();

  bool _loading = false;
  String? _error;
  List<MasjidModel> _masjids = [];
  List<MasjidModel> _madrasas = [];
  List<MasjidModel> _myApplications = [];
  List<JummaUpdateModel> _jummaUpdates = [];
  final Map<String, MasjidModel> _details = {};

  bool get loading => _loading;
  String? get error => _error;
  List<MasjidModel> get masjids => _masjids;
  List<MasjidModel> get madrasas => _madrasas;
  List<MasjidModel> get myApplications => _myApplications;
  List<JummaUpdateModel> get jummaUpdates => _jummaUpdates;

  MasjidModel? byId(String? id) {
    if (id == null) return null;
    if (_details.containsKey(id)) return _details[id];
    for (final m in _masjids) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<void> fetchMasjids({String? q, String? city}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _masjids = await _service.searchMasjids(q: q, city: city);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMadrasas({String? q, String? city}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _madrasas = await _service.searchMadrasas(q: q, city: city);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<MasjidModel?> fetchDetail(String id) async {
    try {
      final m = await _service.getMasjidDetail(id);
      _details[id] = m;
      final idx = _masjids.indexWhere((x) => x.id == id);
      if (idx >= 0) _masjids[idx] = m;
      notifyListeners();
      return m;
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  Future<bool> toggleFollow(MasjidModel m) async {
    final prev = m.following;
    m.following = !prev;
    m.followers += m.following ? 1 : -1;
    notifyListeners();
    try {
      if (m.following) {
        await _service.followMasjid(m.id);
      } else {
        await _service.unfollowMasjid(m.id);
      }
      return true;
    } catch (e) {
      m.following = prev;
      m.followers += m.following ? 1 : -1;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerMasjid(Map<String, dynamic> payload) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final m = await _service.registerMasjid(payload);
      _myApplications.insert(0, m);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyApplications() async {
    try {
      _myApplications = await _service.getMyApplications();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchJummaUpdates({String? masjidId}) async {
    try {
      _jummaUpdates = await _service.getJummaUpdates(masjidId: masjidId);
      notifyListeners();
    } catch (_) {}
  }

  Future<List<PrayerTimeItem>> fetchPrayerTimes(String masjidId) async {
    return _service.getPrayerTimes(masjidId);
  }
}
