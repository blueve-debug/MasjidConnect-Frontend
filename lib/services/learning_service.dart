import '../core/api_client.dart';
import '../models/learning_model.dart';

class LearningService {
  final ApiClient _client = ApiClient.instance;

  Future<List<SurahModel>> getSurahs() async {
    final data = await _client.get('/app/quran/surahs');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(SurahModel.fromJson)
        .toList();
  }

  Future<List<AyahModel>> getSurahAyahs(int number) async {
    final data = await _client.get('/app/quran/surahs/$number');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AyahModel.fromJson)
        .toList();
  }

  Future<List<AyahModel>> getParaAyahs(int number) async {
    final data = await _client.get('/app/quran/paras/$number');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AyahModel.fromJson)
        .toList();
  }

  Future<List<AyahModel>> getPageAyahs(int number) async {
    final data = await _client.get('/app/quran/pages/$number');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AyahModel.fromJson)
        .toList();
  }

  Future<QuranProgressModel?> getProgress() async {
    final data = await _client.get('/app/quran/progress');
    if (data == null || data is! Map<String, dynamic>) return null;
    return QuranProgressModel.fromJson(data);
  }

  Future<QuranProgressModel> saveProgress({
    required int surah,
    required int ayah,
    required int para,
    required int page,
    required int pagesRead,
  }) async {
    final data = await _client.put(
      '/app/quran/progress',
      body: {
        'surah': surah,
        'ayah': ayah,
        'para': para,
        'page': page,
        'pagesRead': pagesRead,
      },
    );
    return QuranProgressModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<List<BookmarkModel>> getBookmarks() async {
    final data = await _client.get('/app/quran/bookmarks');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(BookmarkModel.fromJson)
        .toList();
  }

  Future<BookmarkModel> addBookmark(int surah, int ayah) async {
    final data = await _client.post(
      '/app/quran/bookmarks',
      body: {'surah': surah, 'ayah': ayah},
    );
    return BookmarkModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<void> removeBookmark(int id) async {
    await _client.delete('/app/quran/bookmarks/$id');
  }

  Future<List<ContentModel>> getContents({String? type}) async {
    final data = await _client.get(
      '/app/content',
      query: {if (type != null && type.isNotEmpty) 'type': type},
    );
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ContentModel.fromJson)
        .toList();
  }

  Future<ContentModel> getContentById(String id) async {
    final data = await _client.get('/app/content/$id');
    return ContentModel.fromJson((data as Map<String, dynamic>?) ?? {});
  }

  Future<Map<String, dynamic>> purchaseContent(String id) async {
    final data = await _client.post('/app/content/$id/purchase');
    return (data as Map<String, dynamic>?) ?? {};
  }

  Future<void> completeLesson(String lessonId) async {
    await _client.post('/app/lessons/$lessonId/complete');
  }

  Future<List<ProductModel>> getProducts() async {
    final data = await _client.get('/app/products');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();
  }

  Future<List<OrderModel>> getMyOrders() async {
    final data = await _client.get('/app/orders');
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> placeOrder({
    required String productId,
    required int quantity,
    required String address,
  }) async {
    final data = await _client.post(
      '/app/orders',
      body: {
        'productId': productId,
        'quantity': quantity,
        'address': address,
      },
    );
    return (data as Map<String, dynamic>?) ?? {};
  }
}
