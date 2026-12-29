import '../core/api_client.dart';

class SurahModel {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final int ayahCount;

  SurahModel({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.ayahCount,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      number: (json['number'] as num?)?.toInt() ?? 1,
      nameArabic: json['nameArabic']?.toString() ?? '',
      nameEnglish: json['nameEnglish']?.toString() ?? '',
      ayahCount: (json['ayahCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class AyahModel {
  final int id;
  final int surah;
  final int ayah;
  final int para;
  final int page;
  final String textArabic;
  final String? translation;
  final String? transliteration;

  AyahModel({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.para,
    required this.page,
    required this.textArabic,
    this.translation,
    this.transliteration,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json) {
    return AyahModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      surah: (json['surah'] as num?)?.toInt() ?? 1,
      ayah: (json['ayah'] as num?)?.toInt() ?? 1,
      para: (json['para'] as num?)?.toInt() ?? 1,
      page: (json['page'] as num?)?.toInt() ?? 1,
      textArabic: (json['textArabic'] ?? json['arabic'] ?? '').toString(),
      translation: json['translation']?.toString(),
      transliteration: json['transliteration']?.toString(),
    );
  }
}

class QuranProgressModel {
  final int surah;
  final int ayah;
  final int para;
  final int page;
  final int pagesRead;
  final double percent;
  final int? surahPercent;
  final int? paraPercent;

  QuranProgressModel({
    this.surah = 1,
    this.ayah = 1,
    this.para = 1,
    this.page = 1,
    this.pagesRead = 0,
    this.percent = 0,
    this.surahPercent,
    this.paraPercent,
  });

  factory QuranProgressModel.fromJson(Map<String, dynamic> json) {
    return QuranProgressModel(
      surah: (json['surah'] as num?)?.toInt() ?? 1,
      ayah: (json['ayah'] as num?)?.toInt() ?? 1,
      para: (json['para'] as num?)?.toInt() ?? 1,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pagesRead: (json['pagesRead'] as num?)?.toInt() ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
      surahPercent: (json['surahPercent'] as num?)?.toInt(),
      paraPercent: (json['paraPercent'] as num?)?.toInt(),
    );
  }
}

class BookmarkModel {
  final int id;
  final int surah;
  final int ayah;

  BookmarkModel({required this.id, required this.surah, required this.ayah});

  factory BookmarkModel.fromJson(Map<String, dynamic> json) {
    return BookmarkModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      surah: (json['surah'] as num?)?.toInt() ?? 1,
      ayah: (json['ayah'] as num?)?.toInt() ?? 1,
    );
  }
}

class LessonModel {
  final String id;
  final String title;
  final int position;
  final String? body;
  final String? videoUrl;
  final String? liveUrl;
  final DateTime? startsAt;
  final bool isPreview;
  bool completed;

  LessonModel({
    required this.id,
    required this.title,
    this.position = 0,
    this.body,
    this.videoUrl,
    this.liveUrl,
    this.startsAt,
    this.isPreview = false,
    this.completed = false,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      id: (json['id'] ?? '').toString(),
      title: json['title']?.toString() ?? '',
      position: (json['position'] as num?)?.toInt() ?? 0,
      body: json['body']?.toString(),
      videoUrl: ApiClient.resolveUrl(json['videoUrl']?.toString()),
      liveUrl: json['liveUrl']?.toString(),
      startsAt: json['startsAt'] != null
          ? DateTime.tryParse(json['startsAt'].toString())
          : null,
      isPreview: json['isPreview'] == true,
      completed: json['completed'] == true,
    );
  }
}

class ContentModel {
  final String id;
  final String type; // COURSE | BOOK | KIDS | DUA | BAYAN
  final String title;
  final String summary;
  final String? body;
  final String? fileUrl;
  final int price;
  final bool purchased;
  final List<LessonModel> lessons;

  ContentModel({
    required this.id,
    required this.type,
    required this.title,
    this.summary = '',
    this.body,
    this.fileUrl,
    this.price = 0,
    this.purchased = false,
    this.lessons = const [],
  });

  factory ContentModel.fromJson(Map<String, dynamic> json) {
    final rawLessons =
        json['lessons'] is List ? json['lessons'] as List : const [];
    return ContentModel(
      id: (json['id'] ?? '').toString(),
      type: json['type']?.toString() ?? 'COURSE',
      title: json['title']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      body: json['body']?.toString(),
      fileUrl: ApiClient.resolveUrl(json['fileUrl']?.toString()),
      price: (json['price'] as num?)?.toInt() ?? 0,
      purchased: json['purchased'] == true || ((json['price'] ?? 0) == 0),
      lessons: rawLessons
          .whereType<Map<String, dynamic>>()
          .map(LessonModel.fromJson)
          .toList(),
    );
  }
}

class ProductModel {
  final String id;
  final String title;
  final String description;
  final int price;
  final int stock;
  final String? imageUrl;

  ProductModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.price,
    this.stock = 0,
    this.imageUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] ?? '').toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      imageUrl: ApiClient.resolveUrl(json['imageUrl']?.toString()),
    );
  }
}

class OrderModel {
  final String id;
  final String productTitle;
  final int quantity;
  final int total;
  final String status;
  final String fulfilment;

  OrderModel({
    required this.id,
    required this.productTitle,
    required this.quantity,
    required this.total,
    required this.status,
    required this.fulfilment,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final p = json['product'] is Map ? json['product'] as Map : null;
    return OrderModel(
      id: (json['id'] ?? '').toString(),
      productTitle: (p?['title'] ?? json['productTitle'] ?? 'Item').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      total: (json['amount'] ?? json['total'] ?? 0) is num
          ? ((json['amount'] ?? json['total'] ?? 0) as num).toInt()
          : 0,
      status: json['status']?.toString() ?? 'PENDING',
      fulfilment: json['fulfilment']?.toString() ?? 'PENDING',
    );
  }
}
