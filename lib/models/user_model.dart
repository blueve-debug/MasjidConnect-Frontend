import '../core/api_client.dart';

class UserModel {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? city;
  final String? avatarUrl;
  final String role;
  final bool isCreator;
  final bool isActive;
  final bool anonymousByDefault;

  UserModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.city,
    this.avatarUrl,
    this.role = 'USER',
    this.isCreator = false,
    this.isActive = true,
    this.anonymousByDefault = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'User',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      city: json['city']?.toString(),
      avatarUrl: ApiClient.resolveUrl(json['avatarUrl']?.toString()),
      role: json['role']?.toString() ?? 'USER',
      isCreator: json['isCreator'] == true,
      isActive: json['isActive'] != false,
      anonymousByDefault: json['anonymousByDefault'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'city': city,
    'avatarUrl': avatarUrl,
    'role': role,
    'isCreator': isCreator,
    'isActive': isActive,
    'anonymousByDefault': anonymousByDefault,
  };

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? city,
    String? avatarUrl,
    bool? anonymousByDefault,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role,
      isCreator: isCreator,
      isActive: isActive,
      anonymousByDefault: anonymousByDefault ?? this.anonymousByDefault,
    );
  }
}

class AuthSession {
  final UserModel user;
  final String accessToken;
  final String refreshToken;

  AuthSession({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
    );
  }
}

class NotificationItem {
  final int id;
  final String type;
  final String title;
  final String body;
  final String? link;
  bool read;
  final DateTime? createdAt;

  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.link,
    this.read = false,
    this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: json['type']?.toString() ?? 'INFO',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      link: json['link']?.toString(),
      read: json['read'] == true || json['isRead'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class CityModel {
  final int id;
  final String name;
  final String? state;

  CityModel({required this.id, required this.name, this.state});

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      state: json['state']?.toString(),
    );
  }

  String get display =>
      state != null && state!.isNotEmpty ? '$name, $state' : name;
}
