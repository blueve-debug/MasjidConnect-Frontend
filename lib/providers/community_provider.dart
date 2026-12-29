import 'package:flutter/material.dart';
import '../models/community_model.dart';
import '../services/community_service.dart';

class CommunityProvider extends ChangeNotifier {
  final CommunityService _service = CommunityService();

  bool _loading = false;
  String? _error;
  List<GroupModel> _groups = [];
  List<CommunityItemModel> _items = [];

  bool get loading => _loading;
  String? get error => _error;
  List<GroupModel> get groups => _groups;
  List<CommunityItemModel> get items => _items;
  List<CommunityItemModel> get events =>
      _items.where((i) => i.type == 'EVENT').toList();
  List<CommunityItemModel> get helpItems =>
      _items.where((i) => i.type == 'HELP' || i.type == 'VOLUNTEER').toList();

  Future<void> loadAll({String? city}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await Future.wait([
        _service.getGroups(city: city),
        _service.getCommunityItems(city: city),
      ]);
      _groups = res[0] as List<GroupModel>;
      _items = res[1] as List<CommunityItemModel>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleJoinGroup(GroupModel g) async {
    final prev = g.joined;
    g.joined = !prev;
    notifyListeners();
    try {
      if (g.joined) {
        await _service.joinGroup(g.id);
      } else {
        await _service.leaveGroup(g.id);
      }
      return true;
    } catch (e) {
      g.joined = prev;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleInterest(CommunityItemModel item) async {
    try {
      await _service.expressInterest(item.id);
      item.interested = true;
      item.interestCount += 1;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> createCommunityItem({
    required String type,
    required String title,
    required String body,
    required String city,
    String? contact,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final created = await _service.createCommunityItem(
        type: type,
        title: title,
        body: body,
        city: city,
        contact: contact,
      );
      _items.insert(0, created);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<GroupMessageModel>> fetchMessages(String groupId) =>
      _service.getGroupMessages(groupId);

  Future<GroupMessageModel?> sendMessage(String groupId, String body) async {
    try {
      return await _service.sendGroupMessage(groupId, body);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }
}
