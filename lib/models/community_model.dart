class GroupModel {
  final String id;
  final String name;
  final String about;
  final String city;
  final int memberCount;
  bool joined;
  final bool isPrivate;

  GroupModel({
    required this.id,
    required this.name,
    this.about = '',
    this.city = '',
    this.memberCount = 0,
    this.joined = false,
    this.isPrivate = false,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'] is Map ? json['_count']['members'] : null;
    return GroupModel(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString() ?? '',
      about: json['about']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      memberCount: ((json['memberCount'] ?? count ?? 0) as num).toInt(),
      joined: json['joined'] == true || json['isMember'] == true,
      isPrivate: json['isPrivate'] == true,
    );
  }
}

class GroupMessageModel {
  final String id;
  final String senderName;
  final String body;
  final DateTime? createdAt;

  GroupMessageModel({
    required this.id,
    required this.senderName,
    required this.body,
    this.createdAt,
  });

  factory GroupMessageModel.fromJson(Map<String, dynamic> json) {
    final u = json['user'] is Map ? json['user'] as Map : null;
    return GroupMessageModel(
      id: (json['id'] ?? '').toString(),
      senderName: (u?['name'] ?? json['senderName'] ?? 'Member').toString(),
      body: json['body']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class CommunityItemModel {
  final String id;
  final String type; // HELP | VOLUNTEER | EVENT
  final String title;
  final String body;
  final String city;
  final String? contact;
  final DateTime? eventAt;
  final String status;
  int interestCount;
  bool interested;

  CommunityItemModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.city,
    this.contact,
    this.eventAt,
    this.status = 'APPROVED',
    this.interestCount = 0,
    this.interested = false,
  });

  factory CommunityItemModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'] is Map ? json['_count']['interests'] : null;
    return CommunityItemModel(
      id: (json['id'] ?? '').toString(),
      type: json['type']?.toString() ?? 'HELP',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      contact: json['contact']?.toString(),
      eventAt: json['eventAt'] != null
          ? DateTime.tryParse(json['eventAt'].toString())
          : null,
      status: json['status']?.toString() ?? 'APPROVED',
      interestCount: ((json['interestCount'] ?? count ?? 0) as num).toInt(),
      interested: json['interested'] == true,
    );
  }
}
