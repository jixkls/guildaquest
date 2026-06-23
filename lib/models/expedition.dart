import 'adventurer.dart';
import 'monster.dart';
import 'quest.dart';

/// Valores válidos para [Expedition.status]. São persistidos como texto,
/// então não devem ser renomeados sem migrar os dados salvos.
abstract final class ExpeditionStatus {
  static const pending = 'Pendente';
  static const inProgress = 'Em andamento';
  static const concluded = 'Concluída';
  static const failed = 'Falhou';

  static const all = [pending, inProgress, concluded, failed];
}

class Expedition {
  final String id;
  final Quest quest;
  final Monster monster;
  final List<Adventurer> adventurers;
  final double groupPower;
  final double successChance;
  final String riskLevel;
  final String status;
  final int totalReward;
  final double rewardPerMember;
  final List<String> acceptedAdventurerIds;
  final bool isReopened;

  const Expedition({
    required this.id,
    required this.quest,
    required this.monster,
    required this.adventurers,
    required this.groupPower,
    required this.successChance,
    required this.riskLevel,
    required this.status,
    required this.totalReward,
    required this.rewardPerMember,
    this.acceptedAdventurerIds = const [],
    this.isReopened = false,
  });

  Expedition copyWith({
    String? status,
    List<Adventurer>? adventurers,
    List<String>? acceptedAdventurerIds,
  }) =>
      Expedition(
        id: id,
        quest: quest,
        monster: monster,
        adventurers: adventurers ?? this.adventurers,
        groupPower: groupPower,
        successChance: successChance,
        riskLevel: riskLevel,
        status: status ?? this.status,
        totalReward: totalReward,
        rewardPerMember: rewardPerMember,
        acceptedAdventurerIds: acceptedAdventurerIds ?? this.acceptedAdventurerIds,
        isReopened: isReopened,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'quest': quest.toJson(),
        'monster': monster.toJson(),
        'adventurers': adventurers.map((a) => a.toJson()).toList(),
        'groupPower': groupPower,
        'successChance': successChance,
        'riskLevel': riskLevel,
        'status': status,
        'totalReward': totalReward,
        'rewardPerMember': rewardPerMember,
        'acceptedAdventurerIds': acceptedAdventurerIds,
        'isReopened': isReopened,
      };

  factory Expedition.fromJson(Map<String, dynamic> json) => Expedition(
        id: json['id'] as String,
        quest: Quest.fromJson(json['quest'] as Map<String, dynamic>),
        monster: Monster.fromJson(json['monster'] as Map<String, dynamic>),
        adventurers: (json['adventurers'] as List<dynamic>)
            .map((e) => Adventurer.fromJson(e as Map<String, dynamic>))
            .toList(),
        groupPower: ((json['groupPower']) as num).toDouble(),
        successChance: ((json['successChance']) as num).toDouble(),
        riskLevel: json['riskLevel'] as String,
        status: json['status'] as String,
        totalReward: json['totalReward'] as int,
        rewardPerMember: ((json['rewardPerMember']) as num).toDouble(),
        acceptedAdventurerIds:
            (json['acceptedAdventurerIds'] as List<dynamic>?)
                    ?.map((e) => e as String)
                    .toList() ??
                [],
        isReopened: json['isReopened'] as bool? ?? false,
      );
}
