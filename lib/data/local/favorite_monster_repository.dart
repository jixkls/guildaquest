import 'package:shared_preferences/shared_preferences.dart';

/// Guarda os índices dos monstros favoritados no Bestiário.
class FavoriteMonsterRepository {
  FavoriteMonsterRepository._();
  static final instance = FavoriteMonsterRepository._();

  static const _key = 'favorite_monsters';
  final Set<String> _indexes = {};

  bool isFavorite(String index) => _indexes.contains(index);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key);
    if (raw != null) _indexes.addAll(raw);
  }

  Future<void> toggle(String index) async {
    if (!_indexes.remove(index)) {
      _indexes.add(index);
    }
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _indexes.toList());
  }
}
