import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/models/adventurer.dart';
import 'package:guildaquest/models/expedition.dart';
import 'package:guildaquest/models/monster.dart';
import 'package:guildaquest/models/quest.dart';

const _kael = Adventurer(
  id: 'a1',
  name: 'Kael, o Bravo',
  adventurerClass: 'Guerreiro',
  level: 8,
  health: 120,
  attack: 32,
  defense: 18,
  goldBalance: 150,
  xp: 40,
);

const _quest = Quest(
  id: 'q1',
  title: 'Eliminar Troll da Ponte Antiga',
  region: 'Vale Sombrio',
  difficulty: 'Difícil',
  reward: 450,
  description: 'Moradores relatam ataques próximos à ponte.',
  targetMonster: 'Troll',
);

const _monster = Monster(
  index: 'troll',
  name: 'Troll',
  type: 'giant',
  size: 'Large',
  hitPoints: 84,
  armorClass: 15,
  challengeRating: 5,
);

Expedition _pendingWith(List<Adventurer> group, {List<String> accepted = const []}) =>
    Expedition(
      id: 'e1',
      quest: _quest,
      monster: _monster,
      adventurers: group,
      groupPower: 60,
      successChance: 55,
      riskLevel: 'Médio',
      status: ExpeditionStatus.pending,
      totalReward: 450,
      rewardPerMember: 450,
      acceptedAdventurerIds: accepted,
    );

void main() {
  group('retrato do aventureiro (photoPath)', () {
    test('definir um caminho e persistir na ida e volta', () {
      final withPhoto = _kael.copyWith(photoPath: '/fotos/kael.png');
      expect(withPhoto.photoPath, '/fotos/kael.png');

      final restored = Adventurer.fromJson(withPhoto.toJson());
      expect(restored.photoPath, '/fotos/kael.png');
    });

    test('copyWith sem photoPath preserva o valor atual', () {
      final withPhoto = _kael.copyWith(photoPath: '/fotos/kael.png');
      final renamed = withPhoto.copyWith(name: 'Kael, o Lendário');
      expect(renamed.photoPath, '/fotos/kael.png');
    });

    test('copyWith com photoPath: null limpa o retrato explicitamente', () {
      final withPhoto = _kael.copyWith(photoPath: '/fotos/kael.png');
      final cleared = withPhoto.copyWith(photoPath: null);
      expect(cleared.photoPath, isNull);
    });

    test('aventureiro sem retrato serializa photoPath nulo', () {
      expect(_kael.photoPath, isNull);
      final restored = Adventurer.fromJson(_kael.toJson());
      expect(restored.photoPath, isNull);
    });
  });

  group('aceitar / recusar expedição', () {
    test('aceitar adiciona o id à lista de aceites', () {
      final exped = _pendingWith(const [_kael]);
      final accepted = exped.copyWith(
        acceptedAdventurerIds: [...exped.acceptedAdventurerIds, _kael.id],
      );
      expect(accepted.acceptedAdventurerIds, contains(_kael.id));
      expect(accepted.adventurers, hasLength(1));
    });

    test('recusar remove o aventureiro do grupo e dos aceites', () {
      final exped = _pendingWith(const [_kael], accepted: const ['a1']);
      final refused = exped.copyWith(
        adventurers: exped.adventurers.where((a) => a.id != _kael.id).toList(),
        acceptedAdventurerIds:
            exped.acceptedAdventurerIds.where((id) => id != _kael.id).toList(),
      );
      expect(refused.adventurers, isEmpty);
      expect(refused.acceptedAdventurerIds, isEmpty);
    });

    test('recusar preserva os demais membros e aceites', () {
      const lyra = Adventurer(
        id: 'a2',
        name: 'Lyra',
        adventurerClass: 'Maga',
        level: 6,
        health: 70,
        attack: 28,
        defense: 10,
      );
      final exped =
          _pendingWith(const [_kael, lyra], accepted: const ['a1', 'a2']);
      final refused = exped.copyWith(
        adventurers: exped.adventurers.where((a) => a.id != _kael.id).toList(),
        acceptedAdventurerIds:
            exped.acceptedAdventurerIds.where((id) => id != _kael.id).toList(),
      );
      expect(refused.adventurers.map((a) => a.id), ['a2']);
      expect(refused.acceptedAdventurerIds, ['a2']);
    });
  });
}
