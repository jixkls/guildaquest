import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/data/local/chronicle_repository.dart';
import 'package:guildaquest/data/local/favorite_monster_repository.dart';
import 'package:guildaquest/data/local/guild_treasury_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Os repositórios são singletons com estado em memória, então cada
// grupo abaixo é um cenário único e independente dos demais.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GuildTreasuryRepository', () {
    test('cenário completo: saldo inicial, ganhar, gastar e limites', () async {
      final treasury = GuildTreasuryRepository.instance;
      await treasury.init();
      expect(treasury.gold, GuildTreasuryRepository.startingGold);

      await treasury.earn(100);
      expect(treasury.gold, 400);

      expect(await treasury.spend(150), isTrue);
      expect(treasury.gold, 250);

      // Gasto maior que o saldo é recusado sem alterar o cofre
      expect(await treasury.spend(9999), isFalse);
      expect(treasury.gold, 250);

      // spendUpTo nunca deixa o cofre negativo
      expect(await treasury.spendUpTo(9999), 250);
      expect(treasury.gold, 0);

      // O saldo é persistido em SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('guild_treasury'), 0);
    });
  });

  group('ChronicleRepository', () {
    test('cenário completo: ordem, persistência e limite de entradas', () async {
      final chronicle = ChronicleRepository.instance;
      await chronicle.init();

      await chronicle.add('launch', 'primeira entrada');
      await chronicle.add('victory', 'segunda entrada');

      // Mais recentes primeiro
      final entries = chronicle.getAll();
      expect(entries.first.text, 'segunda entrada');
      expect(entries.last.text, 'primeira entrada');
      expect(entries.first.type, 'victory');

      // Nunca passa de 100 entradas; as mais antigas são descartadas
      for (var i = 0; i < 120; i++) {
        await chronicle.add('launch', 'entrada $i');
      }
      final capped = chronicle.getAll();
      expect(capped, hasLength(100));
      expect(capped.first.text, 'entrada 119');
      expect(capped.any((e) => e.text == 'primeira entrada'), isFalse);
    });
  });

  group('FavoriteMonsterRepository', () {
    test('cenário completo: alternar favorito e persistir', () async {
      final favorites = FavoriteMonsterRepository.instance;
      await favorites.init();

      expect(favorites.isFavorite('troll'), isFalse);

      await favorites.toggle('troll');
      expect(favorites.isFavorite('troll'), isTrue);

      await favorites.toggle('goblin');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('favorite_monsters'),
          containsAll(['troll', 'goblin']));

      // Toggle de novo remove
      await favorites.toggle('troll');
      expect(favorites.isFavorite('troll'), isFalse);
      expect(favorites.isFavorite('goblin'), isTrue);
    });
  });
}
