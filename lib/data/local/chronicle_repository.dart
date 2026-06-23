import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../models/chronicle_entry.dart';

/// Diário de eventos da guilda: expedições, vitórias, mortes, contratações.
class ChronicleRepository {
  ChronicleRepository._();
  static final instance = ChronicleRepository._();

  static const _key = 'chronicles';
  static const _maxEntries = 100;
  final List<ChronicleEntry> _items = [];

  /// Mais recentes primeiro.
  List<ChronicleEntry> getAll() => List.unmodifiable(_items.reversed.toList());

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = json.decode(raw) as List<dynamic>;
      _items.addAll(
        list.map((e) => ChronicleEntry.fromJson(e as Map<String, dynamic>)),
      );
    }
  }

  Future<void> add(String type, String text) async {
    _items.add(ChronicleEntry(
      id: const Uuid().v4(),
      type: type,
      text: text,
      date: DateTime.now(),
    ));
    if (_items.length > _maxEntries) {
      _items.removeRange(0, _items.length - _maxEntries);
    }
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(_items.map((e) => e.toJson()).toList()),
    );
  }
}
