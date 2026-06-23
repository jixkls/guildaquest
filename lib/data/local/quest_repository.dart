import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/quest.dart';

class QuestRepository {
  QuestRepository._();
  static final instance = QuestRepository._();

  static const _key = 'quests';
  final List<Quest> _items = [];

  List<Quest> getAll() => List.unmodifiable(_items);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = json.decode(raw) as List<dynamic>;
      _items.addAll(list.map((e) => Quest.fromJson(e as Map<String, dynamic>)));
    }
  }

  Future<void> save(Quest quest) async {
    final idx = _items.indexWhere((q) => q.id == quest.id);
    if (idx >= 0) {
      _items[idx] = quest;
    } else {
      _items.add(quest);
    }
    await _persist();
  }

  Future<void> delete(String id) async {
    _items.removeWhere((q) => q.id == id);
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(_items.map((q) => q.toJson()).toList()));
  }
}
