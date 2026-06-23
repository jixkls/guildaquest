import 'package:flutter/material.dart';
import '../../data/local/adventurer_repository.dart';
import '../../data/local/expedition_repository.dart';
import '../../data/local/guild_treasury_repository.dart';
import '../../data/local/quest_repository.dart';
import '../../models/expedition.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  void _load() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('GuildaQuest'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Painel'),
              Tab(icon: Icon(Icons.grid_view_rounded), text: 'Atalhos'),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        body: TabBarView(
          children: [
            _DashboardTab(),
            _ShortcutsTab(onReturn: _load),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── Painel (dashboard) ───────────────────────────

class _DashboardTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adventurers = AdventurerRepository.instance.getAll();
    final quests = QuestRepository.instance.getAll();
    final expeditions = ExpeditionRepository.instance.getAll();

    final concludedExpeditions =
        expeditions.where((e) => e.status == ExpeditionStatus.concluded);
    final totalGold =
        concludedExpeditions.fold(0, (sum, e) => sum + e.totalReward);
    final concluded = concludedExpeditions.length;
    final failed =
        expeditions.where((e) => e.status == ExpeditionStatus.failed).length;

    return GridView.count(
      padding: const EdgeInsets.all(16),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        StatCard(
          label: 'Aventureiros',
          value: '${adventurers.length}',
          icon: Icons.people,
        ),
        StatCard(
          label: 'Missões abertas',
          value: '${quests.length}',
          icon: Icons.assignment,
        ),
        StatCard(
          label: 'Expedições',
          value: '${expeditions.length}',
          icon: Icons.explore,
        ),
        StatCard(
          label: 'Ouro conquistado',
          value: '$totalGold',
          icon: Icons.monetization_on,
          valueColor: const Color(0xFFD4A017),
        ),
        StatCard(
          label: 'Missões concluídas',
          value: '$concluded',
          icon: Icons.check_circle,
          valueColor: const Color(0xFF3E5F3A),
        ),
        StatCard(
          label: 'Missões com falha',
          value: '$failed',
          icon: Icons.cancel,
          valueColor: const Color(0xFF7A1E1E),
        ),
        StatCard(
          label: 'Cofre da guilda',
          value: '${GuildTreasuryRepository.instance.gold}',
          icon: Icons.savings,
          valueColor: const Color(0xFFD4A017),
        ),
      ],
    );
  }
}

// ─────────────────────────── Atalhos (bento) ───────────────────────────

class _ShortcutsTab extends StatelessWidget {
  final VoidCallback onReturn;

  const _ShortcutsTab({required this.onReturn});

  void _go(BuildContext context, String route, {bool refresh = true}) {
    final nav = Navigator.of(context).pushNamed(route);
    if (refresh) nav.then((_) => onReturn());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Linha-herói: Montar Expedição (alto) + Cadastros (empilhados) ──
          SizedBox(
            height: 268,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: _BentoTile(
                    icon: Icons.explore,
                    label: 'Montar Expedição',
                    subtitle: 'Reúna o grupo e parta à aventura',
                    color: const Color(0xFFD4A017),
                    large: true,
                    onTap: () => _go(context, '/expeditions/new'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _BentoTile(
                          icon: Icons.person_add,
                          label: 'Novo Aventureiro',
                          color: const Color(0xFF3E5F3A),
                          onTap: () => _go(context, '/adventurers/form'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _BentoTile(
                          icon: Icons.add_task,
                          label: 'Nova Missão',
                          color: const Color(0xFF1E4A6B),
                          onTap: () => _go(context, '/quests/form'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ── Linha inferior: Bestiário + Taverna (largos) ──
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _BentoTile(
                    icon: Icons.auto_stories,
                    label: 'Bestiário',
                    color: const Color(0xFF8B3A1E),
                    onTap: () => _go(context, '/bestiary', refresh: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BentoTile(
                    icon: Icons.sports_bar,
                    label: 'Taverna',
                    color: const Color(0xFF8B6A1E),
                    onTap: () => _go(context, '/tavern'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tile do bento: cartão tocável com cor de acento, ícone e rótulo.
/// [large] usa um layout de destaque (ícone no topo, rótulo + subtítulo embaixo).
class _BentoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Color color;
  final bool large;
  final VoidCallback onTap;

  const _BentoTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.subtitle,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Color.alphaBlend(color.withValues(alpha: 0.18), theme.cardColor),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.55)),
          ),
          child: large
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: color, size: 40),
                    const Spacer(),
                    Text(
                      label,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle!, style: theme.textTheme.bodySmall),
                    ],
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: color, size: 26),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
