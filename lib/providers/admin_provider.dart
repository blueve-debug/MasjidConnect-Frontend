import 'package:flutter/material.dart';
import '../models/donation_model.dart';
import '../models/masjid_model.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _service = AdminService();

  bool _loading = false;
  String? _error;
  List<MasjidModel> _managedMasjids = [];
  MasjidModel? _activeMasjid;
  Map<String, dynamic> _dashboard = {};
  Map<String, dynamic> _financeSummary = {};
  List<DonationRecordModel> _donations = [];
  List<FridayCollectionModel> _fridayReport = [];
  List<AnnouncementModel> _announcements = [];
  List<Map<String, dynamic>> _members = [];

  bool get loading => _loading;
  String? get error => _error;
  List<MasjidModel> get managedMasjids => _managedMasjids;
  MasjidModel? get activeMasjid => _activeMasjid;
  Map<String, dynamic> get dashboard => _dashboard;
  Map<String, dynamic> get financeSummary => _financeSummary;
  List<DonationRecordModel> get donations => _donations;
  List<FridayCollectionModel> get fridayReport => _fridayReport;
  List<AnnouncementModel> get announcements => _announcements;
  List<Map<String, dynamic>> get members => _members;

  Future<void> loadAdmin({String? masjidId}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _managedMasjids = await _service.getMyManagedMasjids();
      if (_managedMasjids.isNotEmpty) {
        _activeMasjid = masjidId != null
            ? _managedMasjids.firstWhere(
                (m) => m.id == masjidId,
                orElse: () => _managedMasjids.first,
              )
            : _managedMasjids.first;
        await loadMasjidDashboard(_activeMasjid!.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMasjidDashboard(String masjidId) async {
    try {
      final res = await Future.wait([
        _service.getDashboard(masjidId),
        _service.getFinanceSummary(masjidId),
        _service.getFinanceDonations(masjidId),
        _service.getAdminAnnouncements(masjidId),
        _service.getMembers(masjidId),
      ]);
      _dashboard = res[0] as Map<String, dynamic>;
      _financeSummary = res[1] as Map<String, dynamic>;
      _donations = res[2] as List<DonationRecordModel>;
      _announcements = res[3] as List<AnnouncementModel>;
      _members = res[4] as List<Map<String, dynamic>>;
      _fridayReport = await _service.getFridayReport(masjidId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadFridayReport(String masjidId, {String? month}) async {
    try {
      _fridayReport = await _service.getFridayReport(masjidId, month: month);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<bool> publishAnnouncement({
    required String title,
    required String body,
    bool important = false,
    bool whatsapp = false,
  }) async {
    if (_activeMasjid == null) return false;
    try {
      final a = await _service.publishAnnouncement(
        _activeMasjid!.id,
        title: title,
        body: body,
        important: important,
        whatsapp: whatsapp,
      );
      _announcements.insert(0, a);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> updatePrayerTimes({
    required String fajr,
    required String zuhr,
    required String asr,
    required String maghrib,
    required String isha,
    bool whatsapp = false,
  }) async {
    if (_activeMasjid == null) return false;
    try {
      await _service.updatePrayerTimes(
        _activeMasjid!.id,
        fajr: fajr,
        zuhr: zuhr,
        asr: asr,
        maghrib: maghrib,
        isha: isha,
        whatsapp: whatsapp,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> addJummaUpdate({
    required String khutbah,
    required String jamaat,
    required String topic,
    required String speaker,
    bool whatsapp = false,
  }) async {
    if (_activeMasjid == null) return false;
    try {
      await _service.addJummaUpdate(
        _activeMasjid!.id,
        khutbah: khutbah,
        jamaat: jamaat,
        topic: topic,
        speaker: speaker,
        whatsapp: whatsapp,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> recordOfflineDonation({
    required String method,
    required int amount,
    required String category,
    String? donorName,
    String? utr,
  }) async {
    if (_activeMasjid == null) return false;
    try {
      final d = await _service.recordOfflineDonation(
        _activeMasjid!.id,
        method: method,
        amount: amount,
        category: category,
        donorName: donorName,
        utr: utr,
      );
      _donations.insert(0, d);
      await loadMasjidDashboard(_activeMasjid!.id);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
