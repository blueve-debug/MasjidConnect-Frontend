import 'package:flutter/material.dart';
import '../core/api_client.dart';

class MasjidPerson {
  final String name;
  final String role;
  final String? avatarUrl;

  const MasjidPerson(this.name, this.role, {this.avatarUrl});

  factory MasjidPerson.fromJson(Map<String, dynamic> json) {
    return MasjidPerson(
      json['name']?.toString() ?? '',
      json['role']?.toString() ?? 'Member',
      avatarUrl: ApiClient.resolveUrl(json['avatarUrl']?.toString()),
    );
  }
}

class PrayerTimeItem {
  final String name;
  int h;
  int m;
  final IconData icon;

  PrayerTimeItem(this.name, this.h, this.m, this.icon);

  String get time {
    final hh = h % 12 == 0 ? 12 : h % 12;
    return '${hh.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
  }

  String get raw24h =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  static (int, int) parseTime(String? s, int defH, int defM) {
    if (s == null || s.trim().isEmpty) return (defH, defM);
    final str = s.trim().toUpperCase();
    final isPm = str.contains('PM');
    final isAm = str.contains('AM');
    final clean = str.replaceAll(RegExp(r'[^0-9:]'), '');
    final parts = clean.split(':');
    if (parts.length < 2) return (defH, defM);
    var hh = int.tryParse(parts[0]) ?? defH;
    final mm = int.tryParse(parts[1]) ?? defM;
    if (isPm && hh < 12) hh += 12;
    if (isAm && hh == 12) hh = 0;
    return (hh.clamp(0, 23), mm.clamp(0, 59));
  }

  static List<PrayerTimeItem> fromApiMap(Map<String, dynamic>? json) {
    final f = parseTime(json?['fajr']?.toString(), 5, 23);
    final z = parseTime(
      (json?['zuhr'] ?? json?['dhuhr'])?.toString(),
      12,
      15,
    );
    final a = parseTime(json?['asr']?.toString(), 15, 34);
    final mg = parseTime(json?['maghrib']?.toString(), 17, 27);
    final i = parseTime(json?['isha']?.toString(), 19, 0);
    return [
      PrayerTimeItem('Fajr', f.$1, f.$2, Icons.nights_stay_outlined),
      PrayerTimeItem('Dhuhr', z.$1, z.$2, Icons.wb_sunny_outlined),
      PrayerTimeItem('Asr', a.$1, a.$2, Icons.wb_twilight),
      PrayerTimeItem('Maghrib', mg.$1, mg.$2, Icons.mosque_outlined),
      PrayerTimeItem('Isha', i.$1, i.$2, Icons.dark_mode_outlined),
    ];
  }
}

class MasjidPhotoModel {
  final int id;
  final String url;
  final String? caption;

  MasjidPhotoModel({required this.id, required this.url, this.caption});

  factory MasjidPhotoModel.fromJson(Map<String, dynamic> json) {
    return MasjidPhotoModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      url: ApiClient.resolveUrl(json['url']?.toString()) ?? '',
      caption: json['caption']?.toString(),
    );
  }
}

class MasjidModel {
  final String id;
  final String name;
  final String area;
  final String city;
  final String state;
  final String about;
  final String address;
  final String entityType;
  final bool hasMadrasa;
  final bool verified;
  final String status;
  final int committee;
  final int established;
  final int capacity;
  final double lat;
  final double lng;
  final double distanceKm;
  final String? imageUrl;
  final String? coverUrl;
  final String? imamName;
  final String? phone;
  final String? whatsappChannelUrl;
  final String? whatsappGroupUrl;
  final String? directionsUrl;
  final String? shareUrl;
  int supporters;
  int followers;
  bool following;
  bool muted;
  List<MasjidPhotoModel> photos;
  List<PrayerTimeItem> prayerTimes;

  MasjidModel({
    required this.id,
    required this.name,
    required this.area,
    required this.city,
    this.state = '',
    required this.about,
    this.address = '',
    this.entityType = 'MASJID',
    this.hasMadrasa = false,
    this.verified = true,
    this.status = 'APPROVED',
    this.supporters = 0,
    this.followers = 0,
    this.committee = 0,
    this.established = 2000,
    this.capacity = 500,
    this.lat = 28.6692,
    this.lng = 77.4538,
    this.distanceKm = 1.0,
    this.following = false,
    this.muted = false,
    this.imageUrl,
    this.coverUrl,
    this.imamName,
    this.phone,
    this.whatsappChannelUrl,
    this.whatsappGroupUrl,
    this.directionsUrl,
    this.shareUrl,
    this.photos = const [],
    List<PrayerTimeItem>? prayerTimes,
  }) : prayerTimes = prayerTimes ?? PrayerTimeItem.fromApiMap(null);

  String get location => state.isNotEmpty ? '$area, $city, $state' : '$area, $city';
  String get fullAddress => address.isNotEmpty ? address : '$name, $area, $city';

