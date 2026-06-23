import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/expedition_calculator.dart';
import '../../models/expedition.dart';
import 'adventurer_repository.dart';

class ExpeditionRepository {
  ExpeditionRepository._();
  static final instance = ExpeditionRepository._();

  static const _key = 'expeditions';
  final List<Expedition> _items = [];

  List<Expedition> getAll() => List.unmodifiable(_items);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = json.decode(raw) as List<dynamic>;
      _items.addAll(list.map((e) => Expedition.fromJson(e as Map<String, dynamic>)));
    }
  }

  Future<void> save(Expedition expedition) async {
    final idx = _items.indexWhere((e) => e.id == expedition.id);
    if (idx >= 0) {
      _items[idx] = expedition;
    } else {
      _items.add(expedition);
    }
    await _persist();
  }

  /// Marca a expedição como falha, deleta todos os aventureiros dela,
  /// e cria uma nova expedição reaberta (sem grupo) com recompensa maior.
  /// O novo grupo é montado depois pelo botão "Montar grupo" do histórico.
  Future<void> handleFailure(Expedition e) async {
    final failed = e.copyWith(status: ExpeditionStatus.failed);
    await save(failed);

    for (final adventurer in e.adventurers) {
      await AdventurerRepository.instance.delete(adventurer.id);
    }

    final reopened = Expedition(
      id: const Uuid().v4(),
      quest: e.quest,
      monster: e.monster,
      adventurers: const [],
      groupPower: 0,
      successChance: 5,
      riskLevel: 'Extremo',
      status: ExpeditionStatus.pending,
      totalReward: ExpeditionCalculator.reopenedReward(e.totalReward),
      rewardPerMember: 0,
      acceptedAdventurerIds: const [],
      isReopened: true,
    );
    await save(reopened);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(_items.map((e) => e.toJson()).toList()),
    );
  }
}
