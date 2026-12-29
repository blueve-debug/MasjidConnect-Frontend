import '../core/api_client.dart';
import '../models/donation_model.dart';

class DonationService {
  final ApiClient _client = ApiClient.instance;

  Future<Map<String, dynamic>> createDonation({
    required String masjidId,
    required int amount,
    required String category,
    String? campaignId,
    bool anonymous = false,
    String? purpose,
  }) async {
    final idempotencyKey =
        'don_${DateTime.now().millisecondsSinceEpoch}_$masjidId';
    final data = await _client.post(
      '/app/donations',
      headers: {'Idempotency-Key': idempotencyKey},
      body: {
        'masjidId': masjidId,
        'amount': amount,
        'category': category,
        if (campaignId != null && campaignId.isNotEmpty)
          'campaignId': campaignId,
        'anonymous': anonymous,
        if (purpose != null && purpose.isNotEmpty) 'purpose': purpose,
      },
    );
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<DonationRecordModel> getDonationReceipt(String id) async {
    final data = await _client.get('/app/donations/$id');
    return DonationRecordModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<DonationRecordModel>> getMyDonations() async {
    final data = await _client.get('/app/me/donations');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(DonationRecordModel.fromJson)
        .toList();
  }

  Future<List<DonationCategoryModel>> getCategories(String masjidId) async {
    final data = await _client.get('/app/masjids/$masjidId/donation-categories');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(DonationCategoryModel.fromJson)
        .toList();
  }

  Future<List<AutoPayModel>> getRecurringMandates() async {
    final data = await _client.get('/app/recurring');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AutoPayModel.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> createRecurring({
    required String masjidId,
    required int amount,
    required String category,
    int months = 12,
  }) async {
    final data = await _client.post(
      '/app/recurring',
      body: {
        'masjidId': masjidId,
        'amount': amount,
        'category': category,
        'months': months,
      },
    );
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<void> cancelRecurring(String id) async {
    await _client.post('/app/recurring/$id/cancel');
  }
}
