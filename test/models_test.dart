import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/models/adventurer.dart';
import 'package:guildaquest/models/chronicle_entry.dart';
import 'package:guildaquest/models/expedition.dart';
import 'package:guildaquest/models/monster.dart';
import 'package:guildaquest/models/quest.dart';

const _adventurer = Adventurer(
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

void main() {
  group('títulos honorários', () {
    Adventurer atLevel(int level) => _adventurer.copyWith(level: level);

    test('faixas de nível', () {
      expect(atLevel(1).title, 'Novato');
      expect(atLevel(2).title, 'Novato');
      expect(atLevel(3).title, 'Aventureiro');
      expect(atLevel(5).title, 'Aventureiro');
      expect(atLevel(6).title, 'Veterano');
      expect(atLevel(9).title, 'Veterano');
      expect(atLevel(10).title, 'Herói');
      expect(atLevel(14).title, 'Herói');
      expect(atLevel(15).title, 'Lenda');
    });
  });

  group('serialização JSON (ida e volta)', () {
    test('Adventurer', () {
      final restored = Adventurer.fromJson(_adventurer.toJson());
      expect(restored.id, _adventurer.id);
      expect(restored.name, _adventurer.name);
      expect(restored.level, _adventurer.level);
      expect(restored.goldBalance, _adventurer.goldBalance);
      expect(restored.xp, _adventurer.xp);
      expect(restored.power, _adventurer.power);
    });

    test('Quest', () {
      final restored = Quest.fromJson(_quest.toJson());
      expect(restored.title, _quest.title);
      expect(restored.difficulty, _quest.difficulty);
      expect(restored.reward, _quest.reward);
    });

    test('Monster', () {
      final restored = Monster.fromJson(_monster.toJson());
      expect(restored.index, _monster.index);
      expect(restored.challengeRating, _monster.challengeRating);
      expect(restored.hitPoints, _monster.hitPoints);
    });

    test('Expedition preserva grupo, status e flags', () {
      final expedition = Expedition(
        id: 'e1',
        quest: _quest,
        monster: _monster,
        adventurers: const [_adventurer],
        groupPower: 60,
        successChance: 55,
        riskLevel: 'Médio',
        status: ExpeditionStatus.pending,
        totalReward: 450,
        rewardPerMember: 450,
        acceptedAdventurerIds: const ['a1'],
        isReopened: true,
      );
      final restored = Expedition.fromJson(expedition.toJson());
      expect(restored.id, 'e1');
      expect(restored.quest.title, _quest.title);
      expect(restored.monster.index, _monster.index);
      expect(restored.adventurers, hasLength(1));
      expect(restored.status, ExpeditionStatus.pending);
      expect(restored.acceptedAdventurerIds, ['a1']);
      expect(restored.isReopened, isTrue);
    });

    test('ChronicleEntry', () {
      final entry = ChronicleEntry(
        id: 'c1',
        type: 'victory',
        text: 'Kael derrotou o Troll.',
        date: DateTime(2026, 6, 12, 14, 30),
      );
      final restored = ChronicleEntry.fromJson(entry.toJson());
      expect(restored.type, 'victory');
      expect(restored.text, entry.text);
      expect(restored.date, entry.date);
    });
  });

  group('ExpeditionStatus', () {
    test('lista todos os status nas opções de filtro', () {
      expect(ExpeditionStatus.all, [
        'Pendente',
        'Em andamento',
        'Concluída',
        'Falhou',
      ]);
    });
  });
}
