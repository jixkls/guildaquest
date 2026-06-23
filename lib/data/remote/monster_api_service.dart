import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/monster.dart';

class MonsterApiService {
  static const _base = 'https://www.dnd5eapi.co/api/2014';

  static final _fallback = [
    const Monster(
      index: 'goblin',
      name: 'Goblin',
      type: 'humanoid',
      size: 'Small',
      hitPoints: 7,
      armorClass: 15,
      challengeRating: 0.25,
    ),
    const Monster(
      index: 'troll',
      name: 'Troll',
      type: 'giant',
      size: 'Large',
      hitPoints: 84,
      armorClass: 15,
      challengeRating: 5,
    ),
    const Monster(
      index: 'adult-black-dragon',
      name: 'Adult Black Dragon',
      type: 'dragon',
      size: 'Huge',
      hitPoints: 195,
      armorClass: 19,
      challengeRating: 14,
    ),
    const Monster(
      index: 'skeleton',
      name: 'Skeleton',
      type: 'undead',
      size: 'Medium',
      hitPoints: 13,
      armorClass: 13,
      challengeRating: 0.25,
    ),
    const Monster(
      index: 'zombie',
      name: 'Zombie',
      type: 'undead',
      size: 'Medium',
      hitPoints: 22,
      armorClass: 8,
      challengeRating: 0.25,
    ),
  ];

  Future<List<Monster>> fetchAllMonsters() async {
    try {
      final uri = Uri.parse('$_base/monsters');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return List.from(_fallback);
      final data = json.decode(response.body) as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>;
      return results
          .map((e) => Monster.fromListJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List.from(_fallback);
    }
  }

  Future<Monster> getDetail(String index) async {
    try {
      final uri = Uri.parse('$_base/monsters/$index');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        return _fallback.firstWhere(
          (m) => m.index == index,
          orElse: () => _fallback.first,
        );
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      return Monster.fromDetailJson(data);
    } catch (_) {
      return _fallback.firstWhere(
        (m) => m.index == index,
        orElse: () => _fallback.first,
      );
    }
  }
}
