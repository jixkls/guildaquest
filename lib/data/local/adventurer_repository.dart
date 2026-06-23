import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/adventurer.dart';

class AdventurerRepository {
  AdventurerRepository._();
  static final instance = AdventurerRepository._();

  static const _key = 'adventurers';
  final List<Adventurer> _items = [];

  List<Adventurer> getAll() => List.unmodifiable(_items);

  Adventurer? getById(String id) {
    final idx = _items.indexWhere((a) => a.id == id);
    return idx >= 0 ? _items[idx] : null;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = json.decode(raw) as List<dynamic>;
      _items.addAll(list.map((e) => Adventurer.fromJson(e as Map<String, dynamic>)));
    }
  }

  Future<void> save(Adventurer adventurer) async {
    final idx = _items.indexWhere((a) => a.id == adventurer.id);
    if (idx >= 0) {
      _items[idx] = adventurer;
    } else {
      _items.add(adventurer);
    }
    await _persist();
  }

  Future<void> delete(String id) async {
    _items.removeWhere((a) => a.id == id);
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(_items.map((a) => a.toJson()).toList()));
  }
}
