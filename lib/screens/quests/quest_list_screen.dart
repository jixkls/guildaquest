import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local/quest_repository.dart';
import '../../models/quest.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/color_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/filter_chip_row.dart';

class QuestListScreen extends StatefulWidget {
  const QuestListScreen({super.key});

  @override
  State<QuestListScreen> createState() => _QuestListScreenState();
}

const _difficulties = ['Todas', 'Fácil', 'Média', 'Difícil', 'Lendária'];

class _QuestListScreenState extends State<QuestListScreen> {
  String _filter = 'Todas';

  List<Quest> get _quests {
    final all = QuestRepository.instance.getAll().toList();
    if (_filter == 'Todas') return all;
    return all.where((q) => q.difficulty == _filter).toList();
  }

  Future<void> _delete(Quest q) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir missão'),
        content: Text('Deseja excluir "${q.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Color(0xFF7A1E1E))),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await QuestRepository.instance.delete(q.id);
      if (mounted) setState(() {});
    }
  }

  void _edit(Quest q) {
    Navigator.of(context)
        .pushNamed('/quests/form', arguments: q)
        .then((r) { if (r == true && mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) {
    final items = _quests;
    return Scaffold(
      appBar: AppBar(title: const Text('Missões')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed('/quests/form')
            .then((r) { if (r == true && mounted) setState(() {}); }),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          FilterChipRow(
            options: _difficulties,
            selected: _filter,
            onSelected: (d) => setState(() => _filter = d),
            colorFor: (d) => d == 'Todas' ? null : AppTheme.difficultyColor(d),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    message: _filter == 'Todas'
                        ? 'Nenhuma missão cadastrada.\nToque em + para adicionar.'
                        : 'Nenhuma missão com dificuldade $_filter.',
                    icon: Icons.assignment_outlined,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    itemCount: items.length,
                    itemBuilder: (_, i) => FadeSlideIn(
                      // key força a animação a reiniciar quando o filtro muda
                      key: ValueKey('${items[i].id}-$_filter'),
                      index: i,
                      child: _QuestCard(
                        quest: items[i],
                        onEdit: () => _edit(items[i]),
                        onDelete: () => _delete(items[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  final Quest quest;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _QuestCard({
    required this.quest,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(quest.title, style: theme.textTheme.titleMedium),
                ),
                ColorBadge(
                  label: quest.difficulty,
                  color: AppTheme.difficultyColor(quest.difficulty),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Região: ${quest.region}', style: theme.textTheme.bodySmall),
            if (quest.targetMonster.isNotEmpty)
              Text('Monstro-alvo: ${quest.targetMonster}', style: theme.textTheme.bodySmall),
            if (quest.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(quest.description, style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.monetization_on, size: 16, color: Color(0xFFD4A017)),
                    const SizedBox(width: 4),
                    Text('${quest.reward} ouro', style: theme.textTheme.bodyMedium),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: onEdit,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20, color: Color(0xFF7A1E1E)),
                      onPressed: onDelete,
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
