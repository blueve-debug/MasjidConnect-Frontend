import 'package:flutter/material.dart';
import '../models/donation_model.dart';
import '../services/donation_service.dart';
import '../services/masjid_service.dart';

class DonationProvider extends ChangeNotifier {
  final DonationService _service = DonationService();
  final MasjidService _masjidService = MasjidService();

  bool _loading = false;
  String? _error;
  List<DonationRecordModel> _myDonations = [];
  List<AutoPayModel> _autoPays = [];
  List<DonationCategoryModel> _categories = [];
  List<DonationRecordModel> _masjidSupporters = [];

  bool get loading => _loading;
  String? get error => _error;
  List<DonationRecordModel> get myDonations => _myDonations;
  List<AutoPayModel> get autoPays => _autoPays;
  List<DonationCategoryModel> get categories => _categories;
  List<DonationRecordModel> get masjidSupporters => _masjidSupporters;

  Future<void> loadMyHistory() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await Future.wait([
        _service.getMyDonations(),
        _service.getRecurringMandates(),
      ]);
      _myDonations = res[0] as List<DonationRecordModel>;
      _autoPays = res[1] as List<AutoPayModel>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMasjidDonationInfo(String masjidId) async {
    try {
      final cats = await _service.getCategories(masjidId);
      _categories = cats;
      final sups = await _masjidService.getSupporters(masjidId);
      _masjidSupporters = sups.map(DonationRecordModel.fromJson).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> donate({
    required String masjidId,
    required int amount,
    required String category,
    String? campaignId,
    bool anonymous = false,
    String? purpose,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _service.createDonation(
        masjidId: masjidId,
        amount: amount,
        category: category,
        campaignId: campaignId,
        anonymous: anonymous,
        purpose: purpose,
      );
      await loadMyHistory();
      return res;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> startMonthlyAutoPay({
    required String masjidId,
    required int amount,
    required String category,
    int months = 12,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.createRecurring(
        masjidId: masjidId,
        amount: amount,
        category: category,
        months: months,
      );
      await loadMyHistory();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelAutoPay(String id) async {
    try {
      await _service.cancelRecurring(id);
      await loadMyHistory();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
