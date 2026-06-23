import '../../models/adventurer.dart';

class ExpeditionCalculator {
  // ── Regras da guilda ──

  /// Tamanho máximo do grupo de uma expedição.
  static const maxPartySize = 4;

  /// Multiplicador da recompensa quando uma missão é reaberta após derrota.
  static const reopenRewardMultiplier = 1.5;

  /// Fração da recompensa que vai para o cofre da guilda na vitória.
  static const titheRate = 0.10;

  /// Custo dos ritos fúnebres por aventureiro caído.
  static const funeralCostPerMember = 25;

  static int tithe(int totalReward) => (totalReward * titheRate).round();

  static int funeralCost(int memberCount) => funeralCostPerMember * memberCount;

  static int reopenedReward(int totalReward) =>
      (totalReward * reopenRewardMultiplier).round();

  // ── Fórmulas de combate ──

  static double calcGroupPower(List<Adventurer> adventurers) {
    return adventurers.fold(0.0, (sum, a) => sum + a.power);
  }

  static int difficultyWeight(String difficulty) {
    switch (difficulty) {
      case 'Fácil':
        return 20;
      case 'Média':
        return 40;
      case 'Difícil':
        return 70;
      case 'Lendária':
        return 100;
      default:
        return 40;
    }
  }

  static double monsterChallenge(double challengeRating) {
    if (challengeRating <= 0) return 30;
    return challengeRating * 15;
  }

  /// Faixa de perigo de um monstro a partir do seu Challenge Rating (CR).
  ///
  /// `Desconhecido` cobre CR <= 0: a listagem da API D&D 5e só devolve
  /// nome/índice (CR 0), então o perigo real só é conhecido ao abrir o
  /// detalhe do monstro. Os monstros do fallback offline já trazem o CR.
  static String monsterDifficultyTier(double challengeRating) {
    if (challengeRating <= 0) return 'Desconhecido';
    if (challengeRating < 1) return 'Inofensivo';
    if (challengeRating < 5) return 'Comum';
    if (challengeRating < 11) return 'Perigoso';
    return 'Mortal';
  }

  static double successChance(
    double groupPower,
    String difficulty,
    double challengeRating,
  ) {
    final diff = difficultyWeight(difficulty);
    final monster = monsterChallenge(challengeRating);
    double chance = groupPower - diff - monster + 50;
    if (chance < 5) chance = 5;
    if (chance > 95) chance = 95;
    return chance;
  }

  static String riskLevel(double chance) {
    if (chance >= 75) return 'Baixo';
    if (chance >= 50) return 'Médio';
    if (chance >= 30) return 'Alto';
    return 'Extremo';
  }

  static double rewardPerMember(int totalReward, int count) {
    if (count <= 0) return 0;
    return totalReward / count;
  }

  // ── Progressão do aventureiro ──

  static int xpForDifficulty(String difficulty) {
    switch (difficulty) {
      case 'Fácil':
        return 10;
      case 'Média':
        return 25;
      case 'Difícil':
        return 50;
      case 'Lendária':
        return 100;
      default:
        return 25;
    }
  }

  /// XP necessário para o próximo nível estando no nível [level].
  static int xpThreshold(int level) => level * 50;

  /// Retorna o aventureiro atualizado após completar uma expedição:
  /// adiciona XP, ouro, e aplica level-ups em cascata com melhoria de stats.
  static Adventurer applyExpeditionReward(
    Adventurer a,
    String difficulty,
    double rewardPerMemberValue,
  ) {
    int newXp = a.xp + xpForDifficulty(difficulty);
    final int newGold = a.goldBalance + rewardPerMemberValue.round();
    int newLevel = a.level;
    int newHealth = a.health;
    int newAttack = a.attack;
    int newDefense = a.defense;

    // Level-up em cascata
    while (newXp >= xpThreshold(newLevel)) {
      newXp -= xpThreshold(newLevel);
      newLevel++;
      newHealth += 10;
      newAttack += 2;
      newDefense += 1;
    }

    return a.copyWith(
      xp: newXp,
      level: newLevel,
      goldBalance: newGold,
      health: newHealth,
      attack: newAttack,
      defense: newDefense,
    );
  }
}
