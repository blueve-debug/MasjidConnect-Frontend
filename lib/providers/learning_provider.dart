import 'package:flutter/material.dart';
import '../models/learning_model.dart';
import '../services/learning_service.dart';

class LearningProvider extends ChangeNotifier {
  final LearningService _service = LearningService();

  bool _loading = false;
  String? _error;
  List<SurahModel> _surahs = [];
  List<ContentModel> _contents = [];
  QuranProgressModel? _progress;
  List<BookmarkModel> _bookmarks = [];
  List<ProductModel> _products = [];
  List<OrderModel> _orders = [];

  bool get loading => _loading;
  String? get error => _error;
  List<SurahModel> get surahs => _surahs;
  List<ContentModel> get contents => _contents;
  QuranProgressModel? get progress => _progress;
  List<BookmarkModel> get bookmarks => _bookmarks;
  List<ProductModel> get products => _products;
  List<OrderModel> get orders => _orders;

  List<ContentModel> byType(String type) =>
      _contents.where((c) => c.type.toUpperCase() == type.toUpperCase()).toList();

  Future<void> loadAll() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await Future.wait([
        _service.getSurahs(),
        _service.getContents(),
      ]);
      _surahs = res[0] as List<SurahModel>;
      _contents = res[1] as List<ContentModel>;

      try {
        _progress = await _service.getProgress();
        _bookmarks = await _service.getBookmarks();
      } catch (_) {}
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<AyahModel>> fetchSurahAyahs(int surahNumber) =>
      _service.getSurahAyahs(surahNumber);

  Future<List<AyahModel>> fetchParaAyahs(int paraNumber) =>
      _service.getParaAyahs(paraNumber);

  Future<void> saveProgress({
    required int surah,
    required int ayah,
    required int para,
    required int page,
    required int pagesRead,
  }) async {
    try {
      _progress = await _service.saveProgress(
        surah: surah,
        ayah: ayah,
        para: para,
        page: page,
        pagesRead: pagesRead,
      );
      notifyListeners();
    } catch (_) {}
  }

  Future<void> addBookmark(int surah, int ayah) async {
    try {
      final b = await _service.addBookmark(surah, ayah);
      _bookmarks.insert(0, b);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> removeBookmark(int id) async {
    try {
      await _service.removeBookmark(id);
      _bookmarks.removeWhere((b) => b.id == id);
      notifyListeners();
    } catch (_) {}
  }

  Future<ContentModel> fetchContentDetail(String id) =>
      _service.getContentById(id);

  Future<bool> completeLesson(String lessonId) async {
    try {
      await _service.completeLesson(lessonId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadMarketplace() async {
    _loading = true;
    notifyListeners();
    try {
      _products = await _service.getProducts();
      try {
        _orders = await _service.getMyOrders();
      } catch (_) {}
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
