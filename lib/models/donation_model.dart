class DonationRecordModel {
  final String id;
  final String masjidId;
  final String name;
  final String type;
  final String purpose;
  final String status;
  final String method;
  final String? receiptNo;
  final int amount;
  final String when;

  const DonationRecordModel({
    this.id = '',
    this.masjidId = '',
    required this.name,
    required this.type,
    this.purpose = '',
    this.status = 'SUCCESS',
    this.method = 'UPI',
    this.receiptNo,
    required this.amount,
    required this.when,
  });

  factory DonationRecordModel.fromJson(Map<String, dynamic> json) {
    final masjid = json['masjid'] is Map ? json['masjid'] as Map : null;
    final dtStr = (json['paidAt'] ?? json['createdAt'])?.toString();
    String whenLabel = json['when']?.toString() ?? '';
    if (whenLabel.isEmpty && dtStr != null) {
      final dt = DateTime.tryParse(dtStr)?.toLocal();
      if (dt != null) {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        whenLabel = '${dt.day} ${months[dt.month - 1]} ${dt.year}';
      }
    }
    return DonationRecordModel(
      id: (json['id'] ?? '').toString(),
      masjidId: (json['masjidId'] ?? masjid?['id'] ?? '').toString(),
      name: (json['donorName'] ?? masjid?['name'] ?? 'Supporter').toString(),
      type: (json['category'] ?? json['purpose'] ?? 'GENERAL').toString(),
      purpose: (json['purpose'] ?? json['category'] ?? '').toString(),
      status: json['status']?.toString() ?? 'SUCCESS',
      method: json['method']?.toString() ?? 'UPI',
      receiptNo: json['receiptNo']?.toString(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      when: whenLabel.isEmpty ? 'Recent' : whenLabel,
    );
  }
}

class AutoPayModel {
  final String id;
  final String masjidId;
  final String masjid;
  final String category;
  final int amount;
  final int months;
  String status;

  AutoPayModel({
    required this.id,
    required this.masjidId,
    required this.masjid,
    this.category = 'GENERAL',
    required this.amount,
    this.months = 12,
    this.status = 'active',
  });

  bool get active =>
      status.toLowerCase() == 'active' || status.toLowerCase() == 'created';

  factory AutoPayModel.fromJson(Map<String, dynamic> json) {
    final m = json['masjid'] is Map ? json['masjid'] as Map : null;
    return AutoPayModel(
      id: (json['id'] ?? '').toString(),
      masjidId: (json['masjidId'] ?? m?['id'] ?? '').toString(),
      masjid: (m?['name'] ?? json['masjidName'] ?? 'Masjid').toString(),
      category: json['category']?.toString() ?? 'GENERAL',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      months: (json['months'] as num?)?.toInt() ?? 12,
      status: json['status']?.toString() ?? 'active',
    );
  }
}

class DonationCategoryModel {
  final String category;
  final String? purpose;
  final String? eligibility;
  final List<int> suggestedAmounts;

  DonationCategoryModel({
    required this.category,
    this.purpose,
    this.eligibility,
    this.suggestedAmounts = const [100, 500, 1000, 5000],
  });

  factory DonationCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawAmt = json['suggestedAmounts']?.toString() ?? '';
    final parsed = rawAmt
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toList();
    return DonationCategoryModel(
      category: json['category']?.toString() ?? 'GENERAL',
      purpose: json['purpose']?.toString(),
      eligibility: json['eligibility']?.toString(),
      suggestedAmounts: parsed.isEmpty ? const [100, 500, 1000, 5000] : parsed,
    );
  }
}

class FridayCollectionModel {
  final String date;
  final int amount;
  final int count;

  FridayCollectionModel({
    required this.date,
    required this.amount,
    required this.count,
  });

  factory FridayCollectionModel.fromJson(Map<String, dynamic> json) {
    return FridayCollectionModel(
      date: json['date']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}
