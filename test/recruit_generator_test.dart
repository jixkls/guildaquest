import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/core/utils/recruit_generator.dart';

void main() {
  group('RecruitGenerator', () {
    test('gera candidatos sempre válidos', () {
      final rng = Random(42);
      const validClasses = [
        'Guerreiro', 'Mago', 'Arqueiro', 'Curandeiro', 'Ladino', 'Paladino',
      ];

      for (var i = 0; i < 200; i++) {
        final a = RecruitGenerator.generate(rng);
        expect(a.name, isNotEmpty);
        expect(a.name, contains(','), reason: 'nome deve ter epíteto');
        expect(validClasses, contains(a.adventurerClass));
        expect(a.level, inInclusiveRange(1, 6));
        expect(a.health, greaterThan(0));
        expect(a.attack, greaterThan(0));
        expect(a.defense, greaterThan(0));
        expect(a.xp, 0);
        expect(a.goldBalance, 0);
      }
    });

    test('candidatos têm ids únicos', () {
      final rng = Random(7);
      final ids = List.generate(50, (_) => RecruitGenerator.generate(rng).id);
      expect(ids.toSet().length, 50);
    });

    test('custo de contratação é o dobro do poder, arredondado', () {
      final rng = Random(1);
      final a = RecruitGenerator.generate(rng);
      expect(RecruitGenerator.hiringCost(a), (a.power * 2).round());
    });
  });
}
