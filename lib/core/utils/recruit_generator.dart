import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../models/adventurer.dart';

/// Gera candidatos aleatórios para a Taverna de Recrutamento.
class RecruitGenerator {
  static const _firstNames = [
    'Kael', 'Mira', 'Thorin', 'Lyra', 'Borin', 'Selene', 'Garrick', 'Wren',
    'Aldric', 'Freya', 'Cedric', 'Isolda', 'Roderic', 'Anya', 'Falkor',
    'Brunhild', 'Edmund', 'Sable', 'Osric', 'Rowena', 'Dunstan', 'Elara',
    'Magnus', 'Tessa',
  ];

  static const _epithets = [
    'o Bravo', 'a Sombria', 'Mão-de-Ferro', 'o Errante', 'a Veloz',
    'Pé-Leve', 'o Silencioso', 'a Implacável', 'Olho-de-Águia', 'o Rubro',
    'a Devota', 'Quebra-Escudos', 'o Astuto', 'a Indomável', 'Meia-Noite',
    'o Risonho',
  ];

  // Stats base de cada classe no nível 1: [vida, ataque, defesa]
  static const _classTemplates = {
    'Guerreiro': [100, 25, 18],
    'Mago': [60, 35, 8],
    'Arqueiro': [70, 30, 10],
    'Curandeiro': [80, 15, 14],
    'Ladino': [65, 28, 9],
    'Paladino': [110, 20, 20],
  };

  /// Custo de contratação proporcional ao poder do candidato.
  static int hiringCost(Adventurer a) => (a.power * 2).round();

  static Adventurer generate(Random rng) {
    final name = _firstNames[rng.nextInt(_firstNames.length)];
    final epithet = _epithets[rng.nextInt(_epithets.length)];
    final adventurerClass =
        _classTemplates.keys.elementAt(rng.nextInt(_classTemplates.length));
    final base = _classTemplates[adventurerClass]!;
    final level = 1 + rng.nextInt(6);

    // Crescimento por nível igual ao do level-up (+10 vida, +2 atk, +1 def),
    // com uma pequena variação aleatória para cada candidato ser único.
    int vary(int value, int spread) =>
        max(1, value + rng.nextInt(spread * 2 + 1) - spread);

    return Adventurer(
      id: const Uuid().v4(),
      name: '$name, $epithet',
      adventurerClass: adventurerClass,
      level: level,
      health: vary(base[0] + (level - 1) * 10, 8),
      attack: vary(base[1] + (level - 1) * 2, 4),
      defense: vary(base[2] + (level - 1), 3),
    );
  }
}
