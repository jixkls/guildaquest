import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name;

    return Drawer(
      child: SafeArea(
        // ListView para o menu rolar em telas pequenas
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF2B2118)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.shield, size: 48, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'GuildaQuest',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    'Monte sua equipe. Enfrente monstros.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            _DrawerItem(
              icon: Icons.home,
              label: 'Home',
              route: '/home',
              selected: current == '/home',
            ),
            _DrawerItem(
              icon: Icons.people,
              label: 'Aventureiros',
              route: '/adventurers',
              selected: current == '/adventurers',
            ),
            _DrawerItem(
              icon: Icons.assignment,
              label: 'Missões',
              route: '/quests',
              selected: current == '/quests',
            ),
            _DrawerItem(
              icon: Icons.emoji_events,
              label: 'Ranking',
              route: '/ranking',
              selected: current == '/ranking',
            ),
            _DrawerItem(
              icon: Icons.auto_stories,
              label: 'Bestiário',
              route: '/bestiary',
              selected: current == '/bestiary',
            ),
            _DrawerItem(
              icon: Icons.explore,
              label: 'Montar Expedição',
              route: '/expeditions/new',
              selected: current == '/expeditions/new',
            ),
            _DrawerItem(
              icon: Icons.history,
              label: 'Histórico',
              route: '/expeditions/history',
              selected: current == '/expeditions/history',
            ),
            _DrawerItem(
              icon: Icons.sports_bar,
              label: 'Taverna',
              route: '/tavern',
              selected: current == '/tavern',
            ),
            _DrawerItem(
              icon: Icons.menu_book,
              label: 'Crônicas',
              route: '/chronicles',
              selected: current == '/chronicles',
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () {
                Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool selected;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? Theme.of(context).colorScheme.primary : null),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? Theme.of(context).colorScheme.primary : null,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
      onTap: () {
        Navigator.of(context).pop();
        if (!selected) {
          Navigator.of(context).pushNamed(route);
        }
      },
    );
  }
}
