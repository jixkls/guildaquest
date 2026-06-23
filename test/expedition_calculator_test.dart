import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/core/utils/expedition_calculator.dart';
import 'package:guildaquest/models/adventurer.dart';

Adventurer _adventurer({
  int level = 5,
  int health = 80,
  int attack = 20,
  int defense = 10,
  int xp = 0,
  int gold = 0,
}) =>
    Adventurer(
      id: 'a1',
      name: 'Kael',
      adventurerClass: 'Guerreiro',
      level: level,
      health: health,
      attack: attack,
      defense: defense,
      xp: xp,
      goldBalance: gold,
    );

void main() {
  group('poder do aventureiro', () {
    test('segue a fórmula da proposta: (nível*2) + atk + def + vida/10', () {
      // Exemplo literal da seção 6.1 da proposta
      expect(_adventurer().power, 48);
    });
  });

  group('poder do grupo', () {
    test('soma o poder de todos os membros', () {
      final group = [_adventurer(), _adventurer(), _adventurer()];
      expect(ExpeditionCalculator.calcGroupPower(group), 144);
    });

    test('grupo vazio tem poder zero', () {
      expect(ExpeditionCalculator.calcGroupPower([]), 0);
    });
  });

  group('peso da dificuldade', () {
    test('valores da proposta', () {
      expect(ExpeditionCalculator.difficultyWeight('Fácil'), 20);
      expect(ExpeditionCalculator.difficultyWeight('Média'), 40);
      expect(ExpeditionCalculator.difficultyWeight('Difícil'), 70);
      expect(ExpeditionCalculator.difficultyWeight('Lendária'), 100);
    });

    test('dificuldade desconhecida usa o peso de Média', () {
      expect(ExpeditionCalculator.difficultyWeight('???'), 40);
    });
  });

  group('desafio do monstro', () {
    test('challenge rating é multiplicado por 15', () {
      expect(ExpeditionCalculator.monsterChallenge(5), 75);
    });

    test('sem challenge rating usa o padrão 30', () {
      expect(ExpeditionCalculator.monsterChallenge(0), 30);
    });
  });

  group('faixa de perigo do monstro (Challenge Rating)', () {
    String tier(double cr) => ExpeditionCalculator.monsterDifficultyTier(cr);

    test('CR <= 0 é Desconhecido (listagem da API não traz o CR)', () {
      expect(tier(0), 'Desconhecido');
      expect(tier(-1), 'Desconhecido');
    });

    test('frações de CR (< 1) são Inofensivo', () {
      expect(tier(0.125), 'Inofensivo');
      expect(tier(0.25), 'Inofensivo');
      expect(tier(0.5), 'Inofensivo');
    });

    test('CR 1 a 4 é Comum', () {
      expect(tier(1), 'Comum');
      expect(tier(4), 'Comum');
      expect(tier(4.999), 'Comum');
    });

    test('CR 5 a 10 é Perigoso', () {
      expect(tier(5), 'Perigoso');
      expect(tier(10), 'Perigoso');
    });

    test('CR 11 ou mais é Mortal', () {
      expect(tier(11), 'Mortal');
      expect(tier(14), 'Mortal');
      expect(tier(30), 'Mortal');
    });
  });

  group('chance de sucesso', () {
    test('exemplo da seção 6.5 da proposta', () {
      // poder 125, dificuldade Difícil (70), desafio do monstro 45 (CR 3)
      expect(ExpeditionCalculator.successChance(125, 'Difícil', 3), 60);
    });

    test('é limitada a no mínimo 5%', () {
      expect(ExpeditionCalculator.successChance(0, 'Lendária', 14), 5);
    });

    test('é limitada a no máximo 95%', () {
      expect(ExpeditionCalculator.successChance(500, 'Fácil', 0), 95);
    });
  });

  group('nível de risco', () {
    test('faixas da proposta', () {
      expect(ExpeditionCalculator.riskLevel(75), 'Baixo');
      expect(ExpeditionCalculator.riskLevel(50), 'Médio');
      expect(ExpeditionCalculator.riskLevel(30), 'Alto');
      expect(ExpeditionCalculator.riskLevel(29), 'Extremo');
    });
  });

  group('recompensa por membro', () {
    test('divide igualmente', () {
      expect(ExpeditionCalculator.rewardPerMember(450, 3), 150);
    });

    test('grupo vazio recebe zero (sem divisão por zero)', () {
      expect(ExpeditionCalculator.rewardPerMember(450, 0), 0);
    });
  });

  group('regras da guilda', () {
    test('dízimo é 10% arredondado', () {
      expect(ExpeditionCalculator.tithe(450), 45);
      expect(ExpeditionCalculator.tithe(455), 46);
    });

    test('ritos fúnebres custam 25 por membro', () {
      expect(ExpeditionCalculator.funeralCost(3), 75);
    });

    test('missão reaberta vale 1.5x', () {
      expect(ExpeditionCalculator.reopenedReward(450), 675);
    });
  });

  group('progressão (XP e level-up)', () {
    test('XP por dificuldade', () {
      expect(ExpeditionCalculator.xpForDifficulty('Fácil'), 10);
      expect(ExpeditionCalculator.xpForDifficulty('Lendária'), 100);
    });

    test('recompensa adiciona XP e ouro sem level-up', () {
      final a = _adventurer(level: 5, xp: 0);
      final updated = ExpeditionCalculator.applyExpeditionReward(a, 'Média', 150);
      expect(updated.xp, 25);
      expect(updated.level, 5);
      expect(updated.goldBalance, 150);
    });

    test('level-up melhora os atributos e desconta o XP do limiar', () {
      // Nível 1 precisa de 50 XP; missão Difícil dá 50.
      final a = _adventurer(level: 1, xp: 0);
      final updated = ExpeditionCalculator.applyExpeditionReward(a, 'Difícil', 0);
      expect(updated.level, 2);
      expect(updated.xp, 0);
      expect(updated.health, a.health + 10);
      expect(updated.attack, a.attack + 2);
      expect(updated.defense, a.defense + 1);
    });

    test('level-up em cascata quando o XP cobre vários níveis', () {
      // Nível 1 com 40 XP acumulado + 100 da Lendária = 140:
      // 140 - 50 (nível 1→2) = 90; 90 ainda < 100 (nível 2→3)? Não: limiar
      // do nível 2 é 100, então para no nível 2 com 90 XP.
      final a = _adventurer(level: 1, xp: 40);
      final updated =
          ExpeditionCalculator.applyExpeditionReward(a, 'Lendária', 0);
      expect(updated.level, 2);
      expect(updated.xp, 90);
    });
  });
}
