import 'package:flutter/material.dart';
import '../../data/local/adventurer_repository.dart';
import '../../models/adventurer.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/filter_chip_row.dart';

const _criteria = ['Poder', 'Nível', 'Ouro'];

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  String _criterion = 'Poder';

  List<Adventurer> get _ranked {
    final list = AdventurerRepository.instance.getAll().toList();
    switch (_criterion) {
      case 'Nível':
        list.sort((a, b) => b.level.compareTo(a.level));
      case 'Ouro':
        list.sort((a, b) => b.goldBalance.compareTo(a.goldBalance));
      default:
        list.sort((a, b) => b.power.compareTo(a.power));
    }
    return list;
  }

  String _valueFor(Adventurer a) {
    switch (_criterion) {
      case 'Nível':
        return 'Nível ${a.level}';
      case 'Ouro':
        return '${a.goldBalance} ouro';
      default:
        return 'Poder ${a.power.toStringAsFixed(1)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _ranked;
    return Scaffold(
      appBar: AppBar(title: const Text('Ranking da Guilda')),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          FilterChipRow(
            options: _criteria,
            selected: _criterion,
            onSelected: (c) => setState(() => _criterion = c),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    message: 'Nenhum aventureiro cadastrado ainda.',
                    icon: Icons.emoji_events_outlined,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, i) => FadeSlideIn(
                      key: ValueKey('${items[i].id}-$_criterion'),
                      index: i,
                      child: _RankingTile(
                        position: i + 1,
                        adventurer: items[i],
                        value: _valueFor(items[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  final int position;
  final Adventurer adventurer;
  final String value;

  const _RankingTile({
    required this.position,
    required this.adventurer,
    required this.value,
  });

  Color? get _medalColor {
    switch (position) {
      case 1:
        return const Color(0xFFD4A017); // ouro
      case 2:
        return const Color(0xFFB8B8B8); // prata
      case 3:
        return const Color(0xFFA05822); // bronze
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medal = _medalColor;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: medal != null
            ? Icon(Icons.emoji_events, color: medal, size: 32)
            : CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                child: Text('$position', style: theme.textTheme.titleMedium),
              ),
        title: Text(adventurer.name, style: theme.textTheme.titleMedium),
        subtitle: Text(
          '${adventurer.adventurerClass} • ${adventurer.title} • '
          'Nível ${adventurer.level} • ${adventurer.xp} XP',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
