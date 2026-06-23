import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/core/theme/app_theme.dart';

void main() {
  group('ícone do monstro por dificuldade', () {
    test('cada faixa de Challenge Rating tem um ícone próprio', () {
      expect(AppTheme.monsterIcon(0), Icons.help_outline); // Desconhecido
      expect(AppTheme.monsterIcon(0.25), Icons.bug_report); // Inofensivo
      expect(AppTheme.monsterIcon(3), Icons.pets); // Comum
      expect(AppTheme.monsterIcon(7), Icons.local_fire_department); // Perigoso
      expect(AppTheme.monsterIcon(14), Icons.dangerous); // Mortal
    });

    test('o ícone escala com o perigo (faixas distintas → ícones distintos)', () {
      final icones = <IconData>{
        AppTheme.monsterIcon(0),
        AppTheme.monsterIcon(0.25),
        AppTheme.monsterIcon(3),
        AppTheme.monsterIcon(7),
        AppTheme.monsterIcon(14),
      };
      expect(icones, hasLength(5));
    });
  });

  group('cor do monstro por dificuldade', () {
    test('cada faixa tem uma cor distinta', () {
      final cores = <Color>{
        AppTheme.monsterDifficultyColor(0),
        AppTheme.monsterDifficultyColor(0.25),
        AppTheme.monsterDifficultyColor(3),
        AppTheme.monsterDifficultyColor(7),
        AppTheme.monsterDifficultyColor(14),
      };
      expect(cores, hasLength(5));
    });
  });
}