  factory MasjidModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] is Map<String, dynamic>
        ? json['location'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawPhotos = json['photos'] is List ? json['photos'] as List : const [];
    final ptMap = json['prayerTimes'] is Map<String, dynamic>
        ? json['prayerTimes'] as Map<String, dynamic>
        : null;

    return MasjidModel(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString() ?? 'Masjid',
      area: (json['area'] ?? loc['area'] ?? '').toString(),
      city: (json['city'] ?? loc['city'] ?? '').toString(),
      state: (json['state'] ?? loc['state'] ?? '').toString(),
      about: json['about']?.toString() ?? '',
      address: (json['address'] ?? loc['address'] ?? '').toString(),
      entityType: json['entityType']?.toString() ?? 'MASJID',
      hasMadrasa: json['hasMadrasa'] == true,
      verified: json['verified'] == true || json['status'] == 'APPROVED',
      status: json['status']?.toString() ?? 'APPROVED',
      supporters: (json['supportersCount'] ?? json['supporters'] ?? 0) is num
          ? ((json['supportersCount'] ?? json['supporters'] ?? 0) as num).toInt()
          : 0,
      followers: (json['followers'] ?? 0) is num
          ? (json['followers'] as num).toInt()
          : 0,
      committee: (json['committeeMembersCount'] ?? json['committee'] ?? 0) is num
          ? ((json['committeeMembersCount'] ?? json['committee'] ?? 0) as num).toInt()
          : 0,
      established: (json['established'] as num?)?.toInt() ?? 2000,
      capacity: (json['capacity'] as num?)?.toInt() ?? 500,
      lat: ((json['lat'] ?? loc['lat'] ?? 28.6692) as num).toDouble(),
      lng: ((json['lng'] ?? loc['lng'] ?? 77.4538) as num).toDouble(),
      distanceKm: ((json['distanceKm'] ?? 1.0) as num).toDouble(),
      following: json['isFollowing'] == true || json['following'] == true,
      muted: json['muted'] == true,
      imageUrl: ApiClient.resolveUrl(json['imageUrl']?.toString()),
      coverUrl: ApiClient.resolveUrl(json['coverUrl']?.toString()),
      imamName: json['imamName']?.toString(),
      phone: json['phone']?.toString(),
      whatsappChannelUrl: json['whatsappChannelUrl']?.toString(),
      whatsappGroupUrl: json['whatsappGroupUrl']?.toString(),
      directionsUrl: (json['directionsUrl'] ?? loc['directionsUrl'])?.toString(),
      shareUrl: json['shareUrl']?.toString(),
      photos: rawPhotos
          .whereType<Map<String, dynamic>>()
          .map(MasjidPhotoModel.fromJson)
          .toList(),
      prayerTimes: PrayerTimeItem.fromApiMap(ptMap),
    );
  }
}

class AnnouncementModel {
  final String id;
  final String masjidId;
  final String? masjidName;
  String title;
  String body;
  String date;
  bool important;

  AnnouncementModel({
    required this.id,
    required this.masjidId,
    this.masjidName,
    required this.title,
    required this.body,
    required this.date,
    this.important = false,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final masjid = json['masjid'] is Map ? json['masjid'] as Map : null;
    final created = json['createdAt']?.toString();
    String formattedDate = json['date']?.toString() ?? '';
    if (formattedDate.isEmpty && created != null) {
      final dt = DateTime.tryParse(created)?.toLocal();
      if (dt != null) {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        final hh = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
        final mm = dt.minute.toString().padLeft(2, '0');
        final ap = dt.hour >= 12 ? 'PM' : 'AM';
        formattedDate = '${dt.day} ${months[dt.month - 1]}, $hh:$mm $ap';
      }
    }
    return AnnouncementModel(
      id: (json['id'] ?? '').toString(),
      masjidId: (json['masjidId'] ?? masjid?['id'] ?? '').toString(),
      masjidName: masjid?['name']?.toString(),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      date: formattedDate.isEmpty ? 'Recent' : formattedDate,
      important: json['important'] == true,
    );
  }
}

class JummaUpdateModel {
  final String id;
  final String masjidId;
  final String? masjidName;
  String khutbah;
  String jamaat;
  String topic;
  String speaker;

  JummaUpdateModel({
    required this.id,
    required this.masjidId,
    this.masjidName,
    required this.khutbah,
    required this.jamaat,
    required this.topic,
    required this.speaker,
  });

  factory JummaUpdateModel.fromJson(Map<String, dynamic> json) {
    final masjid = json['masjid'] is Map ? json['masjid'] as Map : null;
    return JummaUpdateModel(
      id: (json['id'] ?? '').toString(),
      masjidId: (json['masjidId'] ?? masjid?['id'] ?? '').toString(),
      masjidName: masjid?['name']?.toString(),
      khutbah: json['khutbah']?.toString() ?? '1:00 PM',
      jamaat: json['jamaat']?.toString() ?? '1:30 PM',
      topic: json['topic']?.toString() ?? 'Jumma Khutbah',
      speaker: json['speaker']?.toString() ?? 'Imam Sahab',
    );
  }
}
