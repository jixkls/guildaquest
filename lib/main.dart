import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'data/local/adventurer_repository.dart';
import 'data/local/chronicle_repository.dart';
import 'data/local/expedition_repository.dart';
import 'data/local/favorite_monster_repository.dart';
import 'data/local/guild_treasury_repository.dart';
import 'data/local/quest_repository.dart';
import 'screens/adventurer_profile/adventurer_login_screen.dart';
import 'screens/adventurer_profile/adventurer_profile_screen.dart';
import 'screens/adventurers/adventurer_form_screen.dart';
import 'screens/adventurers/adventurer_list_screen.dart';
import 'screens/bestiary/bestiary_screen.dart';
import 'screens/bestiary/monster_detail_screen.dart';
import 'screens/chronicles/chronicle_screen.dart';
import 'screens/expeditions/expedition_form_screen.dart';
import 'screens/expeditions/expedition_history_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/quests/quest_form_screen.dart';
import 'screens/quests/quest_list_screen.dart';
import 'screens/ranking/ranking_screen.dart';
import 'screens/tavern/tavern_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdventurerRepository.instance.init();
  await QuestRepository.instance.init();
  await ExpeditionRepository.instance.init();
  await FavoriteMonsterRepository.instance.init();
  await GuildTreasuryRepository.instance.init();
  await ChronicleRepository.instance.init();
  runApp(const GuildaQuestApp());
}

class GuildaQuestApp extends StatelessWidget {
  const GuildaQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GuildaQuest',
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/adventurers': (_) => const AdventurerListScreen(),
        '/adventurers/form': (_) => const AdventurerFormScreen(),
        '/quests': (_) => const QuestListScreen(),
        '/quests/form': (_) => const QuestFormScreen(),
        '/bestiary': (_) => const BestiaryScreen(),
        '/bestiary/detail': (_) => const MonsterDetailScreen(),
        '/ranking': (_) => const RankingScreen(),
        '/tavern': (_) => const TavernScreen(),
        '/chronicles': (_) => const ChronicleScreen(),
        '/expeditions/new': (_) => const ExpeditionFormScreen(),
        '/expeditions/history': (_) => const ExpeditionHistoryScreen(),
        '/adventurer-login': (_) => const AdventurerLoginScreen(),
        '/adventurer-profile': (_) => const AdventurerProfileScreen(),
      },
    );
  }
}
