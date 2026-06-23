import 'package:shared_preferences/shared_preferences.dart';

/// Cofre da guilda: recebe o dízimo das expedições vitoriosas e financia
/// contratações na Taverna e ritos fúnebres.
class GuildTreasuryRepository {
  GuildTreasuryRepository._();
  static final instance = GuildTreasuryRepository._();

  static const _key = 'guild_treasury';
  static const startingGold = 300;

  int _gold = startingGold;
  int get gold => _gold;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _gold = prefs.getInt(_key) ?? startingGold;
  }

  Future<void> earn(int amount) async {
    _gold += amount;
    await _persist();
  }

  /// Retorna false se o cofre não tiver saldo suficiente.
  Future<bool> spend(int amount) async {
    if (amount > _gold) return false;
    _gold -= amount;
    await _persist();
    return true;
  }

  /// Gasta até [amount], sem deixar o cofre negativo (ritos fúnebres).
  Future<int> spendUpTo(int amount) async {
    final spent = amount > _gold ? _gold : amount;
    _gold -= spent;
    await _persist();
    return spent;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, _gold);
  }
}
